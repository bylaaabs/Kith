import AVFoundation
import Foundation
import Speech

/// Voz de la entrevista: el agente habla con AVSpeechSynthesizer y la respuesta se transcribe
/// en el iPhone con SFSpeechRecognizer (es-ES).
@Observable
final class Voice {
    private(set) var transcript = ""
    private(set) var isListening = false
    private(set) var level: Float = 0
    private(set) var available = true

    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "es-ES"))
    @ObservationIgnored private var engine: AVAudioEngine?
    @ObservationIgnored private var request: SFSpeechAudioBufferRecognitionRequest?
    @ObservationIgnored private var task: SFSpeechRecognitionTask?

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "es-ES")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.05
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    /// Pide permisos de voz y micrófono. Devuelve `false` si falta alguno (se puede escribir).
    func authorize() async -> Bool {
        let speech = await VoiceBridge.requestSpeechAuthorization()
        let mic = await AVAudioApplication.requestRecordPermission()
        available = speech && mic && (recognizer?.isAvailable ?? false)
        return available
    }

    func startListening() throws {
        guard !isListening, let recognizer, recognizer.isAvailable else {
            available = false
            return
        }
        stopSpeaking()
        transcript = ""
        let audio = AVAudioSession.sharedInstance()
        try audio.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
        try audio.setActive(true, options: .notifyOthersOnDeactivation)

        let engine = AVAudioEngine()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format,
                         block: VoiceBridge.tap(request: request) { [weak self] level in
                             Task { @MainActor in self?.level = level }
                         })
        engine.prepare()
        try engine.start()
        task = recognizer.recognitionTask(with: request, resultHandler: VoiceBridge.resultHandler { [weak self] text, final in
            Task { @MainActor in
                guard let self else { return }
                if let text { self.transcript = text }
                if final { self.stopListening() }
            }
        })
        self.engine = engine
        self.request = request
        isListening = true
    }

    /// Para de escuchar y devuelve lo transcrito.
    @discardableResult
    func stopListening() -> String {
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.finish()
        engine = nil
        request = nil
        task = nil
        isListening = false
        level = 0
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        return transcript
    }
}

/// Cierres que se ejecutan fuera del hilo principal (audio y reconocimiento). Se crean aquí,
/// fuera del actor principal, para que no hereden su aislamiento.
private nonisolated enum VoiceBridge {
    static func requestSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { status in
                c.resume(returning: status == .authorized)
            }
        }
    }

    static func tap(request: SFSpeechAudioBufferRecognitionRequest,
                    level: @escaping @Sendable (Float) -> Void) -> AVAudioNodeTapBlock {
        { buffer, _ in
            request.append(buffer)
            guard let data = buffer.floatChannelData?[0] else { return }
            let n = Int(buffer.frameLength)
            guard n > 0 else { return }
            var sum: Float = 0
            for i in 0..<n { sum += data[i] * data[i] }
            level(min(1, (sum / Float(n)).squareRoot() * 8))
        }
    }

    static func resultHandler(_ handler: @escaping @Sendable (String?, Bool) -> Void)
        -> (SFSpeechRecognitionResult?, (any Error)?) -> Void {
        { result, error in
            handler(result?.bestTranscription.formattedString, (result?.isFinal ?? false) || error != nil)
        }
    }
}
