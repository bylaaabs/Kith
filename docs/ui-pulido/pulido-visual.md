# Resultados del workflow pulido-visual

Salida en bruto de los agentes (investigación, auditorías y especificaciones). Parado por límite de uso; sirve de punto de partida.

---

## 

```json
{
 "principles": [
  {
   "name": "B=MAP: the action happens only when motivation, ability and a prompt line up at the same moment",
   "evidence": "behaviormodel.org (opened): 'Behavior happens when Motivation, Ability, and a Prompt come together at the same time'; 'When a behavior does not occur, at least one of those three elements is missing.' behaviormodel.org/ability (opened): 'Simplicity is a function of your scarcest resource at that moment'; 'Your weakest link determines what makes a behavior hard to do'; the preferred lever is to scale the behaviour back rather than train people.",
   "apply_to_kith": "Kith has one core behaviour each week: saying yes to one coffee. Remove every decision between the prompt and that yes. The app picks the place (halfway) and the time (from both people's availability), so accepting is ONE tap: a primary 'Quedamos' button, with 'Cambiar' as a quiet text link. Time is the scarcest resource for a professional, so show the cost before they ask: '1 h · jueves 9:30 · a 8 min de ti'. Never put a form between the proposal and the yes. In onboarding, motivation peaks at install, so ask for most there, but keep ability high: one tap per screen, then auto-advance."
  },
  {
   "name": "Fogg prompt types: Spark when motivation is low, Facilitator when ability is low, Signal when both are high",
   "evidence": "behaviormodel.org/prompts (opened) names Facilitator, Signal and Spark, and says to 'use the Prompt type that matches their target user's context'. The page defines only Facilitator ('making it easy for me to click'). The Spark and Signal definitions I use here come from Fogg's wider work and were not verified on that page.",
   "apply_to_kith": "Pick the copy for the weekly prompt from the user's state. New or lapsed user (low motivation) gets a Spark that sells the gain: 'Alguien busca justo lo que tú ofreces. Y te puede ayudar con lo tuyo.' A user who has not answered a proposal (ability problem) gets a Facilitator: 'Ya tenemos sitio y hora. Solo di que sí.', with an inline 'Quedamos' action button. A regular user gets a plain Signal: 'Tu café de esta semana está listo.'"
  },
  {
   "name": "Hook: Trigger → Action → Variable reward → Investment, and investment 'loads the next trigger'",
   "evidence": "fs.blog/hooked (opened): external triggers come first, and 'users begin to form associations with internal triggers'. Investments are 'time, data, effort, social capital, or money' and improve the next cycle. The phrase 'loading the next trigger / storing value / creating preference' comes from Eyal's slides, quoted in search summaries (secondary source, book text not verified).",
   "apply_to_kith": "Map it as a weekly loop. TRIGGER: one Monday drop (push + Live Activity in the Dynamic Island). ACTION: one-tap 'Quedamos'. VARIABLE REWARD: who it is, revealed when the phones touch. INVESTMENT: right after the reveal, a 1-tap '¿Qué tal?' (3 chips), an optional 'Ahora busco…' update, and 'Presenta a alguien'. The closing screen of each investment must name the next trigger: 'El lunes te traemos el siguiente.' The internal trigger to build is 'I'm stuck on X → Kith knows someone'. Push copy should therefore name the user's own 'busca' text: 'Para lo de «financiación seed»: tenemos a alguien.'"
  },
  {
   "name": "Three kinds of variable reward: Tribe, Hunt, Self",
   "evidence": "nirandfar.com/want-to-hook-your-users-drive-them-crazy (opened). Tribe means social acceptance and inclusion. Hunt means searching for resources or information. Self means mastery and completion. The article notes that with email, once the mystery is gone the motivation fades.",
   "apply_to_kith": "Kith can deliver all three honestly. HUNT: the sealed proposal with one concrete hint ('Ha levantado dos rondas · fintech · Madrid'), and the identity revealed only in person. TRIBE: the mutual-accept moment ('¡Os queréis conocer los dos!') and the network growing ('Tus kith · 4'). SELF: the 'Tú le ayudas con…' line and the introductions you made ('Has presentado a 2 personas'). Make the reward vary through WHO and WHY (fit), never through random chance. The first proposal must surprise by how well it fits."
  },
  {
   "name": "Bounded variability: a finite weekly drop, not an endless feed",
   "evidence": "Hinge 'Most Compatible' gives one pick per day, refreshed every 24 h. In company-run tests, users were 8x more likely to go on a date with that pick (Engadget/TechCrunch coverage via search, company-reported, not independently verified). Timeleft runs dinners only on Wednesdays, with hints released before the event (press via search; details vary by city).",
   "apply_to_kith": "'Esta semana' shows at most 3 proposals and ends in a real, designed end state: 'Eso es todo por esta semana. El lunes, más.', with the countdown to Monday. No infinite swiping and no '1 de N' slot-machine deck. Use one hero proposal plus up to 2 small secondary ones. The finite ending also gives the peak-end rule its clear ending."
  },
  {
   "name": "Ethical habit test (Eyal's Manipulation Matrix: would I use it, does it materially improve lives)",
   "evidence": "Search summaries of the Manipulation Matrix (impactplus, designli, Adobe blog): the Facilitator quadrant is where the maker uses the product and it materially improves users' lives. I opened none of these pages; secondary source only.",
   "apply_to_kith": "Success means coffees that happened, not time in the app. Allow 2 pushes per week at most (the Monday drop, plus a reminder only if a proposal is unanswered after 48 h), plus event-driven pushes (the other person accepted, meetup in 1 h). No loss-framed streaks, no fake countdowns, and no 'X is waiting for you' unless it is true. Ask for notification permission only after the first 'Quedamos', and say why: '¿Te avisamos cuando el otro diga que sí?'"
  }
 ],
 "do": [
  "WELCOME and SEND (trigger and peak): when the user finishes the letter, the primary button reads 'Enviar' (no 'Abre tu carta', no seal step). On tap: Haptics .impact(.light). The letter folds into the envelope (scaleEffect 1→0.6 + rotation3D 8°, 320 ms easeIn). The envelope flies up into the Dynamic Island with .spring(response: 0.55, dampingFraction: 0.78) and is absorbed at the island's frame. Measure the island from the safe area top inset: inset ≥ 59 pt means an island, 44–50 means a notch, 20 means SE; with no island, target a 126×37 capsule centred at y = safeTop/2. At absorption: .impact(.medium). The island-shaped capsule expands to about 300×64 for 1.2 s with the drop mark and 'Carta enviada'.",
  "INVESTIGATION STAGE right after sending (labour illusion): the capsule stays expanded and runs 4 status lines, each about 900 ms, cross-fading upward (opacity + offset 8 pt, spring response 0.4 / damping 0.9). The lines are concrete to the user: 'Leyendo tu perfil en Nova…', 'Tu experiencia en <sector real>…', 'Buscando quién necesita lo que ofreces…', 'Cruzando agendas de esta semana…'. Total ≤ 4.5 s; if the API returns sooner, still show at least 3 lines (about 2.7 s), and if it is slower, loop the last line with a breathing dot. End with a .success haptic and the first proposal sliding down out of the island. The benefit of the labour illusion (Buell & Norton) is from memory and not verified this session.",
  "ENDOWED PROGRESS in onboarding: the top progress bar starts at 1 of N+1 already filled ('Tu nombre, ya está' or 'Perfil importado de Nova'). It is a single capsule track 4 pt high, white at 30% with a white fill animated by .spring(response: 0.5, dampingFraction: 0.85). Chip tap: .selection haptic immediately, the chip fills white with blue text, and it auto-advances after 400 ms (restart the timer on a re-tap). With VoiceOver running, do not auto-advance: show a 'Siguiente' button instead. Advance haptic: .impact(.light). At 100%: .success.",
  "IKEA effect: each answer visibly writes one line into the letter preview that grows at the bottom of the screen (the line types in at 25 ms per character, or appears instantly with Reduce Motion). The final letter is the user's own words, which makes 'Enviar' feel like sending something they made.",
  "'ESTA SEMANA' screen: one hero proposal on FondoKith(.propuestas). Top: the sealed hint in large semibold white ('Alguien que ha escalado un SaaS B2B'). Below: two lines, 'Te ayuda con: <tu busca>' and 'Tú le ayudas con: <tu ofrece>'. Then the logistics chip on dark glass: 'jue 9:30 · Café X · 8 min'. One full-width white PrimaryButtonStyle 'Quedamos'; 'Otra semana' or 'Cambiar' as a text link. At most 2 secondary proposals below as compact glass rows. Finish with the end state 'Eso es todo por esta semana · el lunes, más' and a countdown.",
  "ACCEPT FEEDBACK: tap 'Quedamos' → .impact(.medium); the button morphs into a capsule 'Esperando a que diga que sí' with a slow pulse (1.6 s period, opacity 0.6↔1; static with Reduce Motion). When the other person accepts, by push or in-app: .success, the card flips to the '¡Os queréis conocer los dos!' state, and a Live Activity starts in the Dynamic Island counting down to the coffee.",
  "INVESTMENT right after the reveal (peak-end): the reveal is the peak (full-screen, .success, confetti-free blue bloom). Then exactly ONE 1-tap question, '¿Qué tal?', with chips 'Muy útil' / 'Bien' / 'No era' (each tap = .selection, then auto-close after 400 ms). Then an optional card 'Presenta a alguien' and a closing line naming the next trigger: 'Ya está en Tus kith. El lunes, el siguiente.'",
  "PUSH and LIVE ACTIVITY copy (warm, short, 'tú'): Monday 9:00 local: 'Tu café de esta semana está listo ☕' without the emoji per the brand: 'Tu café de esta semana está listo.' The body quotes their busca. Unanswered at 48 h: 'Ya tenemos sitio y hora. Solo di que sí.' Mutual: 'Dice que sí. Jueves 9:30.' One hour before: 'En 1 h · Café X. Juntad los iPhone al veros.'",
  "NETWORK as stored value: 'Tus kith' shows a count and a small growth line ('+1 esta semana'). Each kith row shows what they helped you with, so the network becomes a record of value and makes the next coffee more desirable.",
  "Existing account: on launch, if the Keychain token exists and /api/yo returns a non-empty 'busca', skip onboarding and open 'Esta semana' with 'Hola de nuevo, <nombre>'. The welcome screen keeps a small text link 'Ya tengo cuenta' that does the same check."
 ],
 "avoid": [
  "No randomness as the reward (no shuffles, no spins, no 'tira de nuevo'). Variability comes from fit and from who the person is, and is explained ('por qué os juntamos').",
  "No infinite deck or '1 de N' swiping of envelopes in 'Esta semana'; the week ends on purpose.",
  "No streaks that punish missing a week, no 'pierdes tu racha', no red badges for non-urgent items, no fake urgency ('quedan 2 h') unless a real deadline exists.",
  "No more than 2 scheduled pushes per week, and no notification permission prompt before the user has accepted a first coffee.",
  "No extra confirmation steps (no 'Abre tu carta', no seal tap, no 'Confirmar' after 'Quedamos'). Every added tap lowers ability on the B=MAP curve.",
  "No .success haptic on ordinary taps: reserve it for 100% onboarding, the mutual accept and the reveal, so it keeps meaning something. Do not stack haptics within 150 ms of each other.",
  "No auto-advance when VoiceOver is on. With Reduce Motion, replace the flight into the island and the typing with 200 ms crossfades (keep the haptics).",
  "No investigation theatre longer than about 4.5 s, and no generic copy ('Cargando…'): each status line must name something real about the user, or it reads as fake.",
  "No white small body text directly on #1193FF: semibold ≥17 pt, or put it on a dark glass chip."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Auto-advance only on single-choice screens; multi-select keeps an explicit control",
   "evidence": "Survey Practice randomized study, LSSSE 2017, about 20,574 respondents (opened: surveypractice.org/article/6381): with auto-advance, people changed about 45-48% fewer answers. They rated it slightly easier (6.49 vs 6.36 out of 7) and its visual design slightly better. Breakoff was the same (13.99% vs 14.68%). Their main complaint was not being able to go back. Qualtrics community practitioners say auto-forward does not work for multi-answer or text questions (search result, thread not opened). Note: the claim that Rivers 2006 found 40.6% vs 49.4% breakoff comes from a search summary only and is unverified.",
   "apply_to_kith": "origin/main AltaView already auto-advances rol, area and regla after 380 ms, but busca and ofrece are multi-select (up to 3) that auto-advance after 1100 ms, with an optional '¿En qué?' text field on the same screen. That breaks the one-tap promise and fights the research. Make busca and ofrece single-choice ('Lo principal ahora'). That also fits the product: one coffee a week, one clear goal, a sharper signal for Nova. Keep AltaModel.alternado and its tests, and have the view pass a one-element list. Move '¿En qué?' off the chip screen: the area step (already conditional) covers it, and Nova/Claude infers the rest from the profile during the 'investigando' step."
  },
  {
   "name": "Make the chosen answer visible before advancing, and restart the timer on any new tap",
   "evidence": "Brief's research summary (about 400 ms) plus the current code (380 ms). Not from an opened source: the idea that 300-500 ms reads as 'acknowledged, not rushed' is practitioner consensus.",
   "apply_to_kith": "Tap sequence: at t=0 fire Haptics.elegir (.selection). The chip fills white with noche text over spring(duration 0.25, bounce 0.3), and an SF 'checkmark' slides in with contentTransition(.symbolEffect(.replace)). Over the next 180 ms the unchosen chips fade to opacity 0.45 and scale to 0.98. This 'commit' look tells the eye the decision is made. At t=450 ms (move from 380 to 450 so the fade can land) the card leaves. Exit: easeIn 0.16 s. Enter: spring(duration 0.45, bounce 0.18). Re-tapping the same chip deselects it and cancels the timer. Tapping another chip moves the selection and restarts the 450 ms. Opening 'Otro' or 'Otra' cancels the timer and shows the Seguir button."
  },
  {
   "name": "One coherent haptic per event, so the important ones stand out",
   "evidence": "Apple HIG 'Playing haptics' page did not render on fetch (UNVERIFIED). This follows general Apple guidance and the brief: selection for picking, light impact for moving on, success only at the peak.",
   "apply_to_kith": "Today seguir() fires Haptics.confirmarAhora() (medium 0.7), and moverse() then bumps 'toques', which fires golpeSuave (soft 0.3) about 190 ms later. Every auto-advance therefore buzzes twice, and the medium one is too strong for something the user did not press. Rules: auto-advance gives only golpeSuave on card change. confirmarAhora is only for explicit button releases (Seguir, Firmar). Back (button or swipe) gives .selection. .success is only for the letter arriving in the Dynamic Island and the first proposal reveal. Never fire .success during the questions."
  },
  {
   "name": "Swipe back must be easy to find, interactive and safe",
   "evidence": "In the Survey Practice open-ended answers, auto-advance users complained they 'could not return to change answers'. SSW and Visa wizard guidance: always offer Back and let users edit completed steps without losing progress (search results). Adobe: back is disabled on step 1.",
   "apply_to_kith": "The current DragGesture(minimumDistance 24) only fires on release, past 70 pt horizontally and under 60 pt vertically. Replace it with an interactive edge swipe: the gesture starts in the leading 32 pt, the card follows the finger at 1:1 until 120 pt and then rubber-bands at 0.3x. It commits if predictedEndTranslation.width > 110 or translation > 90; otherwise it springs back with spring(0.35, bounce 0.25). Fire .selection when the threshold is crossed, so the commit is felt before release. Drop swipe-left-to-advance: nobody discovers it, and it lets people skip answers. Answers are kept on back (BorradorAlta already does this), and the earlier choice is shown selected with no timer running, so going back never re-triggers auto-advance until the user taps. The chevron stays at 44x44, hidden on step 1."
  },
  {
   "name": "Show the primary button only where it does something",
   "evidence": "Founder: 'buttons only where needed'. Survey data: auto-advance flows were rated better on visual design.",
   "apply_to_kith": "On single-choice screens (rol, busca, area, ofrece, regla) hide the bottom 'Esto soy / Esto busco…' button entirely. Show it only when (a) VoiceOver is on (auto-advance already off), (b) 'Otro' or 'Otra' is open with text, or (c) the user came back to an answered step (label 'Seguir'). Insert it with .move(edge: .bottom).combined(with: .opacity). Keep 'Prefiero no decirlo' on regla as a white semibold text link (an ethical skip). Expected tap count from welcome to sent letter: Empezar (1) + rol (1) + busca (1) + [area (1)] + ofrece (1) + regla (1) + Firmar con Apple (1) = 6-7 taps, zero for navigation."
  },
  {
   "name": "Front-load value, defer the account, and fill the progress bar honestly",
   "evidence": "Duolingo delays sign-up until after the first lesson. Goodux/Appcues (opened): onboarding starts with goal and motivation questions, and sign-up comes later as 'save your progress'. A roughly 20% DAU lift is reported second-hand (Taplytics/UXCam, unverified). Hinge's CEO says about 20% of registrants abandon its long onboarding (globaldatinginsights, search snippet). The Timeleft critique (Pratt IxD, opened) calls its quiz 'an endless series of questions', with no skip and no 'how we match' explanation.",
   "apply_to_kith": "Keep 'Firmar con Apple' as the last tap, once the letter exists (already the case). Progress: keep ProgresoFino with 5 segments and the first one pre-filled (endowed progress). Add a one-line promise on the first question: 'Son 5 toques. Menos de un minuto.' Make the area step a sub-step of busca, so the bar never goes backwards (segmentosLlenos already excludes .area). Answer the Timeleft gap with one line under every title saying why it is asked: busca 'Con esto Kith elige a quién proponerte.', ofrece 'Así encuentras a quien puedas ayudar tú.', regla 'Se lo decimos a tu kith antes del café.'"
  },
  {
   "name": "Smart defaults from Nova reduce choices (choice architecture)",
   "evidence": "Lunchclub reviews (G2 summary via search, not opened) praise the idea but complain about lack of control over matching. Hick's law (more options, slower decisions) is general knowledge, not checked against a source here.",
   "apply_to_kith": "PasoRol shows two chip groups (city + role) on one screen. Pre-select city from the Nova profile or the Madrid default, and show it as a single small glass pill above the title ('Madrid · cambiar'), not as a full chip row. The screen then has one question and one tap. Cap each screen at 6-8 chips ordered by likelihood, with 'Otro' last. When Nova has the role, show it pre-selected with a subtle 'De tu perfil' caption, with the timer off: the user confirms with one tap on the chip or changes it. This gives the user control, which Lunchclub was criticized for lacking."
  },
  {
   "name": "Make the 'investigation' visible right after the last answer (labor illusion), then send the letter with no extra step",
   "evidence": "Buell & Norton 2011, Management Science 57(9): visible effort raises perceived value even when it means a longer wait (abstract via search results; effect sizes unverified).",
   "apply_to_kith": "Remove PasoCarta's 'Abre tu carta / Toca el sello' step and AltaModel.cartaAbierta gating. After regla, the letter composes itself on the blue in about 1.2 s: each answer drops into place from its chip position with matchedGeometryEffect, staggered 120 ms, with golpeSuave each (IKEA effect, and the user sees their own taps become the letter). Under it sits a single 'Firmar con Apple' button. After signing, a 2.5-3.5 s 'Kith está leyendo tu perfil' sequence runs, ticking through real steps from the server or Nova data with a check each: 'Tu experiencia en producto ✓', 'Lo que buscas: cofundador técnico ✓', '213 perfiles revisados ✓'. Then the envelope folds and rises into the Dynamic Island with .success. Ethical limit: only show steps that really happen. In demo mode use the precomputed profile, not fake numbers."
  },
  {
   "name": "Accessibility is part of one-tap, not an exception",
   "evidence": "Existing code already disables auto-advance under VoiceOver and uses isSelected traits. Brief constraint: Reduce Motion = 200 ms fades.",
   "apply_to_kith": "Under VoiceOver: no auto-advance, the Seguir button always visible, and after each step change post AccessibilityNotification.ScreenChanged and move focus to the TituloPaso via @AccessibilityFocusState. ProgresoFino accessibilityValue becomes 'Pregunta 2 de 5'. Reduce Motion: card change is opacity only over 0.2 s, no 3D rotation, swipe back commits without the follow-finger card, haptics unchanged. Dynamic Type: FlujoChips wraps, and at accessibility sizes chips go full width, one per row. White text on #1193FF stays at 16 pt semibold or larger."
  }
 ],
 "do": [
  "Busca and ofrece become single choice with 450 ms auto-advance (keep AltaModel.alternado and its tests; the view passes a one-element list).",
  "Auto-advance at 450 ms on every single-choice screen (rol, busca, area, ofrece, regla). A re-tap restarts the timer, deselecting cancels it, 'Otro' cancels it and shows Seguir.",
  "On tap, unchosen chips fade to opacity 0.45 and scale to 0.98 over 180 ms. The chosen chip springs to white with spring(0.25, bounce 0.3) and an SF checkmark (symbolEffect .replace).",
  "Card change: exit easeIn 0.16 s with x 70 and a 14 degree Y rotation (as now), enter spring(duration 0.45, bounce 0.18). Reduce Motion uses a 0.2 s opacity change only.",
  "One haptic per event: .selection on chip and on back, soft impact 0.3 on card change, medium 0.7 only on explicit button release, .success only when the letter enters the Dynamic Island and at the first proposal reveal.",
  "Interactive edge swipe back: starts in the leading 32 pt, follows the finger 1:1, commits at a predicted end of more than 110 pt, springs back with spring(0.35, bounce 0.25), fires .selection when the threshold is crossed.",
  "Hide the bottom primary button on single-choice screens. Show it only with VoiceOver, with an open 'Otro' field, or when the user is revisiting an answered step ('Seguir').",
  "Pre-fill city (and role when Nova has it) as a small 'Madrid · cambiar' glass pill, so PasoRol is one question and one tap.",
  "One 'why we ask' line under each title. busca: 'Con esto Kith elige a quién proponerte.' ofrece: 'Así encuentras a quien puedas ayudar tú.' regla: 'Se lo decimos a tu kith antes del café.'",
  "Promise on the first question: 'Son 5 toques. Menos de un minuto.' Keep the endowed first segment, keep area as a sub-step that never moves the bar back, and set the VoiceOver value to 'Pregunta N de 5'.",
  "After regla: the letter composes itself from the chosen chips (matchedGeometryEffect, 120 ms stagger) with a single 'Firmar con Apple' button. Then a real 'Kith está leyendo tu perfil' sequence of 2.5-3.5 s, then the envelope rises into the Dynamic Island.",
  "Welcome screen: a top-trailing 'Ya tengo cuenta' text button. If the Keychain token and /api/yo with a non-empty busca are present, skip onboarding and show 'Hola de nuevo, <nombre>' leading to Hoy.",
  "VoiceOver: post ScreenChanged and move @AccessibilityFocusState to the step title on every change.",
  "Keep 'Prefiero no decirlo' on regla as a visible white semibold skip link."
 ],
 "avoid": [
  "Auto-advancing multi-select screens (the current 1100 ms on busca and ofrece). Research and practitioners agree auto-forward suits single choice only.",
  "Mixing an optional text field ('¿En qué? (opcional)') into a one-tap chip screen.",
  "Double haptics on auto-advance (today confirmarAhora medium 0.7 fires, then golpeSuave about 190 ms later).",
  "Swipe-left-to-advance: nobody discovers it and it lets people skip answers.",
  "A release-only swipe with no visual follow: back should feel physical and safe.",
  "The 'Abre tu carta / Toca el sello' step and any tap that only plays an animation.",
  "Fake labor: 'investigando' steps or counts that the server or Nova did not actually produce. Demo mode uses precomputed real data.",
  "Asking for an account before the user has built the letter (Duolingo pattern: value first).",
  "More than 8 chips on a screen, or two chip groups on one screen.",
  "Long mandatory quizzes with no skip and no 'how we match' explanation (the Timeleft critique). Hinge's long onboarding loses about 20%.",
  "Auto-advance under VoiceOver, and 3D or offset motion under Reduce Motion.",
  "Small regular-weight white text on #1193FF (about 3.2:1 contrast)."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "A curiosity gap needs some knowledge and a named gap (information-gap theory, inverted U)",
   "evidence": "Loewenstein 1994 (the theory itself is cited from memory; I did not open the paper). Kang et al. 2009, Psychological Science 20(8), found curiosity tracked caudate (reward-anticipation) activity, people spent scarce tokens or waiting time to learn answers they were curious about, and memory improved for surprising answers. Secondary coverage describes the curve as an inverted U: curiosity peaks when you know a little, not nothing and not everything. Sources: https://neuroecon.berkeley.edu/papers/papers_files/Kang_PsychSci_2009.html and https://pubmed.ncbi.nlm.nih.gov/19619181/ (I read the search abstract; the full PDF would not render).",
   "apply_to_kith": "Before the coffee, show enough real fit that the person feels they know a little: role, level, distance, the mutual fit ring and one concrete 'Te aporta'. Hide identity completely: name, face and company. Also say out loud what is missing, so the gap is visible and has a clear end: a row of three frosted capsules, 'Nombre · Cara · Empresa', captioned 'En el café'. Vagueness with no anchor (no role, no fit) leaves curiosity low. Full information removes it."
  },
  {
   "name": "Teasing makes things more enjoyable, but people will not choose it, so build it in and keep it short",
   "evidence": "Ruan, Hsee & Lu 2018, Journal of Marketing Research 55(4):556-570 ('The Teasing Effect'). Creating an uncertainty and resolving it about 12 s later was rated more enjoyable than getting the answer straight away, yet most people chose the direct answer when asked. Source: https://www.chicagobooth.edu/review/how-hook-customers-first-tease-them (opened). Wilson, Centerbar, Kermer & Gilbert 2005, JPSP 88:5-21: good moods lasted longer when the good event stayed slightly uncertain, and people predicted the opposite (search abstract).",
   "apply_to_kith": "Do not ask the user to open anything. 'Abre tu carta / toca el sello' was the right idea done badly, because it is a gate they would skip. Instead, play a short automatic reveal of the letter (1.4-1.6 s in total, see the do list) that finishes on its own and that a tap completes at once. The real, long tease is the identity, which waits until the tap-phones moment. That fits the 'this week' timescale."
  },
  {
   "name": "Information is itself a reward and is wanted as soon as possible, so artificial delays cost something",
   "evidence": "Bromberg-Martin & Hikosaka 2009, Neuron 63:119-126: monkeys preferred advance information about reward size and wanted it as early as possible, and dopamine neurons signalled that expectation of information. Source: https://pmc.ncbi.nlm.nih.gov/articles/2723053 (search abstract).",
   "apply_to_kith": "Every delay before showing information must be either part of the experience (under about 1.6 s, can be skipped) or a real-world constraint (the coffee hasn't happened yet). Never add spinners, staggered timers or 'unlocks in 3 h' to information the server already has. Show a loaded proposal at once, skipping a loading screen: render it from cache or demo data and settle the animation afterwards."
  },
  {
   "name": "Looking forward to something pleasant (savoring) peaks a few days out",
   "evidence": "Loewenstein 1987, Economic Journal 97:666-684: people would pay more for a kiss from a movie star delayed 3 days than for one now, in 3 hours or in 1 day. The effect is hump-shaped for desirable experiences that are over quickly. Source: https://www.cmu.edu/dietrich/sds/docs/loewenstein/AnticipationDelayed.pdf (search abstract).",
   "apply_to_kith": "'Un café esta semana' is about the right distance for anticipation. Make the wait something to enjoy, not something to dread: show the day and time ('Jueves · 10:00'), never a ticking seconds counter. Add one real new detail between the match and the coffee so the anticipation is renewed (see the do list)."
  },
  {
   "name": "Fake urgency and countdowns are a documented dark pattern",
   "evidence": "Mathur et al. 2019 (CSCW, 'Dark Patterns at Scale'): of 393 countdown timers found on 361 shopping sites, 157 were deceptive, for example resetting when the page reloads. Static 'limited time' messages are classed as hiding information. Source: https://arxiv.org/abs/1907.07032v2 (search summary; I did not check the figures in the PDF).",
   "apply_to_kith": "Only show countdowns to real events: the next weekly batch (Monday, from Tirada.textoCuentaAtras) and the agreed coffee time. Never reset them. Never show seconds. Never make them red or alarming. Never imply a proposal will be 'lost' unless the server really expires it, and if it does, give the real date ('Hasta el domingo'). No scarcity copy like 'solo hoy' or 'quedan 2'."
  },
  {
   "name": "Ambiguity alone does not make people like each other more, so tease with fit, not vagueness",
   "evidence": "Norton, Frost & Ariely 2007, JPSP ('Less is more'): ambiguity raised liking and more information lowered it, including in online-dating data. Reis et al. and a later registered replication (Horsham et al.) did not reproduce the effect. Sources: https://scholars.duke.edu/publication/810361 and https://pmc.ncbi.nlm.nih.gov/articles/PMC12040451 (search summaries).",
   "apply_to_kith": "Hiding the person's identity should not be relied on to make people like the match. Each hint shown must be a true, specific reason it fits, taken from porqueParaTi, teAporta or leAportas. This keeps the reveal in the positive 'surprised by how well it fits' zone and away from the 'mystery box' (Pandora) zone that people keep reopening compulsively."
  },
  {
   "name": "The reveal is the peak and needs a clear end (peak-end)",
   "evidence": "Lens summary given in the brief (peak-end rule). I did not re-verify it here.",
   "apply_to_kith": "There is one peak per relationship, the tap-phones reveal in RevealView. It gets the only .success haptic in the encounter flow and the longest choreography. Every proposal batch ends deliberately: after the last of the three, a calm screen with no new gaps opened."
  }
 ],
 "do": [
  "Use an information ladder per proposal with 4 rungs, each tied to a real event and never to a timer. Rung 1, on arrival: role, level, distance, fit ring, up to 3 'Te aporta' and 'Le aportas' chips, plus a one-line hook. Rung 2, when both say yes (MatchView): add the icebreaker (pregunta) and the café shortlist. Rung 3, about 24 h before or on the morning of the coffee: one extra real detail from Nova data, e.g. 'Los dos venís de consultoría' or 'Ha mentorizado a 4 personas que buscaban lo mismo que tú'. If the data has none, skip it rather than invent one. Rung 4, tap phones (RevealView): name, face, company. Identity is never shown before rung 4.",
  "Hook line (largest text on the card, kithDisplay about 26-28 pt semibold, white on the FondoKith blue): one concrete sentence from the first sentence of porqueParaTi, at most about 70 characters, e.g. 'Ha hecho justo el salto que quieres dar: de startup a corporación.' Below it, the role in kithTexto semibold. The hook must be true and checkable in the 'Por qué' sheet with one tap.",
  "Gap row: under the chips, three frosted capsules (kithGlass(in: .capsule), height 32, horizontal padding 12) with an SF Symbol and label: 'person.crop.circle' Cara, 'textformat' Nombre, 'building.2' Empresa, each with the label text redacted or blurred (.redacted(reason: .placeholder) or a fixed-width blur bar). Caption 'Se desvela en el café' in footnote bold white. VoiceOver: combine the row into one element labelled 'A ciegas. Su nombre, cara y empresa se desvelan cuando os veáis.'",
  "Card arrival, replacing 'Abre tu carta': once the envelope has come out of the Dynamic Island (spring response 0.55, dampingFraction 0.78) the letter opens itself with no tap. Hook line fades and rises at t=0.20 s (.smooth(duration: 0.35), offset y 8 to 0). Fit ring starts at t=0.35 s with the existing spring(duration: 1.1, bounce: 0.2). Chips stagger in at 0.07 s each from t=0.55 s. Gap capsules appear at t=0.90 s with a 0.2 s shimmer sweep, once. Buttons at t=1.10 s. Total under 1.6 s, matching the short-tease finding (Ruan et al. used about 12 s for a quiz; a card should be much shorter).",
  "Any tap during the arrival finishes it instantly (withAnimation(.snappy(duration: 0.2)) sets every stage to done). Reduce Motion: a single 200 ms crossfade with everything at once. VoiceOver running: no stagger, and post one announcement: 'Nueva propuesta: <rol>. <gancho>.'",
  "Haptics, kept sparse and consistent with the rest: letter lands = .impact(weight: .light, intensity: 0.6); ring finishes filling = nothing (avoid haptic spam); swipe to the next letter = .selection; 'Quiero conocerte' = .impact(weight: .medium); mutual match (MatchView) = .success; tap-phones reveal = .success timed to the moment the name becomes readable, not to the screen appearing. Nothing else in the encounter flow should use .success.",
  "Reveal choreography (RevealView, the peak): photo unblurs (blur 24 to 0, scale 0.6 to 1) over 0.0-0.7 s with spring(duration: 0.8, bounce: 0.25). Name appears at t=0.55 s (opacity plus offset 12 to 0) together with Haptics .success. Role and company at t=0.80 s. Icebreaker at t=1.10 s, introduced by the line 'Lo que Kith pensó que os uniría', which closes the gap you showed in the proposal. 'Guardar en mi red' at t=1.50 s. Do not show the 'Conexión hecha' label before the face; let the face be the first thing that resolves.",
  "Wording that names the gap and promises its end, with no clickbait: 'A ciegas, hasta el café.' / 'Lo sabrás en persona.' / 'Su nombre, cuando os veáis.' / after a match: 'Os veis el jueves. El resto, allí.' For the extra-detail notification: 'Una pista más sobre tu café de mañana' and the detail must be visible as soon as the app opens.",
  "Dynamic Island / Live Activity for an agreed coffee: compact leading = the KithArtwork .drop mark in white; compact trailing = 'Jue 10:00' (Text(date, format: .dateTime.weekday(.abbreviated).hour().minute())). Switch to a live Text(timerInterval:countsDown:) only in the last 60 min ('en 23 min'). Expanded view: café name, walking minutes, and the gap row ('Nombre · Cara · Empresa: en el café'). Minimal view: the drop mark only. On arrival or tap, end the activity with the 'Os habéis encontrado' state.",
  "Header countdown for 'Esta semana': keep the real Tirada.textoCuentaAtras, but show it only once the batch is used up or as a quiet subtitle ('Nuevas el lunes · 3 días'), never above the cards with a clock that draws the eye. Show the batch as finite: 'Carta 1 de 3' with an indicator where already-seen letters are filled white (a sense of progress), not a draining timer.",
  "End of batch (peak-end): after the last letter, a calm final state on FondoKith .propuestas: the drop mark, 'Ya está por esta semana.', a line with what is real ('Te escribimos si alguien dice que sí.'), and the Monday date. No new teaser, no 'ver más', no upsell. This closes the loop so curiosity is not left dangling.",
  "Onboarding 'Kith te está investigando' screen, the same gap mechanism aimed at the user: show the gap 'Buscando a alguien que tenga lo que buscas y necesite lo que das', then close it with real items as the Nova/Claude calls return. Show 3 findings, one at a time, about 0.6-0.8 s apart, each a chip in kithGlass (e.g. 'Has liderado equipos de producto', 'Te mueves en Madrid'). Keep a minimum total of about 2.4 s so the work feels done, but tie every chip to an actual response; never a fake progress bar. The 'labor illusion / operational transparency' idea (Buell and Norton) was not checked in this pass and should be treated as unverified.",
  "Keep 'Por qué' as the one-tap answer to the hook: the sheet opens on the two reasons and the icebreaker, so every teaser can be resolved inside the app with at most one tap (the ethical line between teasing and baiting).",
  "Tokens: hook and labels in Theme.textPrimary (white) using semibold or larger weights only, because white on #1193FF is about 3.2:1. Gap capsules on kithGlass. Use Theme.noche only as text colour on light glass chips. No hex values in the views."
 ],
 "avoid": [
  "Any tap gate in front of information the app already has ('Abre tu carta', 'toca el sello', 'desliza para ver'). Studies show people would skip it, and the founder dislikes it.",
  "Fake or resetting timers, seconds ticking down, red urgency, 'expira pronto', 'solo quedan X', or 'X personas lo están viendo' (Mathur et al. 2019 dark patterns).",
  "Showing any piece of identity before the tap: first letter of the name, blurred real photo, company logo, or exact employer sector plus city combinations that make the person identifiable. Partial identity turns curiosity into a game of guessing who it is, and that is a privacy risk.",
  "Teasers that are not true, not specific, or not resolvable in the app ('Alguien especial te espera'). Every hint must come from the matching data and be checkable in 'Por qué'.",
  "Random or 'mystery box' rewards (variable-ratio surprise for its own sake). The surprise must come from how well the person fits, which keeps it ethical and makes the first proposal feel tailor-made.",
  "Leaving a gap open with no defined end: always say when it resolves ('en el café', 'el lunes').",
  "Haptic spam during the staged arrival (no haptic per chip or per ring segment), and more than one .success per moment.",
  "Arrival animations longer than about 1.6 s, or ones that cannot be skipped. Stagger with VoiceOver on. Motion with Reduce Motion on, which should get a 200 ms crossfade instead.",
  "Relying on 'less is more' ambiguity to raise liking; replications did not reproduce it.",
  "A Live Activity countdown in seconds days ahead of the coffee. Use the day and time until the last hour."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Fully predicted rewards add nothing; only better-than-expected outcomes do (reward prediction error)",
   "evidence": "Schultz 2016, 'Dopamine reward prediction-error signalling: a two-component response', Nat Rev Neurosci 17:183 (full text opened via pdftotext of https://www.pdn.cam.ac.uk/system/files/documents/2016-schultz-nrn-suppl.pdf). Schultz 2016 DCNS 18(1):23-32 abstract, seen only in search snippets (PMC and T&F pages blocked): activation when a reward beats prediction, baseline when it is fully predicted, depression when it falls short.",
   "apply_to_kith": "The surprise has to come from how well the person fits, not from chance. Before the reveal, never show the whole proposal (name, photo, role); a card that is already readable is a predicted reward. The positive error comes from the 'porque', and it must be specific and anchored to something the user wrote in the letter ('Busca a alguien que haya vendido a hospitales; tú lo hiciste 4 años'). Put the best fit first in 'Esta semana' so the first reveal beats expectations. Never put the most generic one first."
  },
  {
   "name": "Two-component response: fast unselective detection first, then valuation 50-300 ms later",
   "evidence": "Schultz 2016 NRN (opened): 'An initial brief, unselective and highly sensitive increase in activity... then quickly evolves into the main response component, which reflects subjective reward value'. It also cites that other systems 'require a further 50-120 ms to discriminate' and that the amygdala's value response follows '60-300 ms later'. Stimuli of greater 'physical intensity' amplify the first component.",
   "apply_to_kith": "Choreograph every reward moment in two beats. BEAT 1, salience (t=0): a strong physical event with no information. The seal breaks or the envelope pops, scale 1.0 to 1.05 with .spring(duration: 0.3, bounce: 0.3) and .impact(weight: .medium). BEAT 2, value (t=+280 ms): the content appears in a stagger (name, then role, then porque), 70-90 ms between lines, each with .spring(duration: 0.5, bounce: 0.12) plus 8 pt of upward offset and opacity. Fire .success on beat 2, not beat 1, so the reward haptic lands with the content. Under Reduce Motion: a 200 ms crossfade on each beat with the same haptics."
  },
  {
   "name": "Dopamine moves to the cue that predicts the reward, so cues must be consistent and honest",
   "evidence": "Schultz 2016 NRN (opened): the response appears to 'reward-predicting stimuli'. Context and resemblance to rewarded stimuli amplify the response through 'generalization', and neurons 'initially process every unidentified stimulus as a potential reward'.",
   "apply_to_kith": "Make the Dynamic Island the single cue for 'something real arrived'. Use the same expand and the same 3-dot glow for every real event (letter sent, proposal ready, mutual match, coffee today) and never for decoration or banners. If the island also animates for trivial things, the cue loses its value through generalization. The sealed envelope may only show when a real proposal sits behind it. Keep the cue grammar fixed (same shape, same color #1193FF, same haptic) so it 'charges' with meaning week after week."
  },
  {
   "name": "Uncertainty builds a sustained activation that ramps until the moment of the reward",
   "evidence": "Fiorillo, Tobler & Schultz 2003, Science 299:1898 (opened via pdftotext of https://www.pdn.cam.ac.uk/system/files/documents/2003-fiorillo-science.pdf): 'a sustained increase in activity that grew from the onset of the conditioned stimulus to the expected time of reward'. It was maximal at P=0.5 and absent at P=0 and P=1; 29% of 188 neurons showed it at P=0.5 against 9% at P=1.",
   "apply_to_kith": "The 'Kith is researching you' phase is the ethical anticipation ramp. Uncertainty goes in WHO, never in WHETHER. Make it 3-4 real steps read from Nova/LinkedIn, rising in intensity and slightly accelerating: 'Leyendo tu carta' (0.9 s), 'Mirando tu trayectoria: 8 años en producto' (1.0 s), 'Cruzando con 2.400 perfiles de Nova' (1.1 s), 'Hay alguien' (pause 0.5 s, then reveal). Total about 3.5 s, never more than 5 s, and skippable with a tap. Haptics rise: .impact(flexibility: .soft, intensity: 0.35 / 0.55 / 0.75), then .success at the reveal. The island grows in width at each step as a progress bar. Every text uses real data from the user (endowed effect plus credibility). No fake 'searching' if the API already answered: with demo data, use the same steps with the precomputed data."
  },
  {
   "name": "Omission creates a negative error, so an empty state must never look like a failed draw",
   "evidence": "Schultz (search abstract, DCNS 2016) and Fiorillo 2003 (opened): activity drops on unrewarded trials. Schultz NRN 2016 mentions 'conditioned inhibitors predicting reward omission'.",
   "apply_to_kith": "Never show a sealed envelope that opens empty, or a 'Buscando...' that ends in nothing. When there are no proposals, the empty state states a certainty up front ('Tu próxima carta llega el lunes a las 9:00') with an illustration that is calm, not empty. If the API fails, fall back silently to demo mode rather than an error at the peak. A 'no' to a proposal costs nothing: the card leaves with .spring(duration: 0.35, bounce: 0) and a .selection haptic, with no sad sound or loss copy."
  },
  {
   "name": "Wanting is not liking: dopamine drives wanting, not pleasure, so design for real liking (the coffee)",
   "evidence": "Berridge & Robinson 1998, Brain Res Rev 28:309-369 (opened via pdftotext): incentive salience 'transforms the neural representation of a stimulus into an object of attraction', and dopamine systems 'do not mediate the hedonic impact of a stimulus'. Wanting and liking are 'separate psychological components of reward'.",
   "apply_to_kith": "Every wanting cue (envelope, island, notification) must lead to the real liking, which is meeting someone who helps you. It must not lead to more time in the app. Limit to a maximum of 3 proposals a week, with a closed ending ('Esta semana, hecho. Nos vemos en el café.'). There is no pull-to-refresh for proposals, no infinite deck, no streaks. Measure liking (coffees that happened, post-coffee rating 'Volverías a verle?'), not sessions a day. The biggest peak is reserved for the true mutual match and the phone tap at the coffee, which is where the liking actually happens."
  },
  {
   "name": "Fixed schedule with variable content, not a variable-ratio schedule",
   "evidence": "Unverified (search results only, not opened): Monge Roffarello, Lukoff & De Russis, CHI 2023, 'Defining and Identifying Attention Capture Deceptive Designs', 11 types including Infinite Scroll. The authors' CHI 2022 paper includes pull-to-refresh. Fiorillo 2003 (opened) shows uncertainty about WHETHER is what peaks wanting at P=0.5, and that is exactly the slot-machine mechanism to avoid.",
   "apply_to_kith": "'Certainty of when, surprise of who.' Proposals arrive on a fixed day and hour (Monday 9:00, one notification, copy 'Ha llegado tu carta de esta semana'). Inside there is always at least one good proposal (P close to 1 on whether), and the variable part is the person and the reason. No 'tira otra vez', no random rewards for opening the app, no notifications with loss framing ('Te lo estás perdiendo')."
  },
  {
   "name": "Habituation: the novelty response fades with repetition, so vary the content and keep the grammar",
   "evidence": "Schultz 2016 NRN (opened): 'The response of dopamine neurons to an initial novel stimulus decreases with stimulus repetition'.",
   "apply_to_kith": "The full reveal choreography (about 1.2 s) only plays the first time each proposal is opened. Revisits show it straight away (0.25 s fade). The second and third proposals of the week use a shorter beat 1 (0.2 s). What changes each time is the content (reason, porque, small symbol chosen from the person's area), not the animation, so it stays fresh without becoming noise."
  },
  {
   "name": "Anticipation has value of its own (savoring), so 'this week' is a reward in itself",
   "evidence": "Loewenstein 1987, Economic Journal 97:666-684 (seen only in search summaries, PDF not opened, unverified): people valued a kiss from a movie star 3 days later more than an immediate one.",
   "apply_to_kith": "Once a coffee is confirmed, give the waiting room to breathe. In Quedadas: 'Jueves 10:00 · Faltan 2 días' in kithDato, a short preview card ('De qué hablaréis: pricing B2B'), and on coffee day a Dynamic Island 'Hoy, café con R. a las 10:00'. Do not delay the first proposal artificially after onboarding: the anticipation there is the 3.5 s research phase, and the reward must arrive in the same session (peak-end of onboarding)."
  }
 ],
 "do": [
  "Sending the letter (end of onboarding, 100%): the letter folds in 2 steps (.spring(duration: 0.35, bounce: 0)), rises toward the Dynamic Island with .spring(duration: 0.55, bounce: 0.08), and the island 'swallows' it as it widens from its native size to +40 pt and back with .spring(duration: 0.4, bounce: 0.35). Haptics: .impact(weight: .light) when the fold starts, .impact(weight: .medium) on contact with the island, .success 150 ms later. Copy: 'Enviada.' Then go straight into the research phase. No 'toca para enviar' button after the last question: answering the last question sends the letter.",
  "Research phase (about 3.5 s, tap to skip): 3 lines with real user data ('Leyendo tu carta' / 'Tu trayectoria: {headline Nova}' / 'Cruzando con {n} perfiles' / 'Hay alguien.'), rising .impact(flexibility: .soft, intensity: 0.35/0.55/0.75), and an island that widens like a progress bar. With VoiceOver, announce each step through accessibility announcement and do not hurry it.",
  "Reveal in two beats: beat 1 at t=0 (seal or pop, scale 1.05, .spring(duration: 0.3, bounce: 0.3), .impact(weight: .medium)); beat 2 at t=+280 ms (name, then role, then 'porque' in a stagger of 80 ms, .spring(duration: 0.5, bounce: 0.12), .success). EncajeRing starts its count-up only after beat 2.",
  "'Esta semana' shows at most 3 items, ordered by fit (best first). Each sealed one has an honest, concrete hint of up to 60 characters in semibold white on blue, for example 'Montó un marketplace B2B · 92 % encaje'. The curiosity gap is about the person, not about whether there is someone.",
  "A closed ending when the week is done: a final card on FondoKith .red, 'Esta semana, hecho.' plus 'Tu próxima carta: lunes 9:00', and no more deck. The peak-end rule puts the end on calm satisfaction.",
  "Mutual match = the biggest peak, and a rare one: keep the existing MatchView spring(duration: 0.8, bounce: 0.45) and .success only there and at the phone-tap reveal. Lower ordinary reveals to bounce 0.12-0.3 so the match stands out by contrast.",
  "A single 'Kith' cue on the Dynamic Island for real events (letter sent, proposal ready, match, coffee today): same shape, same #1193FF glow (Theme.accent), same .impact(weight: .medium). Never for banners or promotion.",
  "Haptic map, kept coherent: .selection = choosing a chip or changing an option; .impact(light) = moving forward a screen or accepting; .impact(medium) = physical event (seal, island contact); .success = only 100% onboarding, reveal of value, mutual match, phone tap. Never two .success within 1 s.",
  "Reduce Motion: every beat becomes a 200 ms crossfade with the same delays and haptics. The two-beat rhythm survives without movement.",
  "Measure liking: coffee held and 'Volverías a verle?' after the coffee. Use that, not opens, as the success metric for the demo and the pitch ('Kith optimiza cafés buenos, no minutos en pantalla'). It is also a business argument."
 ],
 "avoid": [
  "Variable-ratio rewards: 'tira otra vez', reshuffling the deck, pull-to-refresh on proposals, random bonuses for opening the app (Monge Roffarello et al. CHI 2023 attention-capture patterns, unverified in full text).",
  "Infinite or bottomless decks: hard cap of 3 a week and an explicit end card.",
  "Showing the full proposal before the reveal (a predicted reward means zero prediction error), or putting the generic proposal first.",
  "False anticipation: a 'buscando' spinner when the data is already there, or longer than 5 s, or not skippable. Fake steps that do not use the user's real data.",
  "A sealed envelope or animation that ends empty, or an error at the moment of the peak (an omission dip). On failure, use silent demo fallback.",
  "Overusing .success or the Dynamic Island for trivial things: through generalization the cue loses value and stops meaning 'real reward'.",
  "Loss framing, streaks, guilt ('Te lo estás perdiendo', 'Llevas 3 semanas sin...') and notifications outside the fixed weekly schedule, plus the coffee reminder.",
  "Repeating the full choreography on every revisit: after the first reveal of each proposal, a 0.25 s fade.",
  "High bounce (>0.3) on ordinary moments: it flattens the contrast with the mutual match.",
  "Small body text in white regular on #1193FF (3.2:1): hints and porque in semibold of at least 17 pt, or on a glass chip."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Peak-end rule: design the peak and the ending; the length of the middle matters little",
   "evidence": "I read NN/g 'The Peak-End Rule' (nngroup.com/articles/peak-end-rule). People weight 'intense positive or negative moments (the peaks) and the final moments' most heavily. NN/g recommends amplifying positive peaks, treating negative peaks seriously, and ending on a high note. Its examples are TurboTax's celebration at the end of the flow and progress indicators that speed up near the end, which feel faster. Duration neglect and the 1993 Kahneman cold-water study came only from search snippets: not opened.",
   "apply_to_kith": "Kith has four peaks: (1) the first proposal after onboarding, (2) the mutual match (MatchView), (3) the tap-and-reveal in person (RevealView), which is the biggest, and (4) the network growing ('Tus kith'). It has three endings: the end of onboarding, the end of the encounter, and the end of each session in Hoy. Spend the motion and haptics budget there and keep everything else calm. Today the encounter ends on RatingView ('¿Os ha servido?' plus a grey 'Más tarde'), which is a question and not a high. The reveal also happens at the START of the coffee, so asking whether it helped at that point is premature."
  },
  {
   "name": "Tiers of celebration: rare, earned, scaled to significance (hedonic adaptation)",
   "evidence": "I read Asana's 'Celebrations revamped' post (asana.com/inside-asana/new-celebrations): 'Celebrations don't appear every time you complete a task'. A run of completions makes one more likely. The Zapier write-up and the NN/g surface vs deep delight split (surface delight cannot rescue a weak core) came from search snippets only.",
   "apply_to_kith": "Use fixed tiers, not random rewards. Randomness would be a slot-machine pattern, and the founder asked for ethical design. Tier S: the in-person reveal, the first proposal ever, and the first kith. Tier A: the mutual match and network milestones (1, 3, 5, 10 kith, first presentación). Tier B: accepting a proposal and sending the letter. Tier C: chip selection. Each Tier S/A moment plays its full choreography only ONCE per object: persist the celebrated ids in @AppStorage (e.g. a 'celebrados' Set<String> encoded as JSON). Reopening a revealed conexión shows the final state at once."
  },
  {
   "name": "Haptics have to match the animation and carry their documented meaning",
   "evidence": "I read Apple HIG 'Playing haptics'. Use system patterns according to their documented meanings, keep them consistent, and 'match the intensity and sharpness of a haptic with the intensity and sharpness of the animation it accompanies'. Avoid overuse, and prefer short haptics on discrete events. Success = 'task or action has completed'. Impact = 'a view snaps into place' or a collision. Selection = values changing. Custom haptics are allowed when no system pattern fits.",
   "apply_to_kith": "Today EncounterFlowView fires .success the moment revealCount changes, while RevealView's spring (0.9 s, 0.1 s delay) is still unblurring. Haptic and visual peak are out of sync. MatchView fires .success at the START of a 0.8 s spring, not when the circles touch. Fix: drive a separate @State 'pico' trigger at the exact frame of contact or focus (see the timelines below). Only Tier S/A use .success. Tier B uses .impact(weight: .light). Tap failure uses .warning, never .error."
  },
  {
   "name": "Fast payoff: ceremony is short and can be skipped",
   "evidence": "The Duolingo motion principles ('get to the point, respect the learner's time', 'find a rhythm/beat') came only from a search summary: not opened. I read the Duolingo blog 'streak milestone design animation': timing is 'everything in animation', there were several rough passes to tune rhythm, milestones are framed as power-ups and paired with a square share card, and retention was reported as positive but unquantified.",
   "apply_to_kith": "Hard ceilings: Tier S ≤ 1.6 s to the CTA, Tier A ≤ 1.0 s, Tier B ≤ 0.4 s. A tap anywhere during a choreography jumps to the final state without animation (withTransaction disablesAnimations). Every sequence has one clear beat (the fusion), not several small ones. Milestones (first kith, 5 kith) get a shareable square card rendered with ImageRenderer. It shows only the user's own count and the Kith wordmark in one ink, never the other person's data."
  },
  {
   "name": "Celebrate with the brand's own vocabulary, not generic confetti",
   "evidence": "From the Duolingo blog I read: they rejected generic metaphors (fire, candles) in favour of an ownable, universal motif (the phoenix). The Kith logo concept is 'Se funden' (metaballs fusing), already in project memory.",
   "apply_to_kith": "Kith's peak gesture is two shapes FUSING (metaball), echoing the logo. Use it in MatchView (two white glass circles merge) and at the reveal (two drops fuse, then the avatar appears). Use a short burst of 14–20 glass bubbles in white/Theme.hielo/Theme.cielo rising from the fusion point over FondoKith. No multicolour confetti: it is off-brand and noisy on #1193FF."
  },
  {
   "name": "Negative peaks weigh as much as positive ones",
   "evidence": "NN/g peak-end article (read): frustration is a remembered peak. Error endings need an explanation and a next step, and must not blame the user (their Spotify example).",
   "apply_to_kith": "The tap flow's failure copy 'No ha llegado la confirmación del otro iPhone. Probad otra vez.' arrives after a silent 30 s wait. Show progress during the wait. On failure use .warning plus a soft card on the blue with a single retry. Onboarding send and the investigation must never end on a red error: fall back to demo data silently (the app already has intentar fallback). The last screen of onboarding must always be the proposal, never an alert."
  },
  {
   "name": "Ask for evaluation after the experience, not at its peak (Hinge We Met)",
   "evidence": "From search only, not opened: Hinge help center 'What is We Met'. Hinge asks 'a few days after exchanging phone numbers' whether you went on the date and want to see them again. The feedback is private and only feeds the algorithm.",
   "apply_to_kith": "Move RatingView out of the reveal flow. After 'Guardar' comes the positive ending (see the timeline below). '¿Os ha servido?' becomes a card in Quedadas or Hoy about 75 min after the tap (coffee = 1 h), or on the next app open, with the same 2-tap privacy copy. For the demo you can keep it reachable from the quedada detail. This also removes one screen and two taps from the peak flow, which matches the founder's ask for fewer taps."
  }
 ],
 "do": [
  "REVEAL (Tier S, RevealView). Swap Theme.background for FondoKith(fondo: .match) with white type. The avatar ring becomes white 3 pt (Theme.accent on blue is invisible). Choreography, driven by KeyframeAnimator or chained Task.sleep on @State, all relative to the moment the tap is confirmed:",
  "  t=0 ms: two KithArtwork(.drop) shapes, white, slide in from the left and right edges toward the centre, spring(duration: 0.45, bounce: 0.15). Custom Core Haptics 'two hearts' pattern: transient intensity 0.5 sharpness 0.3 at 0 ms, transient intensity 0.8 sharpness 0.4 at 110 ms. Fallback: .impact(weight: .medium).",
  "  t=380 ms: the drops fuse (metaball: Canvas with context.addFilter(.alphaThreshold(min: 0.5)) over blur 12). At contact set pico=true, which fires .sensoryFeedback(.success, trigger: pico). The bubble burst starts at the same frame: 16 bubbles of 6–18 pt, white at 0.5–0.9 opacity, rising 120–220 pt with ±40 pt drift, fade out over 1.1 s, easeOut, in a TimelineView(.animation) Canvas.",
  "  t=420 ms: the fused shape morphs into the avatar. Blur 24→0, scale 0.7→1.0, spring(duration: 0.55, bounce: 0.3).",
  "  t=650 ms: name, .kithDisplay large and white, opacity 0→1 with offset y 12→0, spring(duration: 0.5, bounce: 0.15). Puesto · empresa follows at +90 ms (semibold, white at 0.9).",
  "  t=900 ms: 'Empieza por aquí' question card on kithGlass. InfoTiles follow at +60 ms stagger each. CTA at t=1300 ms.",
  "  Post AccessibilityNotification.Announcement(\"Ya sois kith. \\(nombre), \\(puesto) en \\(empresa)\") at t=0. With VoiceOver or Reduce Motion: render the final state immediately with a 200 ms crossfade. Keep the .success haptic (it is not motion).",
  "REVEAL END copy: headline above the avatar becomes 'Ya sois kith' (was 'Conexión hecha'). CTA becomes 'Listo' and saving is automatic: the connection already exists server-side, so 'Guardar en mi red' becomes an extra tap. The ending screen after Listo: the 'Tus kith' counter ticks N→N+1 with .contentTransition(.numericText()) and .impact(weight: .light) on the tick. The new avatar shrinks (matchedGeometryEffect or scale 1→0.3 plus offset) into the Kith tab item. Then dismiss on its own after 1.2 s, or on tap.",
  "If this is the user's FIRST kith (milestone): replace the ending with a milestone card. 'Tu primer kith.' Sub: 'El primero de muchos cafés.' Add a 'Compartir' secondary button (ImageRenderer square card, the user's own data only) and a .success haptic. Show it once.",
  "MATCH (Tier A, MatchView). On FondoKith(.match), replace the two stroked Theme.accent/accentAlt circles with two white glass circles (kithGlass, 120 pt) that approach from ±150 pt. spring(duration: 0.6, bounce: 0.3); fuse via metaball at ~520 ms and fire .success THEN (not at onAppear). One small burst of 10 bubbles. Text at 650 ms, CTAs at 850 ms. Headline: 'Es mutuo.' Sub: '\\(rol) también quiere ese café. Kith ya os ha buscado sitio.' (or '…Elige sitio y hora.' when there is no propuestaKith). Rename the 'Luego' button to 'Más tarde' in white semibold, not textSecondary grey on blue.",
  "FIRST PROPOSAL after onboarding (Tier S, the dopamine prediction-error moment). The letter goes up into the Dynamic Island. At contact, .impact(weight: .light). The island-shaped capsule expands to show 'Enviada' plus a checkmark with .symbolEffect(.bounce) and a .success haptic, about 350 ms after contact. Investigation steps then follow in the island or under it, each with a checkmark plus .selection. The durations SHRINK toward the end (NN/g: progress that speeds up near the end feels faster): 'Leyendo tu LinkedIn…' 1.0 s, 'Cruzando con la red de Nova…' 0.8 s, 'Buscando quién te necesita…' 0.6 s, 'Uno encaja.' 0.4 s. The proposal envelope then drops out of the island (reverse of the send). Three fit reasons appear staggered by 150 ms: 'Busca lo que tú ofreces: …', 'Ofrece lo que tú buscas: …', 'Respeta tu regla: …'. The surprise comes from the FIT, which is why the reasons are concrete and taken from the user's own answers (IKEA effect).",
  "Tier B moments (accepting a proposal in Hoy, confirming a quedada): .impact(weight: .light) when the card lands and a 0.35 s spring(bounce: 0.2). No particles. PropuestaKith.swift currently fires .success on yoAcepto: downgrade it to .impact(weight: .light) unless the acceptance completes the match (both accepted), which is Tier A.",
  "Negative peak (tap timeout). During the 30 s retry loop, show a pulsing ring around the two phone glyphs plus 'Esperando al otro iPhone…'. On failure: .warning haptic. Copy: 'Casi. Volved a juntar los iPhone.' with ONE button 'Probar otra vez', on kithGlass over FondoKith. Never send the user back to the start of the flow.",
  "Move RatingView to ~75 min after the reveal: a card in Quedadas or a notification 'Qué tal el café con \\(nombre)?'. Two buttons 'Sí, mucho' / 'No tanto', a .selection haptic, then a one-line close: 'Gracias. Lo usamos para afinar tu próximo café.' End there. No second question.",
  "Network milestones (3, 5, 10 kith; first presentación sent; first presentación that leads to a coffee) each get a Tier A one-time card in Kith/Red: big .kithDisplay number with numericText, one line of copy ('Cinco kith. Ya tienes red.'), .success haptic, share option. Persist the ids already celebrated.",
  "Implementation notes: centralise the timings in Theme as tokens (e.g. Theme.Motion.revealFusion = 0.38, Theme.Motion.peakSpring = Animation.spring(duration: 0.55, bounce: 0.3), Theme.Motion.fade = .easeInOut(duration: 0.2)). Every view reads the shared accessibilityReduceMotion branch from one helper, and the haptic tiers live in Haptics.* (Haptics.pico(), Haptics.aterriza(), Haptics.eleccion(), Haptics.aviso()). Check CHHapticEngine.capabilitiesForHardware().supportsHaptics before playing the custom pattern."
 ],
 "avoid": [
  "Generic multicolour confetti or emoji rain: off-brand on #1193FF, and it reads as cheap. Use white/ice glass bubbles and the fusion motif instead.",
  "Firing .success anywhere other than true completions (reveal, mutual match, letter sent, milestones). Do not use it on single-sided acceptance, chip taps, or screen appears (HIG: consistent, documented meaning, avoid overuse).",
  "Haptics that fire at the start of an animation instead of at its visual contact or peak. This is the current bug in EncounterFlowView/RevealView and MatchView.",
  "Replaying a Tier S/A celebration when the user reopens a conexión or match. Celebrate once per object, then show the final state instantly.",
  "Random or variable-ratio rewards to drive compulsion (slot-machine pattern), streak-loss threats, or 'please don't go' interstitials at exit (NN/g: they create a negative final impression). The founder explicitly wants ethical design.",
  "Ceremonies longer than ~1.6 s, or ones that block input. Every choreography must be skippable with a tap and must keep the content accessible to VoiceOver from t=0 (opacity-0 views are hidden from VO, so do not gate content on animation for VO users).",
  "Ending any flow on a question, a grey 'Más tarde', an alert or a red error. The last frame of onboarding, the reveal and the rating has to be positive and closed.",
  "Asking '¿Os ha servido?' right after the tap-reveal: the coffee has not happened yet.",
  "Dark Theme.background or RadialGradient(Theme.background) behind peaks (RevealView, MatchView, EncounterFlowView ZStack). Use FondoKith so the peak happens on the brand blue.",
  "Small grey Theme.textSecondary body copy on the blue during peaks: it falls below contrast. Use white semibold at ≥17 pt, or put small text on kithGlass."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Use each system haptic only for what Apple documents it for, and keep its meaning the same everywhere",
   "evidence": "Apple HIG 'Playing haptics' (opened, via developer.apple.com/tutorials/data/design/human-interface-guidelines/playing-haptics.json): 'Use system-provided haptic patterns according to their documented meanings', 'Use haptics consistently… a clear, causal relationship between each haptic and the action that causes it'. iOS meanings: Notification = the outcome of a task; Impact = a physical metaphor ('a tap when a view snaps into place'); Selection = 'while the values of a UI element are changing'.",
   "apply_to_kith": "Kith gets a fixed vocabulary of 6 haptics. selection = picking a chip or option. impact soft = something lands or settles (a segment fills, an envelope lands). impact rigid = crossing a gesture threshold (swipe back, pull). success = only for real outcomes: onboarding 100%, letter sent into the Island, mutual match, phone-tap reveal. error = a failed user-started action (not in demo mode). One signature Core Haptics pattern each for 'send' and 'reveal'. Nothing else vibrates."
  },
  {
   "name": "Causality and harmony: the haptic fires on the frame where the visual hits, with matching character",
   "evidence": "WWDC19 'Designing Audio-Haptic Experiences' (session 810, opened): Causality ('it must be obvious what caused it'), Harmony ('things should feel the way they look'). In their demo, adding latency between the visual and the haptic broke the illusion. HIG: 'match the intensity and sharpness of a haptic with the intensity and sharpness of the animation'. Kaaresoja's latency guidelines (Glasgow thesis, summary only, full text not verified) put tactile latency at 5 to 50 ms, and 100 ms visual with 55 ms tactile for visual+tactile.",
   "apply_to_kith": "Fire the haptic when the animation makes contact, not on the button tap, if the two are more than about 50 ms apart. Use withAnimation(_:completionCriteria:.logicallyComplete){…} completion: { hapticTrigger += 1 } or a keyframeAnimator trigger set to the contact time. Bouncy springs pair with .impact(flexibility: .soft). Snappy springs (bounce 0 to 0.1) pair with .impact(flexibility: .rigid). Never put a heavy impact on a soft, glassy blue UI: Kith's material is water and glass, so the default sharpness is low (0.2 to 0.4)."
  },
  {
   "name": "Utility and moderation: a haptic budget, and the '100 times' test",
   "evidence": "HIG: 'Avoid overusing haptics… the best haptic experience is one that people may not be conscious of, but miss when it's turned off'. 'prefer playing short haptics that complement discrete events'. WWDC19-810: 'imagine using it 100 times more… are you overwhelmed?', 'Are you tempted to add more? Well, maybe don't… it will diminish the value of what's really important.'",
   "apply_to_kith": "Rules: at most 1 haptic per user action; never 2 haptics less than 250 ms apart, except inside a designed pattern; at most 2 signature patterns in the whole app (send and reveal). success never plays for routine taps such as 'accept proposal' when nothing mutual happened yet. Scrolling, tab switches, opening sheets, loading and appearing content get no haptic. This scarcity keeps the send and reveal moments feeling premium (the peak-end rule)."
  },
  {
   "name": "Custom patterns only for peaks, built from transient and continuous events with tuned sharpness",
   "evidence": "HIG Custom haptics: 'nongame apps might also use custom haptics to provide a richer, more delightful experience'; the building blocks are transient and continuous events with intensity and sharpness. Core Haptics docs (hapticSharpness, opened): 0.0 to 1.0, 'low sharpness… round and organic… high sharpness… crisp and precise'. WWDC19-810: anticipation means ramping up, then cutting off for 'a clear action-reaction'; the ghost effect means that in a fast run of 4 transients people perceive about 3.",
   "apply_to_kith": "Signature SEND (envelope into the Dynamic Island): a continuous event at t=0, 0.32 s long, intensity ramping 0.15 to 0.55 through a parameter curve, sharpness 0.25 (the envelope rising). Cut it off. A transient at t=0.34 s, intensity 0.85, sharpness 0.45 (the Island 'swallows' it, timed to the frame where the envelope disappears into the pill). A transient at t=0.52 s, intensity 0.35, sharpness 0.2 (the Island settles back after its bounce). Signature REVEAL (tap phones): a heartbeat of 2 transients, (t=0, i 0.6, s 0.3) and (t=0.14 s, i 0.9, s 0.5), then .success at about 0.45 s when the name and photo resolve. Ship both as AHAP files or CHHapticPattern in a single Haptics.swift."
  },
  {
   "name": "Prepare and handle the engine so it is fast and robust",
   "evidence": "UIFeedbackGenerator.prepare() docs (opened): the generator stays prepared 'typically seconds', and calling prepare immediately before triggering does not help. Core Haptics 'Preparing your app to play haptics' (opened): check capabilitiesForHardware().supportsHaptics, set stoppedHandler and resetHandler before starting, and restart and recreate players in the reset handler. Some devices (iPad, Vision Pro) have no haptics.",
   "apply_to_kith": "SwiftUI .sensoryFeedback manages prepare itself. Use it for the whole vocabulary. Create one CHHapticEngine lazily in Haptics.swift with isAutoShutdownEnabled = true, and resetHandler and stoppedHandler that restart it and rebuild the players. Call try? engine.start() in onAppear of the letter screen and the encounter screen, about 1 s before the peak, never on the tap itself. If supportsHaptics is false, or the engine throws, fall back silently to .sensoryFeedback(.success). The visual has to carry the moment on its own, because the simulator and iPads have no haptics."
  },
  {
   "name": "Not every SensoryFeedback case plays on iPhone",
   "evidence": "SwiftUI SensoryFeedback docs (opened): .increase/.decrease say 'Only plays feedback on watchOS and visionOS'; .start/.stop say 'Only plays feedback on watchOS'; .levelChange says 'Only plays feedback on macOS'; .alignment plays on iOS and macOS; .pathComplete plays on iOS only. .press(_:) and .release(_:) (PressFeedback .button/.buttonIconOnly/.tab/.toggle/.slider) are new in iOS 26.0. I did not verify whether press plays on every iPhone.",
   "apply_to_kith": "Never use .increase for 'match score went up' or .start for 'investigation started': they are silent on iPhone. Use .alignment when a dragged envelope or card snaps into its slot. Use .press(.button) behind if #available(iOS 26, *) only on the 1 or 2 primary CTAs ('Enviar', 'Quedamos'), not on every button."
  },
  {
   "name": "Haptics stay optional and accessible",
   "evidence": "HIG: 'Make haptics optional. Let people turn off or mute haptics, and make sure people can still enjoy your app… without them.' 'Prefer using haptics to complement other feedback.' (The system 'System Haptics' switch is respected by feedback generators. That part is from memory, not verified on the page.)",
   "apply_to_kith": "Add @AppStorage(\"kith.haptics\") var vibracion = true with a toggle 'Vibración' in Yo › Ajustes. Gate every Haptics.* call and every sensoryFeedback condition with it. With Reduce Motion on, keep the haptics (they are not motion) but replace the continuous ramp in SEND with a single transient (i 0.7, s 0.35), because the visual flight is also replaced by a 200 ms fade. With VoiceOver on, auto-advance is disabled, so selection plays on the chip tap and nothing plays on advance. Every haptic moment also has a visual change and a VoiceOver announcement (for example 'Carta enviada')."
  }
 ],
 "do": [
  "Create ios/Kith/Theme/Haptics.swift (it does NOT exist today: the task text mentions it, but grep finds no Haptics type; only 7 ad-hoc .sensoryFeedback calls). Use a single enum `KithHaptic { case elegir, asentar, umbral, logro, error, enviar, revelar }`, a `Haptics.play(_:)` for imperative use, and a View modifier `.kithHaptic(_:trigger:)` that wraps sensoryFeedback and checks the user's 'Vibración' setting.",
  "Mapping: elegir = .selection; asentar = .impact(flexibility: .soft, intensity: 0.5); umbral = .impact(flexibility: .rigid, intensity: 0.45); logro = .success; error = .error; enviar and revelar = Core Haptics patterns with a .success fallback.",
  "Onboarding chip (single choice): .selection at touch-up, on the chip's state change. Auto-advance about 400 ms later with NO extra haptic, so each screen gives exactly one pulse. Two pulses 400 ms apart feel like a stutter. A new tap within the 400 ms restarts the timer and plays .selection again, never more than one per tap.",
  "Onboarding multi-select chips (for example availability): .selection on every toggle (already done in DisponibilidadChips). The 'Seguir' button plays nothing extra.",
  "Progress bar at the top: no haptic on intermediate segments, so the visual fill does the endowed-progress work. When the last segment reaches 100%, the bar fills with .spring(duration: 0.45, bounce: 0.25) and .success (logro) fires on its completion callback. That is the only success in onboarding before the send.",
  "Swipe right to go back: .impact(rigid, 0.45) (umbral) once, when the drag crosses the commit threshold (for example 35% of width or 600 pt/s predicted velocity). Play it again only if the finger crosses back and forth. This copies the iOS swipe-action feel.",
  "Letter send (the 'Abre tu carta' step is removed; the letter just goes): letter folds into the envelope with .spring(duration: 0.4, bounce: 0.1), plus asentar (soft 0.5) when the flap closes. The envelope then flies up into the Dynamic Island with .spring(duration: 0.55, bounce: 0.18), and the Island 'gulps' with a scale of 1.0 → 1.08 → 1.0 over .spring(duration: 0.35, bounce: 0.35). Play the ENVIAR pattern so its 0.34 s transient lands on the frame where the envelope disappears into the pill. Start the engine in onAppear of the letter screen.",
  "On devices without a Dynamic Island (SE, notch): same timing, but the envelope exits through the top safe area. Keep the pattern the same, because the haptic carries the 'swallowed' feeling where the visual target is weaker.",
  "'Kith está investigando' screen (reading your LinkedIn through Nova): NO haptics during the scanning lines or rotating steps. Waiting must be silent. When the result is ready, one asentar (soft 0.5) as the first proposal card lands. If the fit is exceptional, use logro instead, but only once per day.",
  "Esta semana: proposal cards appear silently. Tapping a sealed envelope to open it gives asentar when the seal breaks (the visual contact). 'Me apetece' / accept gives .selection (your choice). When the other person has also accepted (mutual), logro (.success) plays together with the match visual. Change PropuestaKith so .success no longer plays on your own accept.",
  "Fix in Views/Meetups/PropuestaKith.swift:71: `.sensoryFeedback(.success, trigger: quedada.yoAcepto == true)` also fires when the value flips true→false, which would play success on an undo or a reload. Use `.sensoryFeedback(.success, trigger: quedada.yoAcepto) { _, new in new == true }`, or better, trigger only on a mutual state. Also check that ProposalsView's .impact(light) on `aceptadas` and PropuestaKith's .success don't both fire on the same accept (possible double haptic; I did not verify that both are on screen together).",
  "Reveal (tap phones, EncounterFlowView): replace the plain .success on revealCount with REVELAR. Heartbeat 0 / 0.14 s, then success at about 0.45 s, synced to the photo and name unblurring with .spring(duration: 0.6, bounce: 0.2). This is the app's peak and should be the strongest haptic anywhere.",
  "EventView shake: .impact(weight: .heavy) is too harsh for the soft glass style. Use .impact(flexibility: .solid, intensity: 0.7) on shake detection, and logro only if the shake actually produced a match.",
  "RevealView 'Sí/No' private rating: .selection is right. Leave it.",
  "Tab bar (iOS 26 split bar with the separate Yo button): no custom haptic on tab change, to match system tab bars. Optionally, on iOS 26 only, `.sensoryFeedback(.press(.tab), trigger:)` behind #available, and only if testing shows it does not feel like noise.",
  "Primary CTAs on iOS 26: `.sensoryFeedback(.press(.button), trigger: isPressed)` on 'Enviar' and 'Quedamos' only. Fall back to nothing on iOS 17 to 25, since SoftPressStyle's scale animation carries the press there.",
  "Errors: .error only when an action you started fails and is not recovered (for example sending the letter failed and it was not queued). In demo mode, or when the app silently falls back to cached data, play no error haptic. Add a short line: 'No ha salido. Lo reintento en cuanto haya red.'",
  "Notification permission prompt (asked after the first proposal): no haptic on showing it. If granted, a single asentar.",
  "Rhythm rule to enforce in code review: before adding any haptic, check whether a haptic already fires within 250 ms or in the same gesture. If one does, drop the new one.",
  "Add 'Vibración' (on by default) to Yo › Ajustes with the caption 'Pequeños toques cuando algo importante pasa.' It is persisted in @AppStorage and checked by Haptics.swift.",
  "Test on a real iPhone (the simulator has no haptics). Run every flow 10 times in a row (the '100 times' test) and cut any haptic that starts to feel like noise."
 ],
 "avoid": [
  "Using .success for anything that is not a real outcome: tab changes, accepting your own side of a proposal, opening a card, or each onboarding step. If success is everywhere it stops feeling like a reward.",
  "Haptics on appear, scroll, loading, the investigating animation, or skeletons. Long or repeated haptics during waiting dilute meaning (HIG: prefer short haptics for discrete events).",
  "Firing the haptic on the button tap when the visual payoff lands 300 to 600 ms later, such as the envelope reaching the Island. That latency mismatch breaks causality. Trigger on animation completion or a keyframe instead.",
  "Heavy or rigid impacts on the blue glass UI. Default to soft flexibility and sharpness 0.2 to 0.45. Rigid is only for gesture thresholds.",
  "Two haptics on the same gesture, such as selection on chip tap plus impact on auto-advance 400 ms later, or impact(light) plus success on the same accept.",
  "SensoryFeedback cases that are silent on iPhone, such as .increase, .decrease, .start, .stop and .levelChange, used as if they did something.",
  "Calling prepare() or engine.start() right before playing (no latency benefit), or keeping a CHHapticEngine running for the whole app. Start it about 1 s before a known peak and let it auto-shut down.",
  "Relying on haptics alone to convey state. Every haptic needs a visual change and a VoiceOver announcement, because iPads, the simulator and users with haptics off feel nothing.",
  "Variable-reward or slot-machine haptics (random strong buzzes to drive compulsive checking) and haptic nags for unread proposals. These are dark patterns, and haptics should only confirm what the user did or a real mutual outcome.",
  "More than 2 custom signature patterns in the app. Send and reveal must stay rare to stay premium."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Springs everywhere; set duration first, then bounce",
   "evidence": "WWDC23 'Animate with springs' (developer.apple.com/videos/play/wwdc2023/10158, opened): springs take a perceptual duration and a bounce from -1 to 1; ~0.15 is a small bounce, 0.3 is noticeably bouncy, above ~0.4 'may feel too exaggerated for a UI element'; when unsure use bounce 0. Formula: stiffness=(2π/duration)², damping=1-4π·bounce/duration (bounce≥0). Not verified: the exact values of the .smooth/.snappy/.bouncy presets. The doc pages did not render; I recall bounce 0, about 0.15 and about 0.3 at 0.5 s.",
   "apply_to_kith": "origin/main uses about 25 different ad-hoc springs (0.24/0.15, 0.3/0.4, 0.4/0.5, 0.28/0.4, 0.8/0.45…). Several go past 0.4 bounce: AltaView:363 (0.4, bounce 0.5), MatchView (0.8, bounce 0.45), MeetupDetailView:288 (0.3, bounce 0.4), RevealView:186 (0.28, bounce 0.4). Add ONE token enum in Theme.swift, `enum Movimiento`, and use only these: `toque = .spring(duration: 0.25, bounce: 0.2)` (press and chip scale); `elegir = .spring(duration: 0.3, bounce: 0.3)` (chip selected, checkmark pop); `pasar = .spring(duration: 0.45, bounce: 0.12)` (screen or card changes, onboarding steps); `entrar = .spring(duration: 0.5, bounce: 0.15)` (staggered content appearing); `llegar = .spring(duration: 0.6, bounce: 0.3)` (ONLY peak moments: match, reveal, letter delivered); `asentar = .spring(duration: 0.4, bounce: 0)` (anything moving toward or into the island, sheets, the tab bar expanding); `fundido = .easeOut(duration: 0.2)` (the Reduce Motion substitute for all of them). Cap bounce at 0.35. Move any 'muelle' modifiers out of Haptics.swift into Theme so there is one place for motion."
  },
  {
   "name": "Bounce only when the gesture carries momentum",
   "evidence": "WWDC18 'Designing Fluid Interfaces' (developer.apple.com/videos/play/wwdc2018/803, opened): start with 100% damping (no overshoot). Music uses 100% damping for tap-to-open because a tap has no momentum, and 80% damping for swipe-to-dismiss because a swipe does.",
   "apply_to_kith": "Taps that open or move something (Empezar, open a proposal, open the Yo bar) use bounce 0 to 0.12. Swipes (proposal deck, swipe-back in onboarding, dismissing a sheet) end with a spring that keeps the gesture's velocity: plain withAnimation(.spring(duration: 0.45, bounce: 0.2)) after DragGesture .onEnded, because SwiftUI carries the velocity over automatically. NEVER end a gesture with a timingCurve or easeIn: ProposalsView:155 is fine, but EnvioView:83 uses timingCurve for the fly-to-island, and curves cannot represent velocity."
  },
  {
   "name": "Interruptible and redirectable; no sleep-chained choreography for user-facing state",
   "evidence": "WWDC23 10158: when a spring is retargeted mid-flight it keeps its current velocity; 'you shouldn't wait for the settling duration for user-facing changes'; use withAnimation's completion handler, which is based on perceptual duration. WWDC18 803: interfaces should be 'fully redirectable'; avoid timers and detect from input. WWDC23 10157 ('Wind your way through advanced animations', opened): keyframes are like predefined clips and cannot retarget like springs, and they are evaluated every frame.",
   "apply_to_kith": "AltaView.moverse uses easeIn 0.16, then sleep 170 ms, then disable animation, sleep 20 ms, then spring. A second tap or swipe during those 190 ms gets lost or doubles. Replace it with an asymmetric .transition on a view keyed by `.id(modelo.indice)`, with insertion .offset(x: ±60).combined(with: .opacity) and removal .offset(x: ∓60).combined(with: .opacity), driven by withAnimation(Movimiento.pasar). Then a quick double tap or swipe-back simply retargets. Drop the 3D Y rotation (14°): it adds the 'weird borders' look (perspective shows the edges and antialiasing of the card) and it is not on-style. Keep a 2° Z tilt at most. Leave sleep chains only for non-interactive ceremonies (sending the letter), and even there use `withAnimation(_:completionCriteria: .logicallyComplete) {…} completion: {…}` instead of fixed sleeps, so the timing follows the spring."
  },
  {
   "name": "Continuity: an object never teleports; use matchedGeometryEffect / matchedTransitionSource",
   "evidence": "WWDC18 803 'hinting' and 1:1 tracking: show where the final state is; content stays attached to the finger. Apple's zoom navigation transition (iOS 18: .navigationTransition(.zoom(sourceID:in:)) + .matchedTransitionSource) is from my knowledge, not re-opened here.",
   "apply_to_kith": "(1) IKEA effect: the chosen chip text flies into its line on the letter. Use @Namespace in AltaView and `.matchedGeometryEffect(id: opcion.id, in: ns)` on the chip label and the letter line, with Movimiento.pasar plus a 60 ms delay before auto-advance, so the chip is seen landing. The total time from tap to the next step stays at about 400 ms (the auto-advance rule). (2) The envelope on 'Esta semana' opens to MatchView or the detail through `.navigationTransition(.zoom(sourceID: propuesta.id, in: ns))` on iOS 18+ (fall back to .opacity). The envelope becomes the screen instead of a modal popping up. (3) Tus kith: the avatar in the network grid zooms into the profile with the same pattern. (4) Tab switch: no cross-slide; use the system tab cross-fade."
  },
  {
   "name": "Choreography and stagger: one lead, short cascade, a clear ending",
   "evidence": "Peak-end rule (earlier research summary). HIG Motion (page did not render for me, unverified paraphrase): keep motion brief and purposeful; reserve longer motion for significant moments. Disney's 'staging' and 'follow-through' principles, from general knowledge, not opened.",
   "apply_to_kith": "Rule: the lead element moves first (0 ms) and secondary content follows at 40 ms steps (TiempoRevelado.escalon, and the 0.05 in Haptics.swift:152, should become a single `Movimiento.escalon = 0.04`). Cap the cascade at 6 items (max 240 ms extra). Anything beyond index 5 appears with item 5. Offsets are small: y 10 to 12 pt, never scale below 0.96 for entering content. Routine screens finish in at most 500 ms in total. Peaks (reveal, match, letter sent) may last up to 2.5 s, and the ending is a single clear beat: the island squeezes, one .success haptic, then a still frame for about 600 ms before any button appears. Do not stagger list rows on every scroll or re-render, only on first appearance (track a `yaAparecio` flag)."
  },
  {
   "name": "Dynamic Island send sequence: geometry from the device, spring into the island, island responds",
   "evidence": "Code read of origin/main EnvioView: `islaY = max(8, arriba - 48)` with a hardcoded 18.5 half-height, and the fly-in uses timingCurve(0.5,0,0.9,0.6, 0.7 s) with a separate opacity fade. That is the source of the visible gap and why it varies by device. Unverified (my knowledge): the island is about 126×37.33 pt, its top about 11 pt from the screen top, and its centre about 29.5 pt, close to safeAreaInsets.top/2 on 59 to 62 pt safe-area devices. Notch devices have a top inset of 44 to 50 and SE has 20.",
   "apply_to_kith": "Compute `IslaGeometria(safeTop:)`. If safeTop ≥ 59, it has a Dynamic Island: centre y = safeTop/2 + 0.5, w 126, h 37. If 44 ≤ safeTop < 59 (notch), or below that (SE), there is no real island: draw a Kith pill (Theme.noche, w 120, h 34) that grows down from y = -34 to y = 6 with Movimiento.asentar and is used as the target. Then every iPhone gets the same story and no gap. Move the envelope with `.spring(duration: 0.55, bounce: 0)` to the island centre and scale it to `islaAlto / sobreAlto` (not 0.1), so it MATCHES the island height when it arrives. Cross-fade to the pill in the last 120 ms. Then the island 'swallows' it: the pill goes to scaleX 1.18, scaleY 1.1 with .spring(duration: 0.25, bounce: 0.4), then back with .spring(duration: 0.35, bounce: 0.2), plus Haptics.sello (rigid 0.9) at the moment of contact. Contact is the completion of the fly-in, not a fixed 560 ms. While waiting for the API, the island pill widens to w 200 and shows a mini drop logo plus 'Leyendo tu perfil…' (Font.kithDato 12, semibold, white), cycling 3 or 4 short lines every 1.6 s with .contentTransition(.numericText()) or opacity. Lines: 'Leyendo tu LinkedIn', 'Cruzando con Nova', 'Buscando a tu persona', 'Encontrado'. This is the 'Kith investigates you' moment in the founder's favourite place. On result: the pill expands to w 260, h 64 with Movimiento.llegar and shows the count. This replaces the repeatForever easeInOut 'islaLatido', which is just decoration and is not tied to progress."
  },
  {
   "name": "Delete the 'Abre tu carta / toca el sello' step and shorten the fold ceremony",
   "evidence": "Founder's request in the relayed user message. Code: plegarYSellar() takes about 2.7 s: 350 + 3×260 + 120 + 500 + 100 + 520 + 170 + 650 ms, before the API wait.",
   "apply_to_kith": "New total of about 1.6 s before the island: 0 ms, the letter (already composed during the onboarding) scales 1 → 0.62 and fits into the envelope with Movimiento.asentar, plus golpeSuave. At 300 ms the flap closes, a 0.35 s spring with bounce 0, plus golpeMedio. At 650 ms the seal drops: scale 1.4 → 1, .spring(duration: 0.3, bounce: 0.35), plus Haptics.sello. At 950 ms the envelope lifts toward the island (previous principle). Drop the three-fold animation: three flat folds plus 3D read as the 'weird borders'. Title copy changes once only: 'Enviada.'"
  },
  {
   "name": "Haptics are locked to the visual frame of contact, with one strong haptic per peak",
   "evidence": "Earlier research summary: .selection on chip, .impact light on advance, .success only at 100% and reveal. WWDC18 803: people are 'really, really sensitive to latency'.",
   "apply_to_kith": "Fire impacts from the animation completion closure or the gesture event, never from a sleep that 'should' line up. Map: chip tap gives .selection; auto-advance gives Haptics.golpeSuave (soft 0.3) when the next step lands, not when it starts; progress bar reaching 100% gives .success; seal gives rigid 0.9; island swallow gives impact medium 0.7; reveal and match give .success plus the existing Core Haptics pattern. At most one .success per screen. Button press-down uses Haptics.pulsar (soft 0.4) on the press, not on release. Remove the extra `.sensoryFeedback(.impact(weight: .medium, intensity: 0.7))` on PrimaryButtonStyle press (Theme.swift:202), which doubles up with Haptics.pulsar in SoftPressStyle (Haptics.swift:123). Two press-haptic systems feel noisy."
  },
  {
   "name": "iOS 26 split tab bar: system first, minimal custom",
   "evidence": "Search results (forums and blogs, not Apple docs): Tab(role: .search) is placed separately on the trailing side in iOS 26; .tabBarMinimizeBehavior(.onScrollDown) collapses the bar (one beta report says it fails inside NavigationStack(path:)); .tabViewBottomAccessory has had crash or visibility bugs when conditionally rendered (iOS 26.0/26.1 forum threads). Not verified: whether a non-search role can be detached. iOS 27 reportedly adds a `.prominent` treatment.",
   "apply_to_kith": "iOS 26+: `TabView { Tab(\"Hoy\",…) Tab(\"Quedadas\",…) Tab(\"Kith\",…) Tab(\"Yo\", systemImage: \"person.crop.circle\", value: .yo, role: .search) { MeView() } }.tabBarMinimizeBehavior(.onScrollDown)`. Using role .search on 'Yo' is a hack that gives the detached trailing glass button. Verify on device that it does not inject a search field: do not add .searchable. If it looks wrong, fall back to a custom overlay. For the 'bars that expand', use .tabViewBottomAccessory with a fixed, always-present view (to avoid the conditional-render crash) showing the next coffee: 'Café con Laura · jue 9:30'. Read @Environment(\\.tabViewBottomAccessoryPlacement) to show a compact version inline when the bar is minimized. iOS 17 to 25 fallback: a custom HStack of two glass capsules (kithGlass): a 3-icon capsule plus a 52 pt circle for Yo, spacing 10, bottom padding 8, selection indicator moved with matchedGeometryEffect and Movimiento.elegir, and .selection haptic on change."
  },
  {
   "name": "Reduce Motion is a different design, not a missing one",
   "evidence": "HIG Motion (unverified paraphrase; page did not render): replace large spatial movement with fades. Existing code already passes reduceMotion through most views.",
   "apply_to_kith": "With Reduce Motion on: every spatial spring becomes Movimiento.fundido (easeOut 0.2). matchedGeometry stays, because it is position continuity, but it runs with fundido. Infinite loops (NetworkView 3.5 s breathing, ObjetosPantallas 2 s, EncounterFlow 4.5 s, the island pulse) stop. Haptics remain, since they carry the meaning. The Metal bubble background freezes on a static frame. The island sequence is still shown but as a cross-fade: envelope fades out, pill fades in with text. Do not skip it, because the island text carries the 'investigating' message."
  },
  {
   "name": "Performance: animate only transform/opacity, and keep the shader off the hot path",
   "evidence": "WWDC23 10157: keyframe closures run every frame, so keep them lightweight. WWDC18 803: too much change between frames causes strobing; hold 60/120 fps.",
   "apply_to_kith": "Animate .offset/.scaleEffect/.opacity/.rotationEffect only. Never animate .blur radius on large views. DatosFinalesView:122 animates blur 12 on exit: replace with opacity plus scale 0.96. Do not animate .frame or padding in cascades. Keep FondoKith in a separate layer with .drawingGroup() or behind .compositingGroup(), and do not let state changes in the foreground re-render it (pass no changing values into it). Lower FondoKith.desenfoque by about 30% as the founder asked, and check 120 Hz in Instruments with the shader plus glass, on device."
  }
 ],
 "do": [
  "Add `enum Movimiento` to Theme.swift with exactly: toque(0.25, b0.2), elegir(0.3, b0.3), pasar(0.45, b0.12), entrar(0.5, b0.15), llegar(0.6, b0.3), asentar(0.4, b0), fundido easeOut 0.2, escalon 0.04. Replace every ad-hoc .spring(...) in ios/Kith/Views with these tokens.",
  "Onboarding step change: `.id(modelo.indice)` + asymmetric offset±60/opacity transition + withAnimation(Movimiento.pasar). Remove the sleep-based MovimientoCarta and its 14° rotation3DEffect.",
  "Chip tap: scale 1→0.94→1 with Movimiento.toque on press, fill change with Movimiento.elegir, .selection haptic, matchedGeometryEffect of the chip text into the letter line, auto-advance at 400 ms (restart the timer on each tap; no auto-advance when VoiceOver is running).",
  "Progress bar: first segment pre-filled. Fill width with Movimiento.pasar; at 100%, a single scaleY 1→1.6→1 pulse via phaseAnimator(trigger:) plus .success.",
  "Send the letter without any 'Abre tu carta' step: shrink, then flap, then seal (rigid 0.9), then lift to the island in about 1.6 s total; spring with bounce 0 into the island; envelope scale = islandHeight/envelopeHeight; island squash .spring(0.25,b0.4) then back .spring(0.35,b0.2) plus impact medium on contact.",
  "Compute island geometry from safeAreaInsets.top (≥59 means DI, centre ≈ safeTop/2+0.5; otherwise draw a Theme.noche pill that drops from the top edge to y=6). Same choreography on SE, notch and DI. Test on the iPhone SE (3rd gen), 15 and 16 Pro Max simulators.",
  "Use the expanded island pill (w 200 to 260) as the 'investigating you' status with 3 or 4 rotating lines tied to real request stages ('Leyendo tu LinkedIn', 'Cruzando con Nova', 'Buscando a tu persona', 'Encontrado'). Drop the decorative repeatForever pulse.",
  "Open proposals and network profiles with .navigationTransition(.zoom(sourceID:in:)) + .matchedTransitionSource on iOS 18+, with an .opacity fallback.",
  "End every gesture with a spring so velocity is preserved (deck swipe, swipe-back, sheet dismiss). Use a 10 pt drag minimum before committing a horizontal swipe-back.",
  "Fire haptics from withAnimation completion closures (completionCriteria: .logicallyComplete) or gesture events, never from fixed sleeps meant to line up with the visuals.",
  "Stagger only on first appearance: 40 ms steps, max 6 items, y offset 10 to 12 pt.",
  "Peak moments (reveal, match, island delivery) end with about 600 ms of stillness before the CTA fades in with Movimiento.entrar.",
  "iOS 26: TabView with Tab(role: .search) for Yo (verify on device), .tabBarMinimizeBehavior(.onScrollDown), and an always-present .tabViewBottomAccessory showing the next coffee, with a compact form when placement is inline. Older iOS: two kithGlass capsules with a matchedGeometry selection indicator."
 ],
 "avoid": [
  "Bounce > 0.35 anywhere (currently 0.45 in MatchView, 0.5 in AltaView:363, 0.4 in several presses): reads as toy-like and wobbly, not premium.",
  "timingCurve/easeIn for anything that follows a gesture or flies into the island (EnvioView:83): curves cannot carry velocity and create the gap or jerk.",
  "rotation3DEffect with perspective on white cards: it exposes the edges and antialiasing, which is the 'weird borders' the founder dislikes.",
  "Task.sleep chains for interactive transitions (AltaView.moverse): taps get lost during the gap and cannot be interrupted.",
  "Hardcoded island coordinates (arriba - 48, 18.5): wrong on SE, notch and Pro Max.",
  "Two haptic systems on the same press (PrimaryButtonStyle .sensoryFeedback medium plus SoftPressStyle Haptics.pulsar); more than one .success per screen.",
  "Animating blur radius or frame size on large views; re-rendering the Metal background on foreground state changes.",
  "Infinite decorative loops (breathing and pulsing) that are not tied to state; under Reduce Motion they must stop.",
  "Long stagger cascades (>6 items or >250 ms total) and re-staggering on every re-render.",
  "Conditionally inserting or removing .tabViewBottomAccessory (reported crashes and empty space on iOS 26.0/26.1); keep it always present and change its content.",
  "Hex colours or new fonts in motion helpers: use Theme tokens and Font.kith* only."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "White on Nova blue reads better than WCAG 2 suggests, but only for large or bold text",
   "evidence": "I computed these myself (python, sRGB): white on #1193FF is 3.16:1 under WCAG 2, which passes only for large text (>=18pt, or >=14pt bold; W3C Understanding 1.4.3, https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html). Apple's HIG accessibility table (developer.apple.com/tutorials/data/design/human-interface-guidelines/accessibility.json) asks for 4.5:1 up to 17pt and 3:1 at 18pt+ or any bold. APCA scores white on #1193FF at Lc 63 and noche #03192E on #1193FF at only Lc 44, so white is the better perceptual choice even though noche passes WCAG 2 at 5.62:1. My reading of the APCA guidance (github.com/Myndex/SAPC-APCA): Lc 60 is fine for non-body content text at about 24px regular or 16px bold, and body text wants Lc 75.",
   "apply_to_kith": "Make white the main ink on blue. Rules: titles kithDisplay at 22pt or more, heavy or bold. Any white text under 18pt must be semibold or heavier, and must sit on the 'velo' (see below) or on a dark glass chip. No regular-weight white text under 17pt directly on the bubbles. Drop white opacity tricks: Color.white.opacity(0.85) on blue is about 2.65:1 and 0.8 is about 2.52:1, so for hierarchy use size and weight, not transparency. This hits PasosAlta TituloPaso detalle (0.85), EtiquetaAlta (0.8) and the placeholder (0.6, fine only as a placeholder)."
  },
  {
   "name": "A 25% night veil behind text turns the blue into an AA background",
   "evidence": "Computed: mixing #1193FF with 25% #03192E gives #0E74CB. White on it is 4.80:1 (AA for any size) and APCA Lc 78 (body-text grade). At 20% it is 4.36:1, which just fails. At 35% it is 5.72:1. Apple's Materials HIG (materials.json) suggests a 35% dark dimming layer behind clear glass over bright content.",
   "apply_to_kith": "Add tokens in Theme.swift: `static let velo = Theme.noche.opacity(0.25)` and `static let veloFuerte = Theme.noche.opacity(0.35)`. Add a modifier `.veloTexto()` that puts a LinearGradient behind each screen's text column: noche 0.25 from the top down to about 55% of the height, fading to 0 by 70%, plus a bottom band at 0.30 over the last 180pt for the CTA and tab bar. The blue still reads as bright Nova blue (#0E74CB is still clearly blue), and small white text becomes safe. With Increase Contrast on, use veloFuerte, which replaces the current cielo.opacity(0.35) overlay. That overlay lightens the background and makes white text worse."
  },
  {
   "name": "The bubble highlights are the real legibility risk, and less blur makes them worse",
   "evidence": "Cristal.metal mixes the colour toward white with light up to 0.84 (`return 0.84f*clamp(a,0,1)`). Computed white text contrast: 3.16 at light 0, 2.52 at 0.2, 1.77 at 0.5, 1.19 at 0.84. Even with a 25% veil a peak highlight only reaches 2.02. Reducing FondoKith.desenfoque from 10 makes these speculars sharper. NN/g on Liquid Glass (https://www.nngroup.com/articles/liquid-glass/) says plainly that 'text on top of images is a bad idea' because contrast becomes unpredictable.",
   "apply_to_kith": "Lower the blur to 6 (from 10) as the founder asked, but add a text mask to the shader: pass a `.float(textoBand)` uniform and attenuate `light *= mix(0.3, 1.0, smoothstep(0.62, 0.78, p.y/844))` in the upper text column, so highlights behind titles and chips stay at or below 0.25. Keep full-strength bubbles at the edges, the bottom corners and behind the envelope or illustration. Better still, put the lenses' centres (mode 0: 374,-19 and 3,909) outside the 20pt-margin text column at y 120 to 520. Check by eye on SE (375x667) and Pro Max (440x956), because the shader scales by max(w/390, h/844)."
  },
  {
   "name": "Glass chips on blue: darken them, don't lighten them",
   "evidence": "Computed: white text on the current unselected chip (Color.white.opacity(0.16) over azul) is 2.65:1, so the chip lowers contrast. A chip filled with noche at 0.18 gives 4.24:1 and at 0.30 gives 5.24:1. The selected chip (noche on white) is 17.8:1. The Materials HIG says glass should not go in the content layer, and to use the regular variant or a dimming layer when there is text.",
   "apply_to_kith": "ChipAlta unselected: fill Theme.noche.opacity(0.28), 1pt strokeBorder Color.white.opacity(0.35), text white kithTexto(16, .semibold). Selected: white fill, text noche, and a leading `checkmark` SF Symbol (13pt, bold) appears with `.transition(.scale.combined(with: .opacity))`, so selection is never shown by colour alone and the trait stays .isSelected. Keep the height identical in both states: reserve the checkmark width with a fixed frame of 0 to 16pt, animated with .smooth(duration: 0.2). Don't put glassEffect on chips, which belong to the content layer. Keep glassEffect for the tab bar, the floating Yo button and the top progress bar only."
  },
  {
   "name": "Static Allo is the Text cut (opsz 14), so display sizes need negative tracking",
   "evidence": "Allo README (https://raw.githubusercontent.com/joshpuckett/allo/main/README.md): it derives from Inter 4.2, the variable font has opsz 9-32 with Display at 32, and 'Static: ... at opsz 14, ROND 50'. The repo bundles only the static Allo-*.ttf files. The Inter dynamic-metrics formula (https://d.rsms.me/inter-website/v3/dynmetrics/) is tracking_em = -0.0223 + 0.185*e^(-0.1745*size). For comparison, the Apple HIG SF tracking table has 17pt at -0.43 and 34pt at +0.40, but SF switches optical cut, so don't copy SF values.",
   "apply_to_kith": "Add one helper in Theme, `static func tracking(_ size: CGFloat) -> CGFloat { size * (-0.0223 + 0.185 * exp(-0.1745 * size)) }`, and use it wherever a size is given. Resulting values: 11pt +0.05, 13pt -0.04, 15pt -0.13, 17pt -0.22, 20pt -0.36, 22pt -0.43, 28pt -0.59, 34pt -0.74, 40pt -0.89, 44pt -0.98. Fix the hand-coded values: PasosAlta 28pt uses -0.8 (too tight for heavy, should be -0.59), and EnvioView 30pt -0.6 is fine (formula gives -0.64). Leave small text (<=13pt) untracked. For headings that wrap: line spacing of 0.1-0.15x size (lineSpacing(-2) at 34pt with Allo heavy), multilineTextAlignment(.leading), max 3 lines, and `.minimumScaleFactor(0.85)` only on single-line hero titles."
  },
  {
   "name": "One type scale with few steps: hierarchy from size and weight, not colour",
   "evidence": "HIG typography (typography.json): iOS default 17pt, minimum 11pt, 'avoid light font weights', and use emphasized weights for emphasis. On a single saturated colour there is no grey to fall back on, because every tint of white drops below 3:1.",
   "apply_to_kith": "Use this Kith scale for blue screens: Hero 34 heavy (tab titles: Hoy, Quedadas, Kith, Yo); Pregunta 28 heavy (onboarding question); Título tarjeta 22 bold; Cuerpo 17 semibold (never regular on blue); Detalle 15 semibold; Meta 13 bold uppercase only on a chip (with tracking +0.6 because it is caps). Reach secondary hierarchy with Theme.hielo (#E4F0FB, Lc 52, so only at >=20pt bold) or with size, never with white.opacity(). Numbers (km, minutes, 'Esta semana' counters) use kithDato with monospacedDigit so they don't jitter when animating with contentTransition(.numericText())."
  },
  {
   "name": "Dynamic Type has to survive on the blue",
   "evidence": "HIG: custom fonts must implement Dynamic Type and Bold Text. Font.kith already uses .custom(... relativeTo:). SwiftUI `.tracking` is fixed in points and does not scale.",
   "apply_to_kith": "Use `@ScaledMetric(relativeTo: .largeTitle) var hero: CGFloat = 34` and feed tracking(hero), so letter spacing follows the scaled size. At accessibility sizes (dynamicTypeSize >= .accessibility1): chip rows switch from a flowing layout to a single column, the hero clamps with `.dynamicTypeSize(...DynamicTypeSize.accessibility3)`, and the veil goes to veloFuerte, because bigger text covers more bubbles. With `legibilityWeight == .bold` (Bold Text), raise semibold to bold: one line in Font.kith."
  },
  {
   "name": "Respect Increase Contrast and Reduce Transparency with an opaque, still-blue fallback",
   "evidence": "HIG accessibility: 'If your app doesn't meet the minimum contrast by default, it should at least provide a higher-contrast color scheme when Increase Contrast is on.' Apple forums (developer.apple.com/forums/thread/811219, unverified as official) report that Liquid Glass only partly honours Reduce Transparency, so custom fallbacks are needed.",
   "apply_to_kith": "With colorSchemeContrast == .increased or accessibilityReduceTransparency: FondoKith renders the static image plus the veloFuerte overlay (not cielo), kithGlass becomes a solid Theme.azul700 (#066ABD: white 5.52:1) with a 1pt white stroke at 0.6, and chips get a 1.5pt solid white border. Stay blue, never black, so the brand holds and the founder's 'no black backgrounds' rule is met."
  },
  {
   "name": "Kill every remaining night or black background, because the blue is the brand",
   "evidence": "Repo grep (origin/main): KithApp.swift:41 uses `.background(app.paso == .listo ? Theme.background : Theme.azul)`, which turns noche after onboarding. MeView.swift:51/80 and NetworkView.swift:63 use presentationBackground(Theme.background). Theme.background is still #03192E. KithCard and kithGlass use `.ultraThinMaterial` (grey cast on blue).",
   "apply_to_kith": "Repoint Theme.background to Theme.azul, or remove it and use FondoKith in every root, with sheets using `.presentationBackground { FondoKith(fondo: .datos) }`. Replace CardModifier's `Theme.noche.opacity(0.72)` with no card at all on blue (text straight on the veil). Where a container is needed (proposal of the week), use a white card (Color.white, noche text, 17.8:1) with a continuous 28pt radius and a single soft shadow (noche 0.18, radius 24, y 12). No 1pt borders on white cards: the 'weird borders' the founder dislikes come from strokeBorder(Theme.line) at the cardRadius."
  },
  {
   "name": "The logo and brand text are single-ink with no Nova reference",
   "evidence": "Founder request in the brief: no blue i, no 'by Nova', Kith is a SaaS. ObjetosMarca.swift:74-75 already fills the wordmark and drop with Theme.noche.",
   "apply_to_kith": "On blue, fill KithArtwork with white (wordmark at 44pt or larger, so contrast is fine at 3.16:1 for non-text graphics; 1.4.11 needs only 3:1). On white surfaces, fill it with noche. Remove every other 'Nova' string from UI copy except a matching-engine mention in the 'investigando' step if the pitch needs it (e.g. 'Leyendo tu perfil con Nova'). That's a decision for the founder, so flag it, don't decide it."
  }
 ],
 "do": [
  "Add Theme tokens: velo = noche.opacity(0.25), veloFuerte = noche.opacity(0.35), chipReposo = noche.opacity(0.28), chipBorde = white.opacity(0.35), and tracking(_ size:) using the Inter/Allo formula. Keep the hex only in Theme.swift.",
  "Put a vertical veil gradient behind every text column on FondoKith: 0.25 noche over the top 55% fading to 0 at 70%, plus 0.30 over the bottom 180pt for the CTA and tab bar. White on #0E74CB is 4.80:1 (AA) and APCA Lc 78.",
  "Lower FondoKith.desenfoque from 10 to 6 and at the same time attenuate shader highlights in the text band (light x0.3 there) or move lens centres out of the y=120-520 text column. Without that, peak highlights take white text down to 1.2:1.",
  "Restyle the unselected ChipAlta as a dark tint (noche 0.28 fill, white 0.35 1pt border, white semibold 16pt, 5.2:1) and the selected one as solid white with noche text plus an animated checkmark. Keep the same size in both states.",
  "Show text hierarchy on blue with size and weight only: Hero 34 heavy, Pregunta 28 heavy, Card 22 bold, Body 17 semibold, Detail 15 semibold. hielo only at 20pt bold or larger.",
  "Apply negative tracking from tracking(size): 17pt -0.22, 22pt -0.43, 28pt -0.59, 34pt -0.74, 44pt -0.98. Fix PasosAlta's -0.8 at 28pt to -0.59 and drive it from @ScaledMetric so it scales with Dynamic Type.",
  "Fill the wordmark and drop white on blue and noche on white cards. One ink, never the blue i.",
  "Use solid white cards (continuous 28pt radius, a single soft noche 0.18 shadow at radius 24, y 12, no strokeBorder) only where a real container is needed, e.g. this week's proposal. Everything else goes straight on the blue.",
  "Under Increase Contrast or Reduce Transparency: static background plus veloFuerte, glass replaced by solid azul700 (#066ABD, 5.52:1 with white) and 1.5pt white chip borders. Never fall back to noche or black.",
  "Replace Theme.background/noche roots and sheet presentationBackgrounds (KithApp.swift:41, MeView.swift:51/80, NetworkView.swift:63) with FondoKith variants.",
  "Use kithDato with monospacedDigit and contentTransition(.numericText()) for animated numbers (counters, distance, time) so the digits don't jitter.",
  "Verify on SE 375x667 and 16 Pro Max 440x956 with Accessibility Inspector's contrast audit, at default and AX3 text sizes, with Increase Contrast on and off."
 ],
 "avoid": [
  "Color.white.opacity(<1) for real text on blue: 0.85 gives 2.65:1, 0.8 gives 2.52:1 and 0.6 gives 2.0:1. Allowed only for placeholders and decorative strokes.",
  "Regular-weight white text under 18pt directly on the bubbles, which fails WCAG 2 (3.16:1) and is APCA Lc 63, below body grade.",
  "Light/white glass fills behind white text: white.opacity(0.16) chips make contrast worse, and .ultraThinMaterial adds a grey cast on Nova blue.",
  "Cielo (#AAD8FF) or white-tint overlays for Increase Contrast: they lighten the background and drop white text to around 1.5:1.",
  "Reducing blur without masking highlights from the text area: the 0.84 white speculars turn into sharp streaks behind titles.",
  "Hand-picked fixed tracking values that don't scale with Dynamic Type, and positive tracking on mixed-case Allo text (only on uppercase micro labels, +0.6).",
  "1pt strokeBorder outlines on cards (the 'weird borders') and dark noche 0.72 cards on blue: they read as leftover dark theme.",
  "Using colour alone to show selection on chips or tabs: add a checkmark or shape change too, and keep the isSelected trait.",
  "Light/Thin Allo weights anywhere on blue, and any second font (including adding AlloVariable mid-hackathon). The static Allo weights plus tracking are enough.",
  "Blue-on-blue text (accent or cielo on azul, e.g. cielo on azul is APCA Lc 35) and any blue i in the logo or 'by Nova' text."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Liquid Glass goes on the controls layer only, never on content",
   "evidence": "HIG Materials (developer.apple.com/design/human-interface-guidelines/materials, opened via its JSON): 'Don't use Liquid Glass in the content layer... use standard materials for elements in the content layer'. It also says to use glass effects sparingly and limit them to the most important functional elements.",
   "apply_to_kith": "Use glass on exactly four things: the bottom bar (main capsule plus the Yo circle), the onboarding top progress pill, the floating primary CTA, and the 'carta enviada' pill that comes out of the Dynamic Island. The letter, the 'Esta semana' proposals and the onboarding questions are content: they sit directly on FondoKith in white, or on Theme.noche at 0.35 opacity (the standard-material equivalent), never in kithGlass. This also fixes the 'carta con bordes raros' complaint: the letter loses the glass rim and gets one 1pt white stroke at 0.18 opacity with continuous corner radius 28."
  },
  {
   "name": "Glass can't sample glass, so group every glass shape in one GlassEffectContainer",
   "evidence": "WWDC25 session 323 (developer.apple.com/videos/play/wwdc2025/323, opened): 'glass can not sample other glass... Using a glass container allows these elements to share their sampling region', which it calls essential for visual correctness. GlassEffectContainer docs: 'The higher the spacing, the sooner blending begins as the shapes approach'. Verified in the local iPhoneOS27.0 SDK swiftinterface: GlassEffectContainer, glassEffectID, glassEffectUnion and GlassEffectTransition (.matchedGeometry/.materialize/.identity) are all iOS 26+.",
   "apply_to_kith": "Build the bottom bar as GlassEffectContainer(spacing: 16) { HStack(spacing: 12) { mainCapsule.glassEffectID(\"bar\", in: ns); yoCircle.glassEffectID(\"yo\", in: ns) } }. With spacing 16 > gap 12, the two shapes melt together slightly as the bar minimizes (the liquid look the founder wants) and separate again at rest. Selected-tab highlight: a plain Capsule filled with Theme.noche at 0.22 opacity, moved with matchedGeometryEffect inside the glass. Don't nest a second glass."
  },
  {
   "name": "A split bar: one bar for navigation and a separate bubble for the person",
   "evidence": "HIG Tab bars (opened): on iOS 26 'a tab bar can include a dedicated search tab at the trailing end', and with an accessory the bar can minimize on scroll down and restore on tap or scroll to top. SDK check: TabRole.search is iOS 18+. TabRole.prominent is '@available(anyAppleOS 27.0)' in the installed iPhoneOS27.0 SDK ('Only one tab can receive the prominent treatment'). nilcoalescing.com and WWDC25-323 confirm that the .search tab 'transforms into a search field when selected' / 'a search field takes the place of the tab bar'.",
   "apply_to_kith": "Don't hijack Tab(role: .search) for Yo: selecting it morphs into a search field, which breaks the demo (search-field morph per WWDC25-323; I did not test a custom label on .search). Recommended: keep TabView(selection:) for per-tab state, hide the system bar with .toolbar(.hidden, for: .tabBar) inside each tab, and overlay a custom KithTabBar (safeAreaInset(edge: .bottom)) that behaves the same on iOS 17-27. Main capsule: 3 items Hoy / Quedadas / Kith, height 60, horizontal padding 6, item min 44x44. Yo: a separate 60x60 circle showing the user's initial in Font.kithDato on Theme.noche, or the .drop mark, with accessibilityLabel(\"Yo\"). Optional on iOS 27 only: try Tab(role: .prominent) in the native bar in the iOS 27.0 simulator that is installed. If it gives a separated trailing bubble without the search morph, use the native bar there and keep the custom bar as the fallback for 17-26. Treat that as an experiment, not as the demo path."
  },
  {
   "name": "Bars that expand: the selected tab shows its label, the bar minimizes on scroll",
   "evidence": "tabBarMinimizeBehavior docs (iOS 26+, cases .automatic/.never/.onScrollDown/.onScrollUp): 'A minimized tab bar becomes smaller so that the content behind it has more room'. tabViewBottomAccessory docs: the accessory shows above the bar at normal size and inline when the bar is collapsed (tabViewBottomAccessoryPlacement .expanded/.inline). The isEnabled: variant is iOS 26.1+. Both only work with the system bar.",
   "apply_to_kith": "Expanded state: the selected item is a pill with icon + label (Font.kithTexto, semibold, 15pt), and unselected items show the icon only (24pt). Switching tabs animates the pill width with .spring(response: 0.35, dampingFraction: 0.8) and fires sensoryFeedback(.selection, trigger: app.selectedTab). Minimized state (iOS 18+ via onScrollGeometryChange; on Quedadas and Kith only, never on Hoy): when contentOffset.y grows more than 24pt downward, the capsule shrinks to a 44pt circle showing only the selected icon, and the Yo circle shrinks to 44. Use .smooth(duration: 0.3). Restore on scroll up beyond 12pt, on reaching the top, or on tapping the circle. Accessory: when a coffee is under 24h away, show a capsule above the bar ('Jue 10:00 · café con Lucía'). It collapses inline between the two shapes when the bar is minimized. Reduce Motion: no width spring, use a 0.2s opacity crossfade."
  },
  {
   "name": "Tint glass only to carry meaning; on bright blue the primary CTA should be noche-tinted",
   "evidence": "WWDC25-323: '.tint... only use this to convey meaning and not just for visual effect', and tinted glass uses an adaptive vibrant color. buttonStyle(.glassProminent) is iOS 26+ and 'similar to borderedProminent'. HIG Tab bars: 'Avoid applying a similar color to tab labels and content layer backgrounds... prefer a monochromatic appearance'.",
   "apply_to_kith": "The backgrounds are #1193FF, so never tint glass with Theme.accent: it vanishes on the background. Primary CTA: Button(\"Quiero conocerle\").buttonStyle(.glassProminent).tint(Theme.noche) on iOS 26+, or PrimaryButtonStyle with a Theme.noche fill on 17-25. White on #03192E is about 16:1, so small text passes. Height 56, full width minus 2x20 margins. Tab bar icons and labels: monochrome. Let regular glass pick the vibrant color, and don't force .white on 15pt labels (white on #1193FF is about 3.2:1). Secondary actions: .buttonStyle(.glass) with no tint."
  },
  {
   "name": "Regular vs clear glass over the animated bubble backgrounds",
   "evidence": "Glass.clear docs: 'ensure content remains legible by adding a dimming layer'. HIG Materials: use clear only over visually rich backgrounds, and 'If the underlying content is bright, consider adding a dark dimming layer of 35% opacity'. The regular variant 'blurs and adjusts the luminosity... Use the regular variant when... components have a significant amount of text'.",
   "apply_to_kith": "Use .regular for the tab bar, progress pill and CTA (they carry text). Use .clear only for the 'carta enviada' Dynamic Island pill and the reveal overlay, always over a Theme.noche.opacity(0.35) dimming layer, which is HIG's 35% applied with a brand token rather than black. Lowering FondoKith.desenfoque (the founder wants to see the bubbles) increases the contrast variance behind glass, which is one more reason to keep regular glass on anything with text."
  },
  {
   "name": "Accessibility fallbacks that keep view identity stable",
   "evidence": "The Glass type exposes .identity (Glass docs topics: clear, identity, regular), and GlassEffectTransition has .identity. The existing KithGlass modifier (ClaudexNova-ui/ios/Kith/Theme/Theme.swift:157) falls back to Theme.surface2 (#2C2C2E grey) under Reduce Transparency and to .ultraThinMaterial before iOS 26.",
   "apply_to_kith": "Change the Reduce Transparency fallback from Theme.surface2 (grey, off-brand, and part of the 'black backgrounds' the founder dislikes) to Theme.noche.opacity(0.92). Change the pre-26 fallback to .ultraThinMaterial plus an overlay stroke .white.opacity(0.22), lineWidth 0.5, so 17-18 devices still read as glass. Don't swap branches inside an animated bar. On 26+, use .glassEffect(solid ? .identity : .regular.interactive()) plus a .background when solid, so toggling the setting doesn't rebuild the bar mid-animation. Add .interactive() only to tappable glass (bar, CTA, Yo), because per WWDC25-323 it scales, bounces and shimmers on touch."
  },
  {
   "name": "Edges, sheets and transitions follow the system",
   "evidence": "WWDC25-323: the scroll edge effect is automatic, and 'If your app has any extra backgrounds or darkening effects behind the bar items, make sure to remove them'. scrollEdgeEffectStyle(.soft/.hard, for:) is iOS 26 (verified in the SDK). Partial sheets are inset glass by default: 'consider removing [presentationBackground]'. Use the zoom transition via matchedTransitionSource + navigationTransition(.zoom).",
   "apply_to_kith": "Remove every dark LinearGradient/Color.black strip behind top titles and behind the bottom bar. Those strips are where black still shows on the blue. On iOS 26+, use .scrollEdgeEffectStyle(.soft, for: [.top, .bottom]) on Hoy, Quedadas and Kith. Proposal and meetup detail: open with .navigationTransition(.zoom(sourceID: id, in: ns)) from the card (iOS 18+; plain push on 17), so the card itself grows. On 26+, don't set presentationBackground on partial sheets ([.medium, .large]); on 17-25, use presentationBackground(Theme.noche.opacity(0.9))."
  }
 ],
 "do": [
  "Replace MainTabView (ClaudexNova-ui/ios/Kith/App/KithApp.swift:58) with TabView(selection:) whose tabs each apply .toolbar(.hidden, for: .tabBar), plus a custom KithTabBar in .safeAreaInset(edge: .bottom). Items: Hoy (Image(\"KithPropuestas\")), Quedadas, Kith (rename from 'Mi red'), and a separate Yo circle. One code path for iOS 17-27.",
  "KithTabBar on iOS 26+: GlassEffectContainer(spacing: 16) > HStack(spacing: 12) > [capsule .glassEffect(.regular.interactive(), in: .capsule).glassEffectID(\"bar\", in: ns), circle .glassEffect(.regular.interactive(), in: .circle).glassEffectID(\"yo\", in: ns)]. Sizes: height 60, Yo 60x60, bottom inset 8pt above the home indicator, side margins 20 (Theme.margin).",
  "Selected tab: icon + label pill with a Theme.noche.opacity(0.22) background and matchedGeometryEffect. Animate with .spring(response: 0.35, dampingFraction: 0.8), use sensoryFeedback(.selection, trigger: selectedTab), and set .accessibilityAddTraits(.isSelected) on the active item.",
  "Minimize on scroll (iOS 18+ via onScrollGeometryChange) on Quedadas and Kith only: shrink after 24pt of downward scroll, restore after 12pt up, at the top, or on tap. Animate with .smooth(duration: 0.3). Reduce Motion: a 0.2s opacity crossfade instead.",
  "Show a 'próxima quedada' accessory capsule above the bar only when a meetup is under 24h away ('Jue 10:00 · café con Lucía', Font.kithTexto semibold). When minimized it slides inline between the two glass shapes. If you ever switch to the native bar, use tabViewBottomAccessory + tabViewBottomAccessoryPlacement (iOS 26), and the isEnabled: variant only on 26.1+.",
  "Primary CTAs on blue backgrounds: .buttonStyle(.glassProminent).tint(Theme.noche) on iOS 26+, and PrimaryButtonStyle with a Theme.noche fill on 17-25. Height 56, white semibold text.",
  "'Carta enviada' moment: a .clear glass capsule over a Theme.noche.opacity(0.35) dim that grows out of the Dynamic Island frame. Use glassEffectTransition(.materialize) to appear and .matchedGeometry to shrink back into the island after 1.6s, with Haptics .success at the moment it docks. The island itself stays pure black: add a Theme.isla = Color.black token as the one sanctioned black.",
  "Update KithGlass: Reduce Transparency -> Theme.noche.opacity(0.92), not Theme.surface2. Pre-26 -> .ultraThinMaterial + 0.5pt white 0.22 stroke. On 26 -> .identity vs .regular switch so view identity stays stable.",
  "Remove the dark gradients behind headers and the bar, and on iOS 26 add .scrollEdgeEffectStyle(.soft, for: [.top, .bottom]) to the scroll views.",
  "Open proposal and meetup details with matchedTransitionSource + .navigationTransition(.zoom) on iOS 18+.",
  "Keep at most about 3 glass shapes on screen at once, all in one container. When Low Power Mode (ProcessInfo.processInfo.isLowPowerModeEnabled) or Reduce Motion is on, pause the Cristal.metal animation under the glass (glass resamples the animated shader every frame; GPU cost is unverified, so measure in Instruments on device).",
  "Spend 5 minutes testing the native iOS 27 Tab(role: .prominent) for Yo in the installed iOS 27.0 simulator. Adopt it only if it renders a separated trailing bubble with the custom KithYo image and doesn't morph into search. Otherwise keep the custom bar."
 ],
 "avoid": [
  "Don't use Tab(role: .search) as a disguise for Yo. On iOS 26/27 selecting it turns the bar into a search field (WWDC25-323, nilcoalescing), which breaks the live demo.",
  "No glass on the letter, the proposals or the onboarding questions (content layer per HIG). Also no glass on glass: a glass card inside a glass sheet looks muddy and is the likely cause of the 'bordes raros'.",
  "No .tint(Theme.accent) on glass or buttons over the #1193FF backgrounds, because they disappear. Don't tint glass just for decoration.",
  "No forced .foregroundStyle(.white) on 15pt regular text over regular glass on bright blue. Let glass pick the vibrant color, or use semibold at 17pt or larger.",
  "Don't keep Theme.surface / surface2 / background (#000, #1C1C1E, #2C2C2E) as fallbacks or as screen backgrounds. They are the remaining black. Use FondoKith, and Theme.noche only for dims and solid fallbacks.",
  "Don't rely on tabBarMinimizeBehavior / tabViewBottomAccessory when the system bar is hidden: they only affect the native bar. Never call tabViewBottomAccessory(isEnabled:) without #available(iOS 26.1).",
  "Don't mix the .tabItem and Tab(...) APIs in the same TabView. The Tab builder requires iOS 18 and the deployment target is 17.0 (ios/project.yml), so wrap it in #available or keep .tabItem + the custom bar.",
  "Don't hide the bar on pushes inside a tab (HIG: keep it visible so people know where they are). Hide it only under full-screen modals: onboarding, encounter/reveal.",
  "Don't animate the bar with a bouncy extraBounce above 0.15 or longer than 0.45s: it reads as gimmicky and delays repeated taps."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Labor illusion: showing the work beats a blank wait, and beats an instant result when the result is decent",
   "evidence": "Buell & Norton 2011, Management Science 57(9):1564-1579 (I read the full text). Exp. 1, flight search with 10-60 s waits: perceived value was higher with operational transparency (a changing list of sites being searched plus fares building up; M=5.36) than with a uniform progress bar only (M=4.96), at every wait length. Transparent waits scored close to instant results. Exp. 2: with transparency, people chose the slower service over the instant one 62% of the time at 30 s and 63% at 60 s. With a progress bar only, that fell to 42% at 30 s and 23% at 60 s. Perceived value still drifted down as waits got longer.",
   "apply_to_kith": "Replace any bare spinner, pulsing envelope or 'buscando...' text after the letter is sent with a list of the actual steps Kith runs, each with a counter or chips filling in. Keep it to 6-9 s: long enough to be seen, well short of the 15-30 s where value starts to fall."
  },
  {
   "name": "Perceived effort works through reciprocity, and it is the visible effort that counts, not the amount",
   "evidence": "Buell & Norton Exp. 3-4: perceived effort leads to reciprocity, which fully mediates the gain in value. Showing 3 sites searched versus 36 in the same 30 s did not change the effect: 'perceived effort ... exert[s] an impact on perceived value independent of labor quantity'. Transparency also raised satisfaction and intent to use again (Exp. 4).",
   "apply_to_kith": "Show steps that are personal to the user, built from their own answers (for example 'Leyendo lo que buscas: financiación seed'), not big generic numbers. A step that names their words creates more felt effort than '12.000 perfiles'. Keep the one real number the server returns (RespuestaPerfil.candidatos) as the single odometer."
  },
  {
   "name": "Boundary: effort shown before a bad result makes it worse",
   "evidence": "Buell & Norton Exp. 5 (simulated dating site, 15/30 s waits). Transparency raised value for favorable outcomes: a 15 s transparent wait scored highest of all. For unfavorable outcomes it lowered value below instant (M=2.47 vs 3.24 at 15 s; 2.10 at 30 s). Quote: 'no amount of effort can overcome consumers' natural inclination to dislike services that perform poorly'.",
   "apply_to_kith": "Only show a big 'investigation' when a decent proposal follows. If /api/propuestas returns nadieEncaja or fails, end with a short, honest state ('Esta semana nadie encaja del todo. Seguimos buscando y te avisamos.'). Never land on an empty or weak result straight after a dramatic 9 s search. In demo mode the preloaded data always has a good first match, so the full sequence is safe there."
  },
  {
   "name": "Operational transparency must be real (ethical constraint, no dark patterns)",
   "evidence": "Buell & Norton simulated the labor, but the founder's brief rules out dark patterns. Kith's pipeline is real (server/agents/README.md on origin/main): Claude labels the interview, Nova searches the pool for what the person seeks (NV-... candidates) alongside the 200 dataset people, candidates are scored both ways, and the week's proposals are built.",
   "apply_to_kith": "Each step on screen maps to a real phase. Steps may be paced for reading (minimum dwell time), but never invent work. The step list completes when the actual request completes. If the server is faster, use the dwell floor; if it is slower, the last step keeps breathing until it arrives."
  },
  {
   "name": "Unexplained and unoccupied waits feel longer",
   "evidence": "Maister, 'The Psychology of Waiting Lines' (1985), via search summaries and course chapters; I did not open the original text. Propositions: occupied time feels shorter than unoccupied time; unexplained waits feel longer; pre-process waits feel longer than in-process waits; solo waits feel longer.",
   "apply_to_kith": "Start the investigation the instant the letter goes out, so the user feels 'in process' and is never left 'waiting to start'. Fill the time with their own content (chips flying from the letter into the step list) and with Poso (the mascot) working beside them, so the wait does not feel solo."
  },
  {
   "name": "Progress-bar pacing: constant or accelerating feels fastest; slowing down at the end feels slowest",
   "evidence": "Wang, Kang & Rau (arXiv 2211.13909, full text read). With 5 s bars, constant and speed-up bars were perceived as quickest, and slow-down bars as slowest. They recommend slow-to-fast or constant bars, consistent with Harrison et al. UIST'07 ('Rethinking the Progress Bar', 5.5 s bars; I could not open its PDF, the result is cited via Wang et al.).",
   "apply_to_kith": "The top progress line (or the ring around the island) should advance at a constant pace, or speed up slightly through the steps. Never crawl at 90%. The step dwell times should get shorter toward the end (1.4 s, then 1.2, 1.0, 0.8 s), and the last fill snaps to done with a .success haptic."
  },
  {
   "name": "Timing thresholds for feedback",
   "evidence": "NN/g on progress indicators (search snippets; I did not open the page in full): no looped animation under ~1 s; looped or indeterminate indicators for 2-10 s; percent-done plus a time estimate past 10 s. Nielsen's limits: 0.1 s feels instant, 1 s keeps the flow.",
   "apply_to_kith": "Every tap (chip, send) needs visual and haptic feedback within 100 ms. The investigation runs about 7 s with the step list as its 'percent done', so it stays inside the 10 s window. If the network is still not back at 12 s, switch to a calm closing state ('Tu carta ya está en Kith. Te avisamos con tu café.') and let the user into the app. The proposal then arrives through the notch/Live Activity, and the user is never stuck."
  }
 ],
 "do": [
  "Remove the separate 'Abre tu carta / Toca el sello' step (PasosAlta.swift:230 on origin/main). On the last answer, the letter assembles itself from the user's chips (IKEA effect) for 0.6 s, folds in 3 beats (spring(duration: 0.24, bounce: 0.15) each, .impact(.soft, 0.5) per fold, as EnvioView already does), seals (spring(duration: 0.38, bounce: 0.25), .impact(.rigid)), and flies into the Dynamic Island along a timingCurve(0.5, 0, 0.9, 0.6, duration: 0.7). The island briefly widens: spring(duration: 0.3, bounce: 0.4).",
  "The ISLAND is the investigation stage. After the envelope goes in, the island-shaped capsule (drawn at the safe-area top; use a plain top capsule on non-island devices) expands to a pill about 300x44 pt with spring(response 0.45, dampingFraction 0.78). It shows a small Poso glyph on the left and the current step on the right, in white on Theme.noche (the island is black, so small text there has good contrast). The full step list sits below on FondoKith(.match) in large white semibold.",
  "Use these 6 real steps (copy in Spanish, 'tú', short, built from the user's own words). Dwell times: 1.4, 1.3, 1.2, 1.1, 1.0, 0.9 s, about 6.9 s in total, then wait for the server if needed. (1) 'Leyendo tu carta' + their 'busca' chips fly in and tick. (2) 'Mirando tu perfil en Nova' + rol · ciudad (no company) when novaImportado; otherwise 'Entendiendo a qué te dedicas'. (3) 'Buscando en Nova: <buscaArea or first busca>'. (4) 'Revisando <candidatos> personas' with the OdometroView counting up on a timingCurve(0.2, 0.7, 0.2, 1) over the step's dwell. (5) 'Quién te ayuda y a quién ayudas tú' (the two-way scoring). (6) 'Eligiendo tu café de esta semana'.",
  "Step row anatomy: a 22 pt leading glyph that morphs ProgressView, then checkmark (contentTransition(.symbolEffect(.replace)) plus .symbolEffect(.bounce) on completion), the label in Font.kithTexto(19, .semibold), and an optional detail line in kithTexto(15, .semibold) at white 0.85 opacity. Rows enter with .opacity.combined(with: .offset(y: 12)), spring(duration: 0.35, bounce: 0.2), staggered by the dwell. Completed rows dim to white 0.6. Keep at most 4 rows visible: the older ones slide up and fade.",
  "Haptics: .selection when each step completes (light and rhythmic, so it reads as work, not as reward). Pair the odometer with nothing (it would be too much). Fire .success exactly once, when the proposal is ready and the island 'opens' to drop the sealed envelope with the first proposal into 'Esta semana'. That makes the reveal the peak (peak-end rule).",
  "End on the result, not on 'done'. The island expands into the hint, a curiosity gap with a concrete clue: 'Alguien en <ciudad> que <frase porque_para_a corta>' and the CTA 'Ver tu café', with a 1.0 s minimum before it becomes tappable so the moment registers. One tap leads straight into Hoy, with the envelope already placed.",
  "Gate the theatre on outcome quality (Buell & Norton Exp. 5). If propuestas is empty or nadieEncaja, skip steps 5-6, fade the island back to its resting size, and show 'Tu carta ya está en Kith. Esta semana buscamos con calma: te avisamos cuando encaje alguien.' with a .soft haptic. No .success here.",
  "Let the request drive the pacing: start /api/perfil and /api/propuestas the moment the letter is sealed, and run them in parallel with the animation. Each step has a minimum dwell (above) and finishes once its real phase is done. The last step loops a gentle breathing pulse on the island (easeInOut 1.0 s, repeatForever) for up to 12 s total. Past that, release the user with the closing copy and deliver via notification or Live Activity.",
  "On Reduce Motion: no flight, fold or odometer roll. Cross-fade each step in 200 ms, show the final number statically, and keep the same haptics. With VoiceOver: post one announcement per step (AccessibilityNotification.Announcement), make the whole list a single container labelled 'Kith está preparando tu café', and do not auto-advance at the end; require the 'Ver tu café' button.",
  "Accessibility and contrast on #1193FF: step labels at ≥19 pt semibold white (large-text threshold), and detail lines at 15 pt semibold on a kithGlass capsule rather than raw blue. Support Dynamic Type up to accessibility sizes by switching the list to a ScrollView with the island text truncating to the verb only ('Leyendo…').",
  "Make it personal at least twice in 7 s. Quote one of their own phrases back to them (their buscaDetalle, trimmed to about 40 chars, in « » quotes), and show their rol · ciudad. Perceived effort comes from relevance, not volume.",
  "Reuse the existing pieces: EnvioView sequence, OdometroView, PosoView, Haptics.golpeSuave/golpeMedio/sello, FondoKith(.match) background (not .bienvenida with noche text; text should be white on blue). Put all timings in a single `enum RitmoInvestigacion` in the view, and any colors in Theme.swift.",
  "Demo mode: script the same 6 steps with the preloaded data (candidatos from DemoService, a fixed buscaArea) so the live demo always shows the full sequence offline in about 7 s and ends on a good first match."
 ],
 "avoid": [
  "Bare spinners, indeterminate pulses or a uniform progress bar on their own during the 'investigation'. In Buell & Norton Exp. 2, a progress-bar-only 60 s wait lost to instant results 77% of the time.",
  "Fake work: invented sources, made-up 'reading your LinkedIn' when there is no Nova profile (novaImportado == false), inflated counts. Use the real candidatos number and real pipeline phases only. Do not claim LinkedIn; say 'tu perfil en Nova' only when it was actually imported.",
  "Making the wait long to seem valuable. Value fell as waits grew in every experiment (10 to 60 s, 15 to 30 s). Target about 7 s, hard cap 12 s.",
  "A dramatic search ending in 'nadie encaja' or an error. Transparent effort followed by a poor outcome scored worst of all (M=2.10 vs 3.24 instant). Use the quiet path instead.",
  "Decelerating progress (fast start, crawl at the end, stuck at 99%). Slow-down bars were perceived as the longest.",
  ".success haptics on intermediate steps, or haptics on every odometer tick. Save .success for the single reveal, so the peak stays a peak.",
  "Small regular-weight white text directly on #1193FF (3.2:1). Also avoid Theme.noche titles over the blue welcome background (the current EnvioView uses foregroundStyle(Theme.noche)); the brief wants white on blue.",
  "Showing the matched person's name or company during the investigation. Blind until the reveal (server rule: before reveal only rol without company, nivel, ciudad).",
  "Asking for notification permission during the theatre. Ask after the 'Ver tu café' reveal, framed as 'Te avisamos cuando tu café confirme'.",
  "Mentioning 'by Nova' or Nova as a brand on screen beyond the factual source line 'tu perfil en Nova'. Kith is the brand (SaaS); the logo is one ink."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Match the indicator to how long the wait is (0.1 s / 1 s / 10 s)",
   "evidence": "NN/g 'Response Times: The 3 Important Limits' (opened): 0.1 s feels instant, under 1 s needs no indicator, over 1 s show that work is happening, over 10 s show percent done plus a way out. NN/g 'Skeleton Screens 101' (opened): show nothing under 1 s because a flashing placeholder is jarring; use a skeleton for a full page at 2-10 s, a spinner for one module, a progress bar past 10 s.",
   "apply_to_kith": "Make one Theme.Espera helper with three fixed thresholds. Under 300 ms show nothing and keep the previous content or the FondoKith background with no indicator. From 300 ms to 1 s, a shaped placeholder fades in over 200 ms. After 1 s, the placeholder starts a slow 1.6 s shimmer cycle. After 8 s, show one line of white semibold text, 'Tarda más de lo normal…', with a 'Reintentar' chip. Once a placeholder is on screen it stays at least 400 ms so it never flickers. This replaces every bare ProgressView(): ProposalsView line 98, MeetupsView line 25, NetworkView line 42, MeetupDetailView line 33 and ImportedProfileView line 20."
  },
  {
   "name": "Placeholders take the final shape and sit on the brand background, never a gray frame",
   "evidence": "NN/g (opened): a skeleton that shows only header, footer and background reads as broken, and pulsing or shimmer can distract and hurts accessibility. SwiftUI .redacted(reason: .placeholder) on real-shaped sample data is the standard way to do this. Apple's HIG Loading page did not render for me, so its exact wording is unverified.",
   "apply_to_kith": "Draw placeholders from the real views with sample data and .redacted(reason: .placeholder), tinted white at 22% opacity on the blue (add Theme.placeholder = Color.white.opacity(0.22) and do not use gray). On 'Esta semana', show one sealed envelope at the real card size and position, plus the PageIndicator with 3 dots. On Quedadas, show the QuedadaHero outline and 2 rows. On Kith, show 4 ConnectionRow outlines. For the shimmer, sweep a white 0→0.35→0 gradient band left to right with .linear(duration: 1.6).repeatForever(autoreverses: false); NN/g's secondary sources say a sweep reads as shorter than a pulse (unverified primary). With Reduce Motion, use a static 22% fill. Hide placeholders from VoiceOver with .accessibilityHidden and post a single 'Cargando tus propuestas' announcement."
  },
  {
   "name": "Visible effort raises perceived value (labor illusion), but only when it is real",
   "evidence": "Buell & Norton, 'The Labor Illusion: How Operational Transparency Increases Perceived Value', Management Science 57(9), 2011 (found by search; I did not read the full text): across 5 experiments, people preferred a slower result that showed its work, such as a running tally of what was being searched, over an identical instant result. The effect runs through felt reciprocity. Smashing Magazine's 'True Lies of Optimistic UIs' (opened) adds that artificial delays are not legitimate.",
   "apply_to_kith": "After the last onboarding answer, replace the blank wait with a 'Kith te está conociendo' screen on FondoKith(.datos). One line at a time, it lists the real steps the backend runs, with the user's own data filled in: 'Leyendo tu perfil en Nova… {puesto} en {empresa}', 'Cruzando lo que buscas: {busca[0]}', 'Mirando 1.240 perfiles de Madrid' (only if the server returns that count; otherwise drop the number), 'Encontrando a alguien a quien tú también ayudes'. Each line enters with .spring(response: 0.45, dampingFraction: 0.85) moving 12 pt up with opacity, gets a light .impact(weight: .light, intensity: 0.5) when it appears, and turns into a ✓ when its step finishes. The sequence must take at least 2.4 s (4 lines × 600 ms) so it can be read, and at most as long as the real call. If the call returns early, run the remaining lines at 250 ms each; never stall on a finished result. End with a single .success haptic and morph into the first envelope with matchedGeometryEffect. This is the 'investiga tu LinkedIn' moment Ángel asked for, and it stays ethical because every line describes something that actually happened."
  },
  {
   "name": "Optimistic UI for simple, reversible actions; honest waiting for the ones that matter",
   "evidence": "Smashing Magazine (opened): use it when failures are about 1-3% or fewer and the outcome is binary. Feedback should arrive within about 100 ms and failures within the roughly 2 s flow window. Revert quietly for trivial actions and explain clearly for serious ones. Do not use it when the response takes over 2 s or the action is critical.",
   "apply_to_kith": "Optimistic: Aceptar or Pasar on a proposal, sending the letter, rating a connection, and Enviar on an introduction in MeView. Within 100 ms, run the success animation (the envelope flies up into the Dynamic Island, spring response 0.5 / damping 0.78) and drop the inline ProgressView that currently swaps the button label (PropuestaKith line 59, ProposalCard line 153, MeView line 148). On failure, put the card back with .spring(response: 0.35, dampingFraction: 0.7), fire .warning, and show a glass toast for 4 s: 'No se ha enviado. Reintentar'. Not optimistic: 'Estamos juntos' or the tap in EncounterFlowView, and 'He llegado'. Those depend on another real phone, so keep an in-button indicator and show the actual status text ('Buscando su iPhone…')."
  },
  {
   "name": "An empty state means a status, the reason, and one next step, never a dead end",
   "evidence": "NN/g, 'Designing Empty States in Complex Applications' (opened): say clearly that there is nothing yet, teach in context how content arrives, and give a direct action. Never leave a fully blank screen. Never show 'no records' while data is still loading, because flashing empty-then-full erodes trust.",
   "apply_to_kith": "Render an empty state only after the load has finished: semana != nil && baraja.isEmpty. Each one uses FondoKith, a large white Allo title, a white semibold 17 pt subtitle (17 pt semibold because white on #1193FF is 3.2:1, too low for small regular text), and one glass chip as its action. Hoy, all answered: 'Ya está todo por esta semana', subtitle with the live countdown 'Nuevas cartas en 3 d 4 h', chip 'Ajustar lo que busco'. Quedadas: 'Tu primer café está a una carta', chip 'Ver esta semana'; keep this one, but swap the Theme.background stroke for a glass ring. Kith: 'Tu red empieza con un café', subtitle 'Cuando os juntéis y acerquéis los móviles, aparece aquí', chip 'Ver mis quedadas'. Replace EmptyStateView/ContentUnavailableView, which inherits black and gray styling, with a KithVacio(titulo:subtitulo:accion:) component. Its symbol idles with a 3 s breathe (scale 1.0→1.04, .easeInOut, repeatForever) and is still under Reduce Motion."
  },
  {
   "name": "Errors come inline, in context and recoverable; no blocking alert",
   "evidence": "Smashing (opened): sudden notifications for trivial failures break focus; serious ones need clear, actionable guidance. NN/g response-time limits (opened): show the failure while the user is still in flow (about 2 s). The current code routes every failure into a global .alert('Algo ha fallado') in KithApp line 33.",
   "apply_to_kith": "Keep the global alert only for failures that leave nothing on screen to recover from. Everywhere else, use a KithAviso glass capsule that drops from the top, ideally out of the Dynamic Island, with .spring(response: 0.4, dampingFraction: 0.8). It shows one line of semibold white text and at most one action, auto-dismisses after 4 s, can be swiped up, and is announced to VoiceOver with AccessibilityNotification.Announcement. Copy: 'Sin conexión. Te enseño lo último que tengo' (when falling back to cache or demo); 'No se ha enviado. Reintentar'; 'El otro iPhone no responde. Acercaos un poco más'. Never show raw localizedDescription. Map KithError cases to these sentences in a single function. Haptic is .warning, never .error, because nothing the user did was wrong."
  },
  {
   "name": "Falling back to demo must look like a feature, not a degraded mode",
   "evidence": "CLAUDE.md requires a preloaded demo mode for network or API failures. AppModel.intentar already falls back automatically after 1 retry plus 600 ms. NN/g (Loggly example): offering sample data lets people start right away.",
   "apply_to_kith": "With auto-demo on, keep the screen exactly as it is and show nothing that interrupts. Add a small glass pill in the header, 'Ejemplo', with a theatermasks icon and white semibold caption2 text; tapping it opens 'Sin servidor ahora mismo. Te enseño datos de ejemplo hasta que vuelva'. Drop the full-width DemoBanner row on Theme.surface (#1C1C1E), which is one of the black slabs Ángel flagged. When the server comes back, replace the content silently with a 300 ms crossfade and no haptic."
  },
  {
   "name": "Pull-to-refresh and background reloads never wipe the screen",
   "evidence": "NN/g (opened): showing an empty state while loading and then replacing it erodes trust. Stale-while-revalidate is standard practice (my inference, not from a cited source).",
   "apply_to_kith": "cargar() never sets semana, quedadas or conexiones back to nil before it fetches. Keep the old data, refresh in place, animate the diff with .smooth(duration: 0.35) plus .contentTransition(.numericText()) on the counters, and fire .selection only when something actually changed. MeetupsView reloads on every pop (onChange(of: path)), and that reload must not flash a placeholder. On cold start, read the last snapshot from disk so the first frame shows real cards."
  },
  {
   "name": "Waits in the encounter flow get playful, real-time feedback",
   "evidence": "NN/g: past 1 s, show that the system is working; past 10 s, give progress and a way out. EncounterFlowView currently writes raw status strings into `status`.",
   "apply_to_kith": "While searching for the other phone, show two BlindArt circles drifting toward each other, using the NearbyFinder distance as determinate progress where available. Fire .impact(weight: .light) at each 0.5 m step closer. Status copy: 'Buscando su iPhone…', then 'Ya os veo, acercaos', then 'Casi'. After 12 s, show the chip 'Probar de nuevo' and the hint 'Activad Bluetooth y wifi los dos'. Under Reduce Motion, replace the drift with a crossfade and a number label: '2,4 m'."
  }
 ],
 "do": [
  "Add Theme tokens instead of hex in views: Theme.placeholder (white 0.22), Theme.Espera.umbralMostrar = 0.3 s, minVisible = 0.4 s, shimmerCiclo = 1.6 s, avisoLento = 8 s, plus the springs Theme.muelleEntrada = .spring(response: 0.45, dampingFraction: 0.85) and Theme.muelleRevertir = .spring(response: 0.35, dampingFraction: 0.7).",
  "Build one Cargable<T> view modifier that takes the state (.cargando/.listo/.vacio/.error) and applies the delay, minimum-visible and 8 s slow-wait rules, so every tab behaves the same.",
  "Replace the five bare ProgressView() calls (ProposalsView:98, MeetupsView:25, NetworkView:42, MeetupDetailView:33, ImportedProfileView:20) with placeholders that have the real shape, using .redacted(reason: .placeholder) on FondoKith.",
  "Make Aceptar, Pasar, sending the letter, rating and sending an introduction optimistic: animate within 100 ms, keep the API call in the background, and revert with a spring plus a 4 s inline toast on failure.",
  "Build the 'Kith te está conociendo' investigation sequence from real data (Nova profile fields, busca/ofrece, server counts if available): at least 2.4 s and never longer than the real call, light haptic per line, .success once at the end, then a matchedGeometryEffect into the first envelope.",
  "Write empty-state copy that names the next real event, e.g. 'Nuevas cartas en 3 d 4 h' via Tirada.textoCuentaAtras(). The live countdown turns a dead end into anticipation.",
  "Keep old data on screen during refresh and crossfade the diff; persist a last-known snapshot so a cold start opens on real content.",
  "Map every KithError to one short, warm Spanish sentence with one action; use .warning haptics and announce errors to VoiceOver.",
  "Under Reduce Motion: no shimmer (static fill), 200 ms crossfades instead of springs, and the investigation lines appear without moving."
 ],
 "avoid": [
  "Bare ProgressView spinners centered on an otherwise empty screen. They are the dead screens Ángel is reacting to.",
  "Showing any placeholder for loads under 300 ms, or hiding one before it has been visible for 400 ms (flicker).",
  "Fake progress, or delays invented to look busy: every line of the investigation must be a real step, and it must never be held back once the result is ready (Smashing: artificial delays are not optimistic UI; ethics constraint).",
  "Gray or black skeleton boxes, Theme.surface (#1C1C1E) slabs, or ContentUnavailableView defaults on the blue background.",
  "Empty states that appear before loading finishes, or that have no action.",
  "Global 'Algo ha fallado' alerts, or raw localizedDescription strings, for recoverable or trivial failures.",
  "Optimistic UI for the two-phone tap or 'He llegado'. These depend on another device and must show their real status.",
  "Small regular-weight white text on #1193FF (3.2:1): status and error copy must be semibold at 17 pt or larger, or sit on a glass chip.",
  ".error or .success haptics for loading or failure states. Keep .success for the end of the investigation and the reveal."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Variable reward lives in the content, never in the schedule",
   "evidence": "Variable-ratio reinforcement (slot machines) produces compulsive checking because the reward timing is random. Eyal's Manipulation Matrix (nirandfar.com/tag/matrix; Adobe blog 2017 summary) asks 'Would I use it myself?' and 'Will it help users materially improve their lives?'. Kith passes only if the surprise is who the person is and why they fit, not whether a reward shows up at all. The dopamine prediction-error point comes from the earlier research summary; I did not re-open a primary source for it.",
   "apply_to_kith": "Delivery is fixed and predictable: one batch on Monday. Tirada.textoCuentaAtras already shows 'Nuevas el lunes · n días'. Keep that and never add random drops, 'bonus' proposals or pull-to-refresh that can produce a new person. The variable part is only the content behind the seal: the fit, the 'Ganáis los dos' reason and the icebreaker. Pull-to-refresh on Esta semana may re-fetch, but if nothing changed it must return the same cards with a .selection haptic and no shimmer that hints at new content. The first card should always be the one with the highest fit (sort by afinidad, descending) so the first surprise is a good one, not a coin flip."
  },
  {
   "name": "Natural stopping cues (finite feed)",
   "evidence": "Center for Humane Technology principles (humanetech.com/humane-product-design, Foundations course) list 'protect attention' and treat human psychology as a design constraint. A community 'Humane Design Guide' worksheet, which I could not confirm is official CHT material, lists optimizing for screentime and artificial scarcity as harms. ProposalsView already ends with 'Ya está por esta semana… deja el móvil: lo bueno pasa en persona.'",
   "apply_to_kith": "Esta semana must always visibly end. Show at most 3 envelopes and a 'N de 3' indicator, and replace the last card with a closing state (the peak-end 'end'). The end state needs one clear ending moment: the two-ring logo merges once (spring response 0.6, damping 0.8, single .success haptic only if there was a match, otherwise none), plus at most one button ('Ver mis quedadas'). No 'Ver más', no 'Explorar perfiles', no recommendations below it. This is the ethical counterweight to the 'full dopaminic' request: the dopamine goes into the moments, not into time on app."
  },
  {
   "name": "No confirmshaming, especially on 'Pasar'",
   "evidence": "NN/g 'Deceptive Patterns' (nngroup.com/articles/deceptive-patterns) defines emotionally manipulative design as designs that 'scare, guilt, or shame users into making a choice that the business favors', with confirmshaming as the decline-link variant. Mozilla's explainer (blog.mozilla.org, search snippet only) gives similar examples.",
   "apply_to_kith": "The decline option is the 'Pasar' icon in ProposalCard. Give it a visible label 'Pasar' with the same font weight and size as 'Quiero conocerte', as a secondary glass button, and a target of at least 44x44 pt. Never write copy such as '¿Seguro que quieres perder esta oportunidad?' or 'No, prefiero no crecer'. Use a neutral confirmation toast instead: 'Hecho. No se lo diremos.' with a .impact(.light) haptic, equal in weight to the accept haptic. Accepting may have the richer animation (the envelope flies into the Dynamic Island). Declining is a quiet 0.25 s fade-and-scale to 0.9, with no shake, sad face or red. The same goes for onboarding 'Ahora no' and skip actions: name them plainly."
  },
  {
   "name": "No fake scarcity or urgency",
   "evidence": "Government of Canada OECD-based taxonomy (ised-isde.canada.ca types-dark-patterns, search snippet) defines urgency as 'imposing a real or fake perceptible limit'. App Store Review Guideline 2.3.1(a), which I opened, bans misleading marketing, and 1.1.6 bans 'false information and features'. FTC 2022 report 'Bringing Dark Patterns to Light': I opened only the landing page, not the PDF, so its categories are unverified here.",
   "apply_to_kith": "The weekly cadence is a real constraint, so 'Nuevas el lunes' is honest. Never add second-level countdowns, red timers, 'Solo quedan 2 huecos', 'X personas están mirando tu propuesta', or 'Caduca en 3 h' unless the server really expires it. Even then, use calm copy: 'Esta propuesta sigue abierta hasta el domingo'. Use no red or amber anywhere on Esta semana. The clock glyph stays Theme.textSecondary or white at 70 % opacity, and nothing pulses."
  },
  {
   "name": "No streak punishment: celebrate presence, never penalize absence",
   "evidence": "This is a general dark-pattern critique of loss-aversion streaks (Duolingo-style 'you'll lose your streak' notifications). I did not open a primary source for it, so treat it as unverified. NN/g's nagging category covers 'repeatedly pressing users to agree… even though they may have already declined'.",
   "apply_to_kith": "Kith has no streak. If the network screen shows a count ('Tus kith: 4'), it only grows, and you never lose a kith for skipping a week. A skipped week gets no message. When the user comes back after weeks away, greet them with 'Hola de nuevo. Esta semana te he encontrado a alguien.' and not 'Llevas 3 semanas sin quedar'. Keep cumulative milestones only, as small one-time celebrations: first coffee, first introduction made, 5 kith. Each gets one .success haptic and a 0.8 s confetti-free glow of the logo, never a progress bar toward the next one."
  },
  {
   "name": "Notifications: earned, opt-in and with a cap",
   "evidence": "App Store Review Guideline 4.5.4 (opened): 'Push Notifications must not be required for the app to function… should not be used for promotions or direct marketing purposes unless customers have explicitly opted in… and you provide a method in your app for a user to opt out.' 4.5.3: do not send unsolicited messages, including Live Activities. Apple HIG 'Managing notifications': the page did not render, so the guidance to ask in context and use provisional authorization is from my knowledge and unverified.",
   "apply_to_kith": "Ask for notification permission only after the first 'Quiero conocerte', using an in-app pre-sheet ('¿Te aviso cuando la otra persona diga que sí? Solo eso, y el lunes cuando haya nuevas.' with buttons 'Avísame' and 'Ahora no'). Never ask during onboarding. If the user taps 'Ahora no', do not ask again for at least 7 days and never more than twice in total (anti-nagging). Cap pushes at about 3 a week: Monday batch, mutual match, and a reminder 1 h before the coffee. Use interruptionLevel .active for the match and the 1 h reminder, .passive for the Monday batch, and never .timeSensitive for marketing. A Dynamic Island Live Activity is allowed only for the day of a confirmed coffee (countdown to the meeting and location), not to advertise proposals. Add an in-app toggle in Yo, 'Avisos', that mirrors the system setting."
  },
  {
   "name": "Permissions and data: ask for what the moment needs, and show it",
   "evidence": "App Store Review Guidelines 5.1.1(ii) 'Apps must also provide… an easily accessible and understandable way to withdraw consent', 5.1.1(iii) data minimization, 5.1.1(iv) 'must… not attempt to manipulate, trick, or force people to consent', and 5.1.1(v) 'If your app supports account creation, you must also offer account deletion within the app' (all opened).",
   "apply_to_kith": "The 'Kith te investiga' moment after onboarding, where it reads your LinkedIn via Nova, must be transparent and not creepy. Show the sources as they are read ('Leyendo tu perfil profesional…', '3 puestos', '2 sectores') and let the user correct any inferred fact with one tap ('No es así'). Before it runs, one sentence: 'Uso tu perfil público para afinar a quién te presento. Puedes borrarlo cuando quieras.' Add 'Borrar mi cuenta' in Yo (5.1.1(v)) and a 'Qué sé de ti' list. Request location (Geocerca) and UWB/Nearby only at the moment of an event or coffee, with a one-line reason. The new 'Ya tengo cuenta' path must not be hidden or smaller than 'Empezar': show it as a secondary glass button at the same height."
  },
  {
   "name": "Delight without slot-machine sensory language",
   "evidence": "This is inference from the variable-reward and ethics sources above, not a specific citation. Casino-style cues (spinning, rolling numbers, coin sounds, near-miss animations) are the sensory signature of variable-ratio reward.",
   "apply_to_kith": "The envelope reveal can be the emotional peak, but the motion should read as 'a letter arriving', not 'a reel spinning'. Do not shuffle cards, run spinning or rolling number counters on the fit percentage, show 'near miss' teases (a blurred face) or play coin or win sounds. Specs: the envelope drops from the Dynamic Island with spring(response 0.5, dampingFraction 0.78), the seal breaks with .impact(.medium), and the content fades up 0.3 s later with spring(response 0.4, dampingFraction 0.9). The fit percentage appears static (or counts up once over at most 0.6 s, eased, with no per-tick haptics). One haptic per meaningful event, never a haptic train. With Reduce Motion, a 0.2 s crossfade replaces all of it, keeping the single haptic."
  }
 ],
 "do": [
  "Keep the weekly batch predictable ('Nuevas el lunes'). Make only the content surprising, and put the best-fit envelope first.",
  "Always end Esta semana with a closing state (max 3 cards, 'N de 3' indicator, at most one button), with copy like 'Ya está por esta semana. Lo bueno pasa en persona.'",
  "Give 'Pasar' a visible text label, equal typographic weight to 'Quiero conocerte', a 44 pt minimum target, and the neutral toast 'Hecho. No se lo diremos.' with .impact(.light).",
  "Ask for notification permission only after the first accept, through an in-app pre-sheet. After 'Ahora no', re-ask no sooner than 7 days and at most twice in total.",
  "Cap pushes at about 3 a week (Monday batch .passive, mutual match .active, 1 h before the coffee .active). Allow a Live Activity in the Dynamic Island only on the day of a confirmed coffee.",
  "Make 'Kith te investiga' transparent: name what is being read, let the user fix wrong inferences with one tap, and add a 'Qué sé de ti' list plus 'Borrar mi cuenta' in Yo (App Store guideline 5.1.1(v)).",
  "Show 'Ya tengo cuenta' as a secondary glass button at the same height as 'Empezar', and never hide it.",
  "Celebrate cumulative milestones once each (first coffee, first introduction, 5 kith) with one .success haptic and an 0.8 s logo glow.",
  "Give the reveal spring(response 0.5, damping 0.78) from the island, .impact(.medium) on the seal, and the content in 0.3 s later. With Reduce Motion, use a 0.2 s crossfade and keep the single haptic.",
  "Greet returning users warmly ('Hola de nuevo. Esta semana te he encontrado a alguien.') and never mention how long they were away."
 ],
 "avoid": [
  "Random or extra proposal drops, 'bonus' envelopes, or pull-to-refresh that can produce new people (variable-ratio schedule = slot machine).",
  "Confirmshaming copy on any decline or skip ('¿Seguro que quieres perder esta oportunidad?', 'No, prefiero quedarme solo').",
  "Fake scarcity or urgency: second-level countdowns, red or amber timers, 'Solo quedan 2', 'X personas miran tu propuesta', invented expiries.",
  "Streaks, loss-aversion messaging ('Vas a perder tu racha'), shrinking counters, or any penalty for skipping a week.",
  "Asking for notifications, location or contacts during onboarding or before the user has received any value. Repeated permission nags.",
  "Promotional pushes without explicit opt-in (App Store guideline 4.5.4), .timeSensitive used for marketing, and Live Activities that advertise proposals.",
  "Infinite feeds, 'Explorar más perfiles', or recommendations beneath the end-of-week state.",
  "Casino sensory cues: spinning or shuffling envelopes, rolling number counters with tick haptics, coin or win sounds, blurred-face 'near miss' teases, haptic trains.",
  "Making the decline path visually smaller, lower-contrast or harder to reach than the accept path (asymmetric choice architecture), or a 'Ya tengo cuenta' that is hidden.",
  "Opaque profiling: silently scraping LinkedIn without showing sources, or making inferred data impossible to correct or delete."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "A small curated set should look like an editorial pick, not a pile of envelopes",
   "evidence": "Hinge Most Compatible shows one pick a day at the top of Discover. Hinge framed it as the fix for 'too many options, with too few results' and claims users were 8x more likely to go on dates (Hinge's own figure, unverified; sources: help.hinge.co/hc/en-us/articles/360011233073, engadget.com/2018/07/12/hinge-most-compatible-suggestions). Hinge Standouts is a separate, smaller daily set where acting costs something (a Rose) (help.hinge.co/hc/en-us/articles/360057625534). On origin/main, ios/Kith/Views/Proposals/ProposalCard.swift wraps a white letter (Theme.noche text) inside SobreCarta. The envelope and white card are the 'weird borders, not on-style' the founder means.",
   "apply_to_kith": "Replace SobreCarta and CargandoSobre in 'Esta semana' with three 'fichas' on the FondoKith(.propuestas) blue. Card 1 is the hero, labeled 'La que más encaja' (highest encajeMutuo), and the API order must put it first. Cards 2 and 3 are the same component. Keep the envelope metaphor only for the moment the reply is SENT (see the Dynamic Island send), not for browsing."
  },
  {
   "name": "Glass is for navigation and controls; the content card uses fills and vibrancy, never glass on glass",
   "evidence": "WWDC25 'Meet Liquid Glass' (developer.apple.com/videos/play/wwdc2025/219, transcript opened) says glass 'is best reserved for the navigation layer that floats above the content'. It also says 'always avoid glass on glass… use fills, transparency, and vibrancy for the top elements', and that tinting should only emphasise primary actions: 'When every element is tinted, nothing stands out'. Clear glass needs a dimming layer and bold content.",
   "apply_to_kith": "Card body: Theme.velo (new token, white 0.14 opacity) fill plus a 1 pt edge stroke from Theme.filo (white 0.45 at the top to white 0.08 at the bottom). Add a shadow in Theme.noche at 0.25 opacity, radius 30, y 18. Use Theme.cardRadius (28) and a continuous corner. Put kithGlass only on the floating action bar under the card (pass and accept, in a GlassEffectContainer on iOS 26) and on the 'Por qué' pill. The one tinted or solid element is the accept button."
  },
  {
   "name": "Depth comes from scroll position, not from decoration",
   "evidence": "NN/g cards article (nngroup.com/articles/cards-component, opened): cards are an entry point, the whole card should be tappable, and they need 'a drop shadow or similar depth cue'. Carousels hide items, so a peek is needed.",
   "apply_to_kith": "Keep the horizontal paging, but switch to .scrollTargetBehavior(.viewAligned) with a 12 pt peek of the next card: card width = container - 2*Theme.margin - 24. Drive depth with .scrollTransition(.interactive): off-centre cards scale to 0.92, opacity 0.55, rotation3DEffect ±8° on Y, perspective 0.6, blur 2. Disable rotation and blur under Reduce Motion. Tapping the card body opens PorQueSheet, which makes the whole card the entry point."
  },
  {
   "name": "Concrete curiosity gap: show the fit, hide only the identity",
   "evidence": "Timeleft holds the group reveal until the day before. A Pratt critique (ixd.prattsi.org/2025/02/design-critique-timeleft-app, opened) says this 'creates anxiety' and asks for a preview of interests and bio right after booking, plus a 'How We Match' explanation.",
   "apply_to_kith": "The card shows role, sector, distance, a one-line concrete reason and the 'Te aporta' chips right away. Name and photo stay hidden until the phones touch. Give the reason one sentence in kithDisplay 20 bold white, e.g. 'Ha lanzado dos marketplaces y busca a alguien de datos como tú.' The 'Cómo lo hemos elegido' answer lives in PorQueSheet, showing the source ('con datos de Nova Recruiter', as provenance text, not brand). This keeps Nova central to matching for the MVP without any 'by Nova' branding."
  },
  {
   "name": "Peak-end: answering is a small peak, the end of the week is a designed ending",
   "evidence": "Peak-end rule and goal-gradient from the earlier research summary. Pratt's Timeleft critique notes users lack clear 'what happens next' signifiers.",
   "apply_to_kith": "Replace the '1 de 3' text with three top progress segments (Capsule 4 pt high, a third of the width minus 6 pt gaps; answered = white, current = white 0.6, pending = white 0.2). Fill each segment with spring(duration 0.45, bounce 0.2). The ending screen sums up the week ('Has dicho sí a 2. Te avisamos en cuanto respondan.') plus a countdown chip 'Nuevas el lunes · 9:00'. Use Haptics .success only when a match exists, never for simply finishing."
  }
 ],
 "do": [
  "FILES: ios/Kith/Views/Proposals/ProposalsView.swift, ProposalCard.swift, TiradaComponents.swift and Views/Components/ObjetosPantallas.swift (SobreCarta and CargandoSobre live there on origin/main). Add the tokens to ios/Kith/Theme/Theme.swift: velo = Color.white.opacity(0.14), filoArriba = white 0.45, filoAbajo = white 0.08, chipOscuro = Theme.noche.opacity(0.32), sombraFicha = Theme.noche.opacity(0.25). Put no hex values in views.",
  "HEADER: 'Esta semana' in kithDisplay 34 heavy white. Below it, one line in kithTexto 15 semibold white: 'Tres personas elegidas para ti · quedan 4 días'. Put the 3 progress segments under that line, 8 pt below. Drop the plain 'N de 3' text but keep the accessibilityLabel 'Propuesta 2 de 3'.",
  "CARD LAYOUT, top to bottom with 20 pt padding: (1) a 'La que más encaja' badge on card 1 only: capsule in Theme.chipOscuro, kithTexto 13 semibold white, sparkle symbol. (2) An aura disc of 72 pt: BlindArt clipped to a circle using only blue palette tones (Theme.cielo, hielo, azul700), with an 'eye.slash' glyph. (3) Role in kithDisplay 28 heavy white, 2 lines max, minimumScaleFactor 0.8. (4) Sector · nivel · distancia in kithTexto 15 semibold white at 0.85 opacity. (5) Reason in kithDisplay 20 bold white, 3 lines max. (6) 'Te aporta' chips: up to 3, in Theme.chipOscuro, kithTexto 14 semibold white, 32 pt tall. Never use small regular text on the blue.",
  "ACTION BAR: floats 16 pt under the card, outside it, in a GlassEffectContainer with kithGlass(in: .capsule) on iOS 26 and the material fallback below. Left: a 56 pt pass circle with 'xmark', accessibilityLabel 'Pasar'. Right: a full-width white button labeled 'Quiero ese café' with Theme.noche text, cup.and.saucer.fill and kithTexto 17 bold. Text contrast is about 17:1, and it is the only tinted element.",
  "ENTRY CHOREOGRAPHY on first load: the header fades in at 0 ms. Card 1 rises from y +24, scale 0.96, blur 8 to 0, at 120 ms with spring(duration 0.5, bounce 0.18). The peeks of cards 2 and 3 slide in at 200 and 260 ms, then the action bar at 320 ms. Run it once per week (keyed on semana id), not on every tab switch. Under Reduce Motion use opacity only, easeOut 0.2 s.",
  "LOADING (replaces CargandoSobre): show a card-shaped placeholder with the same geometry, a slowly breathing aura (opacity 0.5 to 0.8 over 1.6 s, easeInOut, repeating) and rotating status lines every 1.2 s in kithTexto 15 semibold white: 'Leyendo lo que buscas…', 'Cruzando con perfiles de Nova Recruiter…', 'Comprobando que os ayudáis los dos…'. Show at least 900 ms so the 'investigation' reads as work (labor-illusion effect, from Buell and Norton 2011; I did not open the paper here). Skip the minimum in demo-mode UI tests.",
  "ACCEPT BY SWIPE UP: rubber-band the drag at 0.6 of the finger movement. Commit at -120 pt OR velocity below -600 pt/s, with a dominant-axis check (|dy| > 1.5|dx|). Fire Haptics.elegir (.selection) once when crossing the threshold and again if it falls back under it. On commit fire Haptics.confirmar. While dragging past -40 pt, show a 'Suelta para decir sí' hint above the card at 0 to 1 opacity.",
  "SEND INTO THE DYNAMIC ISLAND (the founder's favourite): on accept, the card shrinks to a capsule (scale 0.12, cornerRadius 28 to 18) and flies to the top-center safe-area anchor with spring(duration 0.5, bounce 0.08). Reuse the island-anchor geometry the onboarding welcome already uses, with a fallback to the top safe-area centre on notch and SE devices. Then a black capsule widens for 1.4 s with the symbol 'paperplane.fill' and 'Enviado' in kithTexto 14 bold white, and shrinks back. Haptics.sello fires at impact. The real call app.responder runs in parallel; on failure, spring the card back with a .error haptic and the inline message 'No se ha enviado. Reinténtalo.'",
  "PASS: the card sinks 40 pt, scales to 0.94 and fades out over 0.28 s easeIn, with Haptics.golpeSuave. The next card slides to centre with .snappy, and the segment turns white at 0.5 opacity (answered with no). Do not show a 'Pasar' confirmation dialog.",
  "ACCEPTED STATE: the card stays in the deck at 0.8 opacity with a slow pulsing 2 pt white glow on its edge (2 s period, still under Reduce Motion). The action bar becomes a single line: 'Esperando su sí · te avisamos' with an 'hourglass' symbol. If the API returns a match, go straight to MatchView (the peak) with .success.",
  "END OF WEEK: show DosTazas, then a title in kithDisplay 28 heavy white that depends on what happened ('Café en marcha.' / 'Has dicho sí a 2. Ahora les toca a ellos.' / 'Esta semana nadie encaja. Preferimos no hacerte perder el tiempo.'). Add the countdown chip 'Nuevas el lunes · 9:00' in Theme.chipOscuro. The only button is 'Ver mis quedadas', and only when there is a match.",
  "ACCESSIBILITY: each card is one element (.accessibilityElement(children: .combine)) with custom actions 'Quiero ese café', 'Pasar' and 'Ver el porqué'. Swipe up is never the only path. Give the hero badge an .isHeader trait. Dynamic Type: at accessibility sizes use the ViewThatFits fallback with ScrollView inside the card. Don't auto-advance when VoiceOver is running.",
  "COPY: write 'Quiero ese café' (not 'Aceptar el café'), 'Pasar', 'Ver el porqué', 'La que más encaja' and 'Tres personas elegidas para ti'. Use 'tú', keep it short, and write no 'Nova' in branding positions."
 ],
 "avoid": [
  "Envelopes, flaps, wax seals and white letter cards for browsing proposals (SobreCarta, CargandoSobre, the 'sello de Poso'). They are the 'weird borders, off-style' the founder rejected, and they add a tap ('Abre tu carta') between the user and the content.",
  "glassEffect on the proposal card itself, or glass chips placed on a glass card. Apple says to keep glass for the navigation and control layer and never to stack glass on glass.",
  "Tinting every element blue or white-filling several buttons. Only the 'Quiero ese café' button is solid.",
  "Small regular-weight white text directly on #1193FF (about 3.2:1). Use 15 pt semibold or larger, or put it on Theme.chipOscuro.",
  "Percent rings, scores or '92 % encaje' numbers on the card. They read like a dating app and invite comparison. The reason sentence carries the fit, and the ring can stay in PorQueSheet if wanted.",
  "Infinite or refillable feeds, 'see more' buttons or streak counters. The scarcity of three a week is the product, and the end screen should push you out of the app, ethically with no dark patterns.",
  "Hiding everything until the meeting, as Timeleft does. The critique shows it breeds anxiety; hide only name and photo.",
  "Showing 'Encontrado con Nova' (SelloEncontradoConNova) on the card as branding. Move the provenance into PorQueSheet as 'con datos de Nova Recruiter' so the hackathon jury still sees Nova doing the matching.",
  "Removing accepted cards from the deck immediately, or using .success haptics for non-peak moments.",
  "A 3D rotation, blur or entry stagger that plays again on every tab switch, or any of it under Reduce Motion."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Endowed progress: start the bar already partly filled, and give a real reason for it",
   "evidence": "Nunes & Drèze 2006 (JCR 32(4):504-512), car-wash field study: an 8-stamp blank card had 19% completion; a 10-stamp card with 2 stamps pre-filled had 34%, for the same 8 purchases (rates from coglode.com summary; the USC PDF would not load, so the numbers are not checked against the paper). Kivetz, Urminsky & Zheng 2006 (JMR 43:39-58, PDF opened and read): a 12-stamp coffee card with 2 'bonus' stamps framed as a joining gift was finished in 12.7 days vs 15.6 days for a plain 10-stamp card, about 20% faster. In that study the head start was framed as earned or given, not as an arbitrary bar.",
   "apply_to_kith": "On main today, ProgresoFino counts the current step as filled (segmentosLlenos = index+1), so screen 1 shows 1/5. That is endowment with no reason given. Make the first segment a real thing the user has already done, not a placeholder: segment 0 = 'Hola' (they tapped Empezar on the welcome screen; if a Nova/LinkedIn import exists, show it as 'Tu perfil · ya lo tenemos'). The segment arrives pre-lit, with a 0.6 s glow on entry and no haptic. Bar: 6 segments = [Hola ✓] rol · busca · ofrece · regla · envío. The question screens then fill 2-5, and the 6th fills only when the letter is actually sent."
  },
  {
   "name": "Goal-gradient: effort rises near the goal, so make the last steps feel close and the end visible",
   "evidence": "Kivetz et al. 2006: time between purchases fell 20% (0.7 days) from the first to the last stamp, and purchase rates 'reset' to a lower level after a reward was earned (postreward resetting, PDF lines 81 and 731-781).",
   "apply_to_kith": "Small numbers matter more near the end: after regla, the bar has a single gap left and the letter screen says 'Último paso'. Avoid a 100% that is followed by more work. Today 5/5 is full on the carta screen before sending, which wastes the peak. Plan for the post-reward reset: after the first coffee, start the next goal pre-endowed instead of from zero (in Esta semana, 'Tu próxima quedada' already shows 1 of 3 signals ready, e.g. availability already known). Only show this when it is true."
  },
  {
   "name": "Fast-to-slow pacing beats constant pacing; slow-to-fast hurts",
   "evidence": "Villar, Callegaro & Yang 2013 meta-analysis of 32 experiments (Social Science Computer Review 31(6), abstract opened on research.google): a constant progress indicator did not significantly reduce drop-off and increased it when the incentive was small; fast-to-slow reduced drop-off; slow-to-fast increased it. NN/g (Sherwin 2014, opened) repeats this for surveys.",
   "apply_to_kith": "Order steps from cheapest to costliest: one-tap rol (single choice, ~0.4 s) → busca/ofrece chips → regla → envío. Make the early segments visibly wider: use proportional widths, with segment flex weights [1, 1.2, 1.2, 1.2, 1, 1.4], so the first two taps cover about 35% of the bar. Never add a step after the user has seen the total. The conditional 'area' step correctly does not add a segment (it is filtered out today); keep it that way and show it as half of the busca segment."
  },
  {
   "name": "Respond to every tap with micro-progress (the bar should never sit still while the user acts)",
   "evidence": "NN/g: give immediate feedback for every action, or users assume it failed. Goal-gradient: each visible unit of progress raises effort.",
   "apply_to_kith": "On multi-select screens (busca/ofrece, auto-advance today at 1100 ms), the first chip tap fills the current segment to 55% (spring response 0.35, damping 0.8). A second chip goes to 75%. The advance takes it to 100% with the glow. Restart the 1100 ms timer on each tap. Under the chips, show a 2 pt white line that drains over the remaining time (a timer you can see, so the auto-advance never surprises anyone). Single-choice screens take the segment straight to 100% at 380-400 ms."
  },
  {
   "name": "Zeigarnik (memory) is weak; Ovsiankina (resuming) is robust: design for resuming, not for nagging",
   "evidence": "Ghibellini & Meier 2025 meta-analysis (Humanities & Social Sciences Communications, doi 10.1057/s41599-025-05000-w; seen through the search abstract only, figures unverified): no general memory advantage for unfinished tasks, but a general tendency to resume interrupted tasks (~67% resumption reported second-hand). Masicampo & Baumeister 2011 (JPSP, PubMed abstract): making a specific plan removes the intrusive thoughts unfinished goals cause.",
   "apply_to_kith": "BorradorAlta already saves the draft. When the app is reopened mid-onboarding, open on the same step with the bar already showing their progress and a one-line header 'Seguimos donde lo dejaste' (shown for 2 s, then fading). Do not use push reminders to finish onboarding during the demo. After sending, close the open loop with a concrete plan ('Te escribimos el lunes con tu café de esta semana') rather than an open 'te avisaremos'. A specific plan gives the calm finish the end of a peak-end sequence needs."
  },
  {
   "name": "Duration-matched indicators for the 'Kith te está investigando' phase",
   "evidence": "NN/g 2014 (opened): no indicator under 1 s; a looped animation for 2-10 s; percent-done or step count for 10 s or more; never static 'Loading…'; an animated indicator made people willing to wait about 3x longer (Univ. Nebraska-Lincoln study cited there). Apple HIG: switch from indeterminate to determinate as soon as the duration is known; on iOS, progress bars are always determinate.",
   "apply_to_kith": "After the letter is sent, the Dynamic Island/notch takes over: the envelope goes up into the island, and the island expands into a pill that shows 3-4 named steps instead of a spinner: 'Leyendo tu perfil en Nova' → 'Entendiendo qué buscas' → 'Cruzando con 2.400 perfiles' → 'Tenemos a alguien'. Each step lasts at least 0.9 s and at most 2.5 s, so in demo mode the total is about 4-6 s. Each step's check mark comes with .impact(.light). Show the real Nova fields as they arrive (puesto, empresa, 2 busca tags), so the tailor-made feel is earned and not faked. If the API takes over 10 s, show 'Unos segundos más' with the step count, never a frozen bar. Only show steps that really happen (in demo mode they are pre-computed, which is fine, but never invent fields)."
  }
 ],
 "do": [
  "ProgresoFino: 6 segments with flex weights [1,1.2,1.2,1.2,1,1.4] and 5 pt spacing. The track is white at 0.22 opacity, 5 pt high; the active segment grows to 7 pt (scaleY 1.4) and the others stay 5 pt. Fill is white. Place it 8 pt under the safe area, inset Theme.margin, with the back chevron (44 pt touch target) on the left at the same height. This is large white chrome on #1193FF, so contrast is OK (non-text UI needs 3:1).",
  "Fill animation: .spring(response: 0.45, dampingFraction: 0.75) for width. When a segment completes, run a one-shot glow (white shadow radius 0→8→0 over 0.6 s, easeOut) and a 1.0 → 1.06 → 1.0 scale bump on that segment only. Under Reduce Motion, use a 0.2 s linear opacity/width change with no glow and no bump.",
  "Endowed segment 0 ('Hola') comes in already filled, with no animation on first render. A later fill is what pays off, so the pre-fill must not compete with it.",
  "Haptics, kept consistent: chip tap = .selection (Haptics.elegir); segment completes / auto-advance = .impact(.light, intensity 0.6) at the same frame the fill starts (not after); letter sent and final segment filled = .success, once; each investigation step check = .impact(.soft, 0.5); match revealed = .success plus the existing reveal peak. Never use .success before 100%.",
  "Auto-advance: single choice at 400 ms after the tap; multi-select at 1100 ms, resetting on each new tap, with a visible draining 2 pt line. No auto-advance while VoiceOver is running (UIAccessibility.isVoiceOverRunning): show a 'Siguiente' button instead.",
  "Swipe-right-to-go-back drains the current segment back (same spring) and uses .selection, never an error haptic. Going back must not lose answers.",
  "Accessibility: keep .accessibilityElement on the bar with label 'Progreso' and value 'Paso 3 de 6'. Post UIAccessibility announcement 'Paso 3 de 6' on advance only when VoiceOver is on.",
  "Spanish microcopy over the bar, caption-size bold white, only on the last two steps: 'Último paso' on regla→envío, and on the sending screen 'Enviando tu carta…' → 'Enviada'. Elsewhere the bar speaks for itself; no 'Paso X de Y' text clutter.",
  "When the letter is sent, the 6th segment fills, then the whole bar morphs (matchedGeometryEffect, 0.5 s spring) up into the Dynamic Island / top pill, which becomes the investigation progress. The progress object turns into the notch animation, so the 100% moment flows straight into the peak. On devices without a Dynamic Island, use a 126×37 pt capsule pinned to safeAreaInsets.top (or 12 pt on SE) as a fake island.",
  "Investigation steps show real data snippets from /api/yo or Nova (puesto · empresa, 2 busca tags) as they 'are read'. At the end: 'Listo. Tu café de esta semana ya está en camino' and an automatic hand-off to Hoy, with no extra button.",
  "Resume: if BorradorAlta exists, reopen on the saved step with segments pre-filled to that point and 'Seguimos donde lo dejaste' for 2 s.",
  "After the first proposal or coffee, start the next cycle with honest endowed progress in Esta semana (e.g. 'Tu disponibilidad ya está · falta elegir hueco'), to soften the post-reward reset."
 ],
 "avoid": [
  "Showing 5/5 (100%) on the letter screen before it is sent: that is the current main behaviour (segmentosLlenos counts the carta step), and it spends the completion peak too early.",
  "Adding segments after the user has seen the total (e.g. the conditional 'area' or the demo 'nombre' step getting their own segment): a moving goalpost is the slow-to-fast pattern that increased drop-off in the meta-analysis.",
  "Constant-speed or slow-to-fast pacing: heavy screens (free text, regla) should never come first.",
  "A pre-filled segment with no reason given ('20% done' out of nothing): fake progress is a dark pattern, and the field studies framed it as a real gift or earned step. Tie it to something real (Hola / profile imported).",
  "Spinners or a static 'Cargando…' for the investigation phase (over 2 s): use named, determinate steps. Never a bar that stalls near the end (the late stall is the most disliked behaviour; cited from Harrison et al. 2007 UIST second-hand only, not verified).",
  "Haptic spam: no impact on every frame of the fill, no .success on intermediate steps, no haptics paired with Reduce Motion fades that come without user action.",
  "Relying on Zeigarnik guilt (push notifications like 'Te falta 1 paso!' or badges) to force completion: the memory effect does not replicate, and it reads as nagging. Use resume and concrete plans instead.",
  "Small regular-weight white text on #1193FF for progress labels (3.2:1): use bold caption or larger, or put the label on a glass chip.",
  "A 'Paso 3 de 6' text label plus a bar plus dots all together: one indicator is enough."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "The Dynamic Island is a black stage, not a sprite. Treat it as a container that grows, swallows and releases content.",
   "evidence": "HIG Live Activities (opened via developer.apple.com/tutorials/data/design/human-interface-guidelines/live-activities.json): the expanded presentation is 'an enlarged version of the compact', and island presentations use 'a black opaque background'. Expanded sizes: 371x84-160 pt on a 393 pt wide screen and 408x84-160 on 430, which leaves 11 pt on each side. Compact height is 36.67 pt.",
   "apply_to_kith": "Make the island grow to receive or release the envelope instead of only scaling up 1.3x. For the expanded 'investigating you' state, use width = screen width - 22 and height 84 pt (up to 120 if there are two lines). The background stays pure black (Color.black, the one allowed exception to Theme tokens; add Theme.isla = .black so views hold no raw color). Content inside uses white, with margins concentric to the pill: inner radius = outer radius - padding (14 pt padding, as in the HIG Lock Screen margin)."
  },
  {
   "name": "Content leaves from inside the black, never from a flat line under it. That fixes the gap.",
   "evidence": "Code on origin/main, WelcomeView.capaSobre: the mask starts at islaAbajo = islaY + 37*1.3 + 2. The envelope is 290 pt wide but the scaled pill is only 164 pt wide, so the envelope's outer corners appear in mid-air, on a straight line 2 pt below a rounded pill. That is the visible gap the founder sees. The react-native-SwiftScrollAnim demo (opened) avoids it by fusing two black rounded rects with a metaball filter (blur 10 + alpha threshold).",
   "apply_to_kith": "Put the mask edge at the island's vertical center (islaY + 18.3), not its bottom, and draw the island layer above the envelope, so the envelope is born under black. Before the envelope moves, widen the island to at least the envelope's starting width: island width 126 -> 180, height 37 -> 44; envelope starts at scale 0.6 (290*0.6 = 174 < 180), anchored at the top. Optional brand touch matching the 'Se funden' metaball logo: draw the island plus the envelope's top edge in a Canvas with .blur(radius: 8) and .alphaThreshold(min: 0.5) for the first 300 ms, so the envelope peels off like a drop. That code was found in community gists only and not compiled: verify it."
  },
  {
   "name": "Align by overscan, not by pixel-perfect magic numbers",
   "evidence": "Apple DTS in forum thread 802758 (opened): there is no first-party API to detect a notch or Dynamic Island; lay out from safe-area insets at runtime. ericlewis gist (opened) hardcodes the island at 126 x 36.9 with top about 10.95 pt on a 59 pt inset device. useyourloaf iPhone 17 sizes, read through search summaries (the page itself timed out): top inset 62 on 17/17 Pro/Pro Max, 68 on iPhone Air, 59 on 16/16 Plus.",
   "apply_to_kith": "Keep islaY = safeTop - 48 (59 -> 11, 62 -> 14; Air 68 -> 20 is UNVERIFIED, check on device). Draw the fake pill 2 pt larger on every side: frame 130 x 41 at y = islaY - 2, centered at midX. Black over a black hardware cutout is invisible, so a 1-2 pt error never shows as a blue sliver. Read safeAreaInsets once, from the root GeometryReader outside .ignoresSafeArea (WelcomeView already does this). Freeze the value in @State at the first non-zero reading so it doesn't jump mid-animation. Put the island overlay at the app root (KithApp/RootView) with .ignoresSafeArea() and zIndex on top, so Welcome, Envio and the first reveal share one island view and NavigationStack never clips it."
  },
  {
   "name": "Three device classes, three choreographies. Never draw a fake island on phones without one.",
   "evidence": "Code on origin/main: islaY = max(8, arriba - 48). On notch phones (inset 44-50) this gives 8, and on the SE (inset 20) it also gives 8. Both draw a floating black pill under the status bar that doesn't match any hardware. The app is portrait-only (project.yml UISupportedInterfaceOrientations: Portrait), so classifying by top inset is safe.",
   "apply_to_kith": "enum Escenario { case isla (safeTop >= 59), notch (44 <= safeTop < 59), plano (< 44) }. With .isla, run the full island choreography. With .notch and .plano, draw no black shape: the envelope drops in from above the screen edge (start y = -alto, no mask) with the same spring, and 'investigating' becomes a kithGlass capsule under the status bar (y = safeTop + 8, width = screen - 32, height 56). With Reduce Motion, use no island on any device and a 200 ms opacity fade."
  },
  {
   "name": "Island moments are the peaks. Keep them short (under 2 s per transition) and rare.",
   "evidence": "HIG Live Activities (opened): Live Activity animations have 'a maximum duration of two seconds'. HIG also says 'Don't add elements to your app that draw attention to the Dynamic Island'. Kith deliberately breaks this, so the exception must be brief and meaningful. Current welcome on origin/main: 250+380+1200+820+500+450 ms, about 3.6 s before the button appears. Envio keeps an indefinite repeatForever pulse in the island for up to about 13 s.",
   "apply_to_kith": "Limit island use to exactly three moments: (1) the welcome envelope comes out, (2) the letter is swallowed and Kith investigates you, (3) the first proposal drops out of the island (the reveal, the peak-end). No island elsewhere: tab bar, lists and so on. Welcome is interactive by 1.3 s and fully settled by 1.8 s, and a tap anywhere skips to the final state. Replace the indefinite pulse with the expanded 'investigating' island, which shows real progress steps."
  },
  {
   "name": "Springs: duration first, small bounce; gulp and release are the only bouncy beats",
   "evidence": "WWDC23 'Animate with springs' (session 10158, opened): pick the duration, then the bounce. 0 is versatile, about 0.15 is brisk, about 0.3 is noticeably bouncy, above 0.4 is exaggerated. Springs keep their velocity when retargeted, and the completion handler fires on the perceptual duration.",
   "apply_to_kith": "Island widening: .spring(duration: 0.4, bounce: 0.2). Envelope descent: .spring(duration: 0.7, bounce: 0.15). Island snapping back after release: .spring(duration: 0.35, bounce: 0.35). Envelope rising to the island: .spring(duration: 0.5, bounce: 0.1). Island 'gulp': grows to 1.15x with .spring(duration: 0.25, bounce: 0.4), then back with .spring(duration: 0.3, bounce: 0.25). Expand to the investigating state: .spring(duration: 0.55, bounce: 0.18). Collapse on result: .spring(duration: 0.45, bounce: 0.25). Chain steps with withAnimation(_:completionCriteria:.logicallyComplete){} completion instead of Task.sleep, so interruptions retarget cleanly. Replace the easeInOut(1.1/1.65) curves currently used in WelcomeView."
  },
  {
   "name": "Each haptic is tied to a visible contact moment",
   "evidence": "Theme/Haptics.swift on origin/main already defines golpeSuave/golpeMedio/sello/confirmar and Core Haptics patterns (imprimir, contar). The earlier research summary: .selection for a chip, light impact on advance, .success only at 100% and at the reveal.",
   "apply_to_kith": "Welcome: golpeSuave when the island starts widening, PatronAnillos.imprimir(duracion: 0.5) while the envelope is under black, golpeMedio when it detaches and the island snaps back. Send: Haptics.sello on the gulp, which is the strongest beat of onboarding. .selection on each investigation step change. .success only when proposals arrive and the island releases the first proposal. Don't fire two haptics less than 120 ms apart: the current Envio fires g3 and g2 on the same frame."
  }
 ],
 "do": [
  "WELCOME (island phones), exact timeline. t=0: root island overlay present, 130x41 at y = islaY-2, identical to the hardware so it's invisible; status bar hidden with .statusBarHidden(true) during the welcome so the island stands alone (UNVERIFIED that the top inset stays fixed on island devices when the status bar is hidden: freeze the inset first). t=120 ms: island widens 126->180 wide and 37->44 tall, .spring(0.4, 0.2), golpeSuave. t=380 ms: envelope appears under the black, scale 0.6, anchor top, mask edge at the island center; descends to its slot with .spring(0.7, 0.15) while scaling to 1, imprimir(0.5). t=750 ms: island returns to 126x37 with .spring(0.35, 0.35), golpeMedio. t=900 ms: headline and button enter with a 60 ms stagger; button enabled at 1.3 s. Tap anywhere skips straight to the final state.",
  "SEND (replaces 'Abre tu carta / toca el sello'). The answers fold into the letter: 3 folds of .spring(0.18, 0.1), golpeSuave each. The envelope closes itself with no tap. The island widens first (to 1.1x the envelope's shrunken width) so the envelope always fits. The envelope rises with .spring(0.5, 0.1) and shrinks to scale 0.5, then slides under the black with the mask at the island center. Gulp at 1.15x with Haptics.sello. Total under 2.2 s.",
  "INVESTIGATE (the tailor-made moment) as an expanded island: width = screen - 22, height 84, corner radius 32 (UNVERIFIED, tune by eye to sit concentric with the screen corner), 14 pt inner padding. Leading: the KithArtwork(.drop) mark in white at 24 pt. Trailing: a small counter driven by the real server value (candidatos). Body line rotates every 1.1 s with .contentTransition(.opacity)/.push and .selection haptic: 'Leyendo tu perfil en Nova' -> 'Lo que buscas, lo que ofreces' -> 'Cruzando {n} personas' -> 'Esta semana, alguien encaja'. Show it for at least 2.4 s even if /api/propuestas is faster. If the call is slower, loop the last two lines with no fake percentages. If it errors, collapse the island and show the retry inline. Keep each line under 28 characters so it fits on SE-width fallbacks.",
  "REVEAL: when proposals arrive, the island collapses to 126x37 (.spring(0.45, 0.25)), then the first proposal card drops out of it using the same descent spring as the welcome (.spring(0.7, 0.15)) onto the blue FondoKith, with .success haptic. Welcome and reveal then mirror each other (envelope out, letter in, proposal out), which is a clean peak-end arc.",
  "Single root component IslaKith (in Views/Components or Theme) with a state enum .reposo/.abierta(ancho, alto)/.trago/.investigando(texto, cuenta)/.oculta. It owns geometry (islaY, overscan, Escenario) and accessibility (accessibilityHidden(true) on the shape; VoiceOver announces the investigation lines through AccessibilityNotification.Announcement). Views only set the state.",
  "Notch/SE fallback: same timeline and springs, but the envelope enters from above the top edge and the investigation shows in a kithGlass capsule at safeTop + 8. Test on iPhone SE (3rd gen), 13 mini, 15, 16 Pro and 16 Pro Max simulators plus one real island device. Take a screenshot at t=0 and check that no blue shows around the island.",
  "Live demo: QuickTime/AirPlay mirroring does not show the hardware cutout, so the audience sees only the fake pill. Keep it a true Capsule with continuous corners and exactly the hardware size at rest, so mirrored video looks intentional.",
  "Reduce Motion: no island shape at all, a 200 ms opacity fade for the envelope and cards, and investigation lines as plain text on the blue that swap with opacity. VoiceOver: no auto-skip; the investigation waits for the result and announces each line once.",
  "Post-hackathon (not tomorrow: it needs a Widget Extension target, and project.yml has only Kith and KithTests): a real ActivityKit Live Activity 'Buscando tu café' while matching runs and on meetup day. Compact: drop mark + 'Jue 10:00'. Expanded: place and time. That puts the same island language outside the app."
 ],
 "avoid": [
  "The 2 pt flat mask line under a 1.3x pill, with the 290 pt envelope wider than the pill: this is the source of the 'gap'.",
  "max(8, safeTop - 48): it draws a fake floating pill on notch phones and the SE. Branch on Escenario instead.",
  "Indefinite repeatForever pulsing in the island while waiting (up to about 13 s): it draws attention to the island with no information, against HIG. Use the expanded investigating state with real steps.",
  "easeInOut curves of 1.1-1.65 s for the envelope, and Task.sleep chains that can't be interrupted. Use springs with completion criteria and tap-to-skip.",
  "Single island transitions longer than 2 s, or more than three island moments in the app (HIG cap is 2 s for Live Activity animations).",
  "A fake island exactly 126x37 with no overscan: any 1 pt misalignment shows as a blue sliver on the bright Nova background.",
  "Fake progress percentages or invented numbers in the investigating state. Use only server values (candidatos) and descriptive steps (ethical, no dark patterns).",
  "Firing sello and golpeMedio on the same frame, and haptics with no visible contact.",
  "Raw hex or Color.black scattered across views: add Theme.isla once.",
  "Relying on the unverified numbers (iPhone Air island at y = 20, expanded corner radius, status-bar-hidden inset behaviour) without one on-device check."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Being chosen only feels good when the choice is selective",
   "evidence": "Eastwick, Finkel, Mochon & Ariely 2007, Psychological Science (opened: https://sciencedaily.com/releases/2007/02/070206132059.htm). In speed dating, people reciprocated desire only when the other person wanted them more than their other options. People who wanted everyone were rejected ('the unselective flavor is going to fail, and fast'). A 2010 follow-up found uncertainty also raises attraction, so this is a single-sample result.",
   "apply_to_kith": "Esta semana shows ONE hero person, never a count of options. Headline: 'Esta semana, una persona.' with a subtitle naming the concrete reason: 'Elegida por lo que buscas: {busca}.' Remove the '\\(actual + 1) de \\(baraja.count)' counter from the first view. Show other proposals only after the first one is accepted or passed, as a small glass chip 'Hay otra opción' and never as a deck count. Never show copy like 'X personas encajan contigo'."
  },
  {
   "name": "Mutuality is the peak: reveal it at the same moment for both people and only when both said yes (double opt-in)",
   "evidence": "Fred Wilson, 'The Double Opt-In Introduction', AVC 2009 (opened: https://avc.com/2009/11/the-double-optin-introduction/). Ask each person to opt in before connecting them, because a refusal after the fact is awkward and costly. Combined with the peak-end rule from earlier research.",
   "apply_to_kith": "MatchView is the emotional peak. Replace the RadialGradient-to-Theme.background backdrop (it renders black) with FondoKith(fondo: .match). Replace the two stroked circles (accent + accentAlt) with the fused KithArtwork(.symbol) metaball in one ink. Sequence: 0 ms the two halves sit 170 pt apart. 0-180 ms anticipation: they pull 8 pt further apart and scale to 0.96 (.easeOut 0.18 s) with .impact(weight: .light, intensity: 0.5). 180-800 ms fuse: .spring(duration: 0.62, bounce: 0.38). At contact (~620 ms) fire .success from a separate @State that is set with a 620 ms delay. Today sensoryFeedback fires on `juntos`, which flips before the visual contact. 700 ms headline in, .smooth(duration: 0.45). Then a stagger of 80 ms per line. CTA appears at 1100 ms or later so no button competes with the peak. Copy: headline 'Os habéis elegido.' (replaces '¡Os queréis conocer los dos!'), body '{rol} también ha dicho que sí. Al juntar los iPhone sabréis quiénes sois.' With Reduce Motion: a 200 ms crossfade, haptic still fires once. VoiceOver: post an announcement 'Os habéis elegido' when the screen appears."
  },
  {
   "name": "Reciprocity must look balanced: both directions get equal visual weight",
   "evidence": "Reciprocal liking (dyadic reciprocity) from Eastwick et al. 2007 above. Hinge says its 2025 recommender predicts 'mutual compatibility' (search summary of hinge.co, not opened).",
   "apply_to_kith": "On ProposalCard, 'Te aporta' and 'Le aportas' use the same font (.headline label + .body semibold value, white on blue), the same size, side by side or stacked with identical spacing (12 pt). Put the warm hook first in the hero: 'Puedes ayudarle con {leAportas}.' then 'Y te puede ayudar con {teAporta}.' Being needed is the 'chosen' feeling. Move the exact percentages (EncajeRing %) behind 'Por qué'. The front shows the qualitative 'Ganáis los dos', because numbers turn a person into a score."
  },
  {
   "name": "Close the liking gap with mutual-only disclosure of positive feedback",
   "evidence": "Boothby, Cooney, Sandstrom & Clark 2018, Psychological Science (opened: https://news.yale.edu/2018/09/04/first-meeting-people-you-more-you-think). After a first conversation, people consistently underestimate how much the other person liked them. This held across 5 studies, for men and women alike, and lasted for months. It discourages follow-up. Hinge We Met asks a few days after the date whether you met and want to meet again, and keeps the answer private (opened: https://techcrunch.com/2018/10/16/hinge-is-first-dating-app-to-actually-measure-real-world-success). The Hinge help-center page itself returned 403, so it is unverified.",
   "apply_to_kith": "RatingView stays private. Add the rule: if BOTH answer 'Sí', both get a moment 'A los dos os sirvió.' with .success haptic and the fused logo pulse (scale 1.0→1.08→1.0, .spring(duration: 0.4, bounce: 0.5)). If either says No, nobody learns anything. Copy under the question: 'Es privado. Solo si los dos decís que sí, os lo contamos a ambos.' Show the rating sheet on a FondoKith background, not Theme.background. The buttons are two large glass chips 'Sí, mucho' / 'No tanto'. One tap closes the sheet after 400 ms. This needs a server flag, so in demo mode simulate it as mutual. Ask the question at most once, 1-3 days after the tap, never right at reveal time."
  },
  {
   "name": "People underestimate how good a thank-you feels: make it one tap",
   "evidence": "Kumar & Epley 2018, Psychological Science, 'Undervaluing Gratitude' (search summaries of pubmed 29949445 and psychologicalscience.org, not opened). Writers of gratitude letters underestimated how surprised and happy recipients would be and overestimated how awkward it would feel. Recipients responded to the warmth, not the eloquence.",
   "apply_to_kith": "After 'Guardar en mi red' on RevealView, offer one optional glass chip 'Dar las gracias' that sends a prefilled, specific line: 'Gracias por lo de {teAporta}. Me ha servido.' (editable, max 140 characters). Hint text: 'Le alegrará más de lo que crees.' The recipient sees it as a Dynamic Island-style pill sliding from the island: 'Laura te da las gracias', 1.8 s, then it collapses. Haptics: sender .impact(weight: .light), recipient .success. Show no counter of thanks received anywhere."
  },
  {
   "name": "Status without vanity metrics: stories, not counts",
   "evidence": "Wallace & Buil 2021, Personality and Individual Differences (search summary of unizar repository, not opened). Receiving more likes reduced loneliness but raised negative affect, especially when the likes were visible to others. Instagram's hide-likes tests showed no clear wellbeing change and split users, so it became an opt-in (search summaries of TechCrunch 2021 / Reuters, not opened). The evidence is mixed, so the lesson is to avoid public comparative numbers, not all feedback.",
   "apply_to_kith": "In NetworkView ('Tus kith'), replace the section header '\\(conexiones.count) personas' with no header, or 'Gente que has conocido en persona'. Each row is an origin story: avatar + name + 'Café en {donde} · {día}' + one line of what they helped with. No ranking, no sort by score, no public totals. The only number allowed is private, in Yo: 'Este mes has ayudado a 2 personas.' This is prosocial, see the next principle. Replace the 'Valorar' bordered button with a subtle glass chip '¿Os sirvió?'. Never show the other side 'pasada', 'caducada' or 'visto'."
  },
  {
   "name": "Helping others is its own reward: make the giver's impact visible to the giver",
   "evidence": "Dunn, Aknin & Norton 2008, Science 319:1687 (search summary of Stanford GSB/NPR, not opened). Spending even $5 on someone else raised happiness more than spending it on yourself. The share given mattered, not the amount. The data are self-reported and partly correlational.",
   "apply_to_kith": "When a person Kith matched you with (or someone you introduced) reports 'me sirvió', the giver gets a quiet closure card on Hoy: 'Ayudaste a {nombre} con {leAportas}.' It sits on glass over FondoKith(.red), appears with .smooth(0.45), uses .impact(weight: .light) and needs no CTA. This is the 'end' of the peak-end loop and reinforces the 'help and be helped' identity without a leaderboard."
  },
  {
   "name": "Introductions: double opt-in, and the introducer gets the credit",
   "evidence": "Wilson 2009 (opened, above). Rajkumar et al. 2022, Science, 'A Causal Test of the Strength of Weak Ties' (search summary of pubmed 36107999 / MIT IDE, not opened). A randomized test on 20M LinkedIn users found moderately weak ties produced the most job mobility, an inverted U.",
   "apply_to_kith": "Presentaciones flow: 1) You pick two kith, which takes 2 taps. 2) Kith writes the reason from both profiles ('Ana busca {x}; Pablo ofrece {x}'). 3) Each person gets a private ask: 'Te presento a alguien de la red de {tuNombre}. Te puede ayudar con {x}.' with buttons 'Me interesa' / 'Ahora no'. 4) Only when both say 'Me interesa' are they connected. A no is never shown to anyone, and the introducer only sees 'Pendiente' until both accept. 5) The introducer gets 'Ana y Pablo han quedado gracias a ti.' with .success. Framing copy on the entry point: 'Las mejores oportunidades llegan por gente que conoces poco.' Suggest pairs of people from your second circle (met once), not close contacts."
  },
  {
   "name": "Reveal: the face is the payoff, followed by a clear ending",
   "evidence": "Peak-end rule and dopamine prediction error from the earlier research summary. Boothby 2018 on first-meeting anxiety (opened, above).",
   "apply_to_kith": "RevealView: put it on FondoKith(.match), not the default background. Remove the white .kithCard and the Theme.surface InfoTiles and use glass chips with white text. Avatar: blur 24→0 and scale 0.6→1 with .spring(duration: 0.9, bounce: 0.25). Fire .success when the blur reaches 0 (~700 ms), not onAppear. The name appears 250 ms after the face is sharp. Then 'Empieza por aquí: «{pregunta}»' as large white semibold text on blue, with no card. End: tapping 'Guardar en mi red' flies the avatar (matchedGeometryEffect, .spring(duration: 0.5, bounce: 0.2)) into the Kith tab item. The tab icon bumps 1.0→1.18→1.0 (.spring(duration: 0.35, bounce: 0.5)) with .impact(weight: .light). A closing line holds for 1.2 s: '{nombre} ya es de tus kith.'"
  }
 ],
 "do": [
  "Show one chosen person per week, with a concrete reason that names your own answers ('por lo que buscas: {busca}')",
  "Reveal mutual interest only when both said yes, at the same moment for both, as the main peak with .success timed to the visual contact (~620 ms), not to onAppear",
  "Lead the proposal with what you can give ('Puedes ayudarle con…'), then what you get, with equal visual weight",
  "Use FondoKith(.match) for MatchView and RevealView, and FondoKith for RatingView and the sheets. MatchView's RadialGradient-to-Theme.background and the .presentationBackground(Theme.background / Theme.surface) sheets are the dark screens to fix",
  "Use the single-ink fused KithArtwork(.symbol) for the match animation instead of the accent and accentAlt circles",
  "Make positive feedback mutual-only: 'A los dos os sirvió' only when both say Sí",
  "Offer a one-tap specific thank-you after the reveal ('Gracias por lo de {teAporta}')",
  "Give the giver and the introducer private closure ('Ayudaste a…', 'Han quedado gracias a ti')",
  "Use double opt-in for presentaciones. The introducer sees only 'Pendiente' or 'Han dicho que sí'",
  "Show origin stories in Tus kith ('Café en {donde} · {día}') instead of counts",
  "Delay every CTA on peak screens until the peak lands (≥1.1 s on match). Reduce Motion: 200 ms crossfades, keep one haptic",
  "Post a VoiceOver announcement at each peak ('Os habéis elegido', '{nombre} ya es de tus kith')"
 ],
 "avoid": [
  "Deck counters or option counts ('2 de 5', 'X personas encajan contigo'), which signal unselective choice",
  "Teasers like 'Alguien quiere conocerte' before mutual consent. They create anxiety and are a dark pattern",
  "Showing anyone a rejection, a 'pasada', 'caducada', 'visto' or an unanswered intro",
  "Public counts of connections, thanks or ratings, leaderboards, sorting people by % fit",
  "Exact fit percentages on the front of the card. Keep them behind 'Por qué'",
  "Firing .success before the visual payoff (the current sensoryFeedback on `juntos` fires before contact), or more than one .success per peak",
  "Buttons visible during the fuse or reveal animation, and 'Luego' styled as an equal choice to the main CTA on the match screen",
  "White .kithCard / Theme.surface tiles on peak screens. Use glass on blue",
  "Streaks, guilt copy ('No pierdas tu racha') or notifications that are not about a real mutual event",
  "Asking for the rating right at reveal time. Ask once, 1-3 days later, as Hinge We Met does"
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Voz fija, tono que cambia con el momento",
   "evidence": "Mailchimp Voice & Tone (styleguide.mailchimp.com/voice-and-tone, abierto): 'Our voice doesn't change much from day to day, but our tone changes all the time'; 'It's always more important to be clear than entertaining'; 'Forced humor can be worse than none at all.' Duolingo dice lo mismo (design.duolingo.com/writing/tone, visto solo como fragmento de búsqueda; ahora redirige): reserva las exclamaciones para los momentos de celebración.",
   "apply_to_kith": "Voz de Kith: un amigo bien conectado que te presenta a gente. Tutea, es cálido, breve y concreto, y nunca hace chistes forzados. Una escala de tono para tres momentos. Neutro y calmado mientras rellenas el perfil, sin exclamaciones. Expectante mientras se envía o se busca, con gerundio y puntos suspensivos ('Buscando…'). Eufórico solo en dos picos: cuando os elegís los dos y cuando os revelan al juntar los iPhone. Solo ahí lleva ¡! y Haptics.success. Ninguna otra pantalla lleva exclamaciones. Así se conserva el error de predicción de dopamina: si todo celebra, nada celebra."
  },
  {
   "name": "El botón dice exactamente lo que pasa, en dos o tres palabras",
   "evidence": "El patrón de botones de VTEX (uxwriting.vtex.com/docs/text-patterns/buttons, abierto) dice 'Prefer imperative verbs', 'The verb ... must reflect the exact action', 'Avoid using more than 3 words', 'No punctuation', y pone el ejemplo 'avoid CONFIRM, use PUBLISH'. NN/g, 3 I's of microcopy (abierto): las etiquetas de interacción tienen que decir qué pasa al pulsarlas, y las llamadas a la acción tienen que reducir la incertidumbre ofreciendo 'an easy next step forward'. Cabify (tech.cabify.com, abierto): si cambias el verbo de la llamada a la acción, usa el mismo verbo en la confirmación y en las notificaciones.",
   "apply_to_kith": "Usa imperativo de tú con un verbo concreto y como mucho tres palabras, sin punto final. Prohibidos en botones principales: 'Aceptar', 'Confirmar', 'Continuar', 'Siguiente', 'OK'. Cada verbo se repite a lo largo del flujo. Si el botón dice 'Quiero conocerte', la confirmación dice 'Le has dicho que sí'. Si dice 'Enviar mi carta', el estado dice 'Enviando…' y luego 'Enviada'. Infinitivo solo para lo que se comporta como un letrero del sistema: 'Cerrar sesión', 'Añadir al Calendario', 'Cancelar'. Es la convención de iOS en español, que observé pero no verifiqué con una fuente. La RAE prefiere el imperativo para órdenes y admite el infinitivo en letreros: rae.es/consultas/infinitivo-por-imperativo devolvió 403, así que lo cito a partir del fragmento de búsqueda."
  },
  {
   "name": "El español ocupa más: escribe más corto de lo que cabe",
   "evidence": "W3C, 'Text size in translation' (fragmento de búsqueda; reproduce la tabla de IBM): las cadenas de hasta 10 caracteres crecen entre un 200 y un 300 % al traducirse a idiomas europeos. Un estudio citado en los mismos resultados da un 20,3 % más de longitud al pasar del inglés al francés o al español (dato de una sola fuente, sin verificar).",
   "apply_to_kith": "Kith ya se escribe en español, así que la presión es de maquetación: Allo en display más Dynamic Type. Límites duros: título de pantalla de 28 caracteres como máximo, 2 líneas. Botón de 18 caracteres como máximo. Chip de 22 caracteres como máximo, para que quepan dos por fila en un SE de 375 pt. Texto del notch o de la Dynamic Island de 24 caracteres como máximo, para que no se trunque en la isla compacta. Línea de ayuda de 70 caracteres como máximo, una sola frase. Comprueba cada texto con accessibility XL antes de darlo por bueno."
  },
  {
   "name": "Un texto cálido reduce el abandono; sus efectos dependen del idioma, así que no te fíes a ciegas",
   "evidence": "Duolingo, copy-testing-experiments (abierto): en español, cambiar 'Do you want to end this session?' por 'Don't give up! Do you really want to end this session?' redujo las salidas y aumentó el tiempo de aprendizaje (no dan cifras). En alemán, enmarcar el permiso de notificaciones como algo 'proven to foster learning success' subió la aceptación un 8 %, pero 'running the same test in Spanish had no significant impact.' En chino, las etiquetas concretas ('No heart loss on errors' en vez de 'Unlimited Hearts') aumentaron las pruebas gratuitas.",
   "apply_to_kith": "Las etiquetas concretas ganan a las abstractas. Di 'Un café de una hora esta semana', no 'Match'. Di 'Tú le aportas: research con usuarios', no 'Encaje 87 %'. Para el permiso de notificaciones en español no argumentes con datos. Pídelo justo después del valor, con un beneficio personal y específico: 'Te aviso cuando diga que sí'. Lo cálido sirve para frenar la salida, nunca para culpabilizar. Nada de confirmshaming tipo 'No, prefiero seguir solo'."
  },
  {
   "name": "Jerarquía en pirámide invertida y estados con gerundio",
   "evidence": "Cabify (abierto): lo más importante va en el título, el detalle en la descripción y lo secundario en una nota. Sus estados usan gerundio: 'Confirming… Preparing your ride', 'Searching… Finding drivers near you'. También desaconsejan 'successfully'; la guía SAP Fiori (fragmento de búsqueda) dice que el éxito ya va implícito y propone toasts de unos 3 s.",
   "apply_to_kith": "Cada pantalla tiene una idea en el título, una frase de apoyo y como mucho una nota. Los estados de espera usan gerundio más un objeto concreto, y van rotando: es la investigación tailor-made. Los textos de éxito nunca dicen 'correctamente' ni 'con éxito'. Basta con 'Enviada', 'Guardado en tu red' o 'Hecho'. En la Dynamic Island, los toasts de éxito duran 2,5 s; los de error se quedan hasta que actúes."
  }
 ],
 "do": [
  "SISTEMA DE VERBOS (úsalos igual en todo el flujo): Enviar → Enviando… → Enviada. Quiero conocerte → Le has dicho que sí → ¡Os queréis conocer los dos! Proponer sitio y hora → Propuesto → Confirmada. He llegado → Esperando a que llegue → Estáis cara a cara. Guardar en mi red → Guardado.",
  "ARRANQUE (Welcome, sin 'by Nova'): titular 'Un café. Una persona. Esta semana.' Subtítulo: 'Te presento a quien puede ayudarte y a quien puedes ayudar tú.' Botón principal: 'Empezar'. Enlace secundario en texto: 'Ya tengo cuenta'. Si hay token en el Keychain y /api/yo trae busca, en vez del onboarding: 'Hola de nuevo, {nombre}' + botón 'Entrar' + enlace 'No soy yo'.",
  "ONBOARDING (un toque por pantalla, chips con avance automático): preguntas en segunda persona, máximo 6 palabras, sin dos puntos. P1 '¿Qué buscas ahora?', P2 '¿Qué puedes ofrecer?', P3 '¿Tu regla para quedar?' (chips: 'Por la mañana', 'Cerca del trabajo', 'Sin pitch de ventas'…), P4 '¿Cuándo te viene bien?'. Debajo de la pregunta, una línea de ayuda de 60 caracteres como máximo y en semibold, porque el texto pequeño blanco sobre #1193FF no alcanza el 4.5:1. Ejemplo: 'Elige una. Luego lo afinas.' Botón solo en multiselección: 'Listo'. Avance automático a los 400 ms; con VoiceOver activo se muestra el botón 'Siguiente pregunta'.",
  "BARRA DE PROGRESO: sin texto 'Paso 2 de 4' visible. La barra lo comunica y el accessibilityValue dice 'Pregunta 2 de 4'. El primer segmento ya viene lleno nada más pulsar Empezar (endowed progress).",
  "LA CARTA SE COMPONE EN VIVO (efecto IKEA): cada respuesta aparece escrita en la carta en primera persona, a 0,25 s de la selección. Plantilla: 'Busco {busca}. Puedo ayudarte con {ofrece}. Mi regla: {regla}.' Firma: tu nombre de pila. Sin palabras de formulario ('Campo', 'Opcional', 'Introduce').",
  "ENVÍO (sin 'Abre tu carta' ni 'toca el sello'): al responder la última pregunta, el botón de la carta dice 'Enviar mi carta'. Al pulsar, el sobre se cierra y sube a la isla. Texto en la isla compacta: 'Enviando…'. Luego la isla expandida muestra 'Enviada' durante 1,2 s con Haptics impact medium al entrar el sobre. Nada de .success aquí: se reserva para el match.",
  "INVESTIGACIÓN TAILOR-MADE (pantalla de espera, cada línea 1,2–1,6 s, en gerundio y con dato real del perfil cuando lo haya): 'Leyendo tu trayectoria…' → 'Diseño de producto · 6 años' → 'Buscando quién necesita lo que ofreces…' → 'Mirando quién te aporta a ti…' → 'Cruzando agendas…' → 'Te tengo a alguien.' Solo nombra fuentes que de verdad consultas: si no lees LinkedIn, no digas LinkedIn (honestidad > teatro). Nova no aparece como marca; se dice 'tu perfil profesional'.",
  "ESTA SEMANA (propuestas): cabecera 'Esta semana' + subtítulo con número y escasez honesta: 'Una persona para ti' / 'Tres personas para ti'. Pista concreta en el sobre (curiosity gap), del tipo '{rol} · {sector}' + 'Te aporta: {1 cosa}'. Ejemplo: 'Research con usuarios'. Nunca nombre ni foto. Botones: 'Quiero conocerte' (principal) y 'Ahora no' (secundario, sin culpa). Evitar 'Rechazar' y 'Pasar'.",
  "TRAS ELEGIR: 'Le has dicho que sí. Te aviso cuando conteste.' Este es el momento de pedir notificaciones. Texto propio previo al diálogo del sistema: '¿Te aviso cuando diga que sí?' Botones: 'Avísame' / 'Ahora no'.",
  "PICOS (únicos con ¡! y .success): match '¡Os queréis conocer los dos!' + subtítulo 'Elegid sitio y hora'. Revelación al juntar iPhones: '¡Encantado, {nombre}!' o el nombre grande en solitario, con '{rol} · ahora en tu red' debajo. Final claro (peak-end): botón 'Ver en mi red' y línea de cierre 'Os sirvió el café: ya sois kith.'",
  "ESTADOS VACÍOS: explican por qué y dan el siguiente paso. Hoy: 'Ya está por esta semana. Nuevas el lunes.' Quedadas: 'Cuando os elijáis los dos, aparece aquí.' + botón 'Ver esta semana'. Red: 'Tu red empieza con el primer café.' Sin ilustración triste ni 'Ups'.",
  "ERRORES: sin culpa, con causa y salida. 'Sin conexión. Te enseño los datos de ejemplo.' 'No veo el otro iPhone. Acercaos un poco más.' Siempre con un botón de acción ('Reintentar', 'Usar demo').",
  "TAB BAR dividida: tabs 'Hoy', 'Quedadas', 'Red' y, separado, el botón de persona con el avatar/inicial y accessibilityLabel 'Tú'. Etiquetas de una palabra; evitar 'Kith' como nombre de pestaña porque choca con la marca (usar 'Red' o 'Tus kith').",
  "ACCESIBILIDAD DEL TEXTO: todo texto de menos de 24 pt (o de 19 pt en bold) sobre azul va en semibold o bold, o dentro de un chip de vidrio oscuro. Los iconos-botón llevan accessibilityLabel con verbo ('Enviar mi carta', 'Cerrar'). En los chips seleccionados va el trait isSelected, sin escribir 'seleccionado' en el texto.",
  "Glosario fijo en un único sitio (p. ej. un enum Copy o Localizable.xcstrings): 'quedada' (no 'cita' ni 'reunión'), 'café' en el marketing, 'tu red' / 'tus kith', 'carta', 'sobre'. Una vez elegido un término, no se cambia."
 ],
 "avoid": [
  "'by Nova', 'Importado de Nova', 'Importaremos tu perfil profesional con Nova' y 'Perfil importado de Nova' en la UI: ahora están en WelcomeView.swift:48, ImportedProfileView.swift:15-16,71 e InterviewView.swift:397. Usa 'Tu perfil profesional' / 'Lo he leído de tu perfil profesional'.",
  "'Abre tu carta', 'Toca el sello' o cualquier paso que exija un toque sin decisión.",
  "Exclamaciones, emojis o 'correctamente' / 'con éxito' fuera de los dos picos (match y revelación).",
  "Botones genéricos: 'Aceptar', 'Confirmar', 'Continuar', 'Siguiente', 'OK'. Ahora hay un 'Aceptar' y un 'Confirmar' genéricos en la quedada: cámbialos por 'Me va bien' o 'Confirmar café'.",
  "Confirmshaming y culpa: 'No, prefiero seguir solo', 'No te rindas', contadores de urgencia falsos ('¡Solo quedan 2 h!'). La escasez de Kith es real (una por semana) y se dice tal cual.",
  "Jerga interna en pantalla: 'match', 'tirada', 'encaje mutuo 87 %', 'agente', 'propuestaId', 'U… o R…'. El porcentaje se cambia por lo que te aporta en palabras ('Te aporta: research con usuarios').",
  "Textos 'Paso X de Y' visibles cuando ya hay barra de progreso; dos puntos en las preguntas; frases de más de una línea en la ayuda.",
  "Mezclar el tú con el vosotros sin motivo. Usa el tú para la persona y el vosotros solo cuando la acción es de los dos ('Elegid sitio y hora', 'Acercad los iPhone').",
  "Afirmar que se lee LinkedIn o cualquier fuente que no se consulte de verdad durante la animación de investigación.",
  "Texto blanco pequeño en peso regular sobre #1193FF (3,2:1, no pasa WCAG AA para texto normal)."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Causality: every sound or haptic has one visible cause, fired on the frame of contact",
   "evidence": "WWDC19 session 810, Designing Audio-Haptic Experiences (developer.apple.com/videos/play/wwdc2019/810, opened): feedback must make its cause obvious, and when the visual lags the sound and haptic 'It's clearly broken'. HIG Playing haptics (developer.apple.com JSON of /design/human-interface-guidelines/playing-haptics, opened) asks for 'a clear, causal relationship between each haptic and the action that causes it'.",
   "apply_to_kith": "Fire the cue when the object lands, not on touch-down. Envelope: fire when it enters the Dynamic Island. Proposal card: fire when it settles. Reveal: fire when the two halves meet. In SwiftUI use withAnimation(.spring(response: 0.45, dampingFraction: 0.8), completionCriteria: .logicallyComplete) { ... } completion: { Feel.play(.llegada) }. logicallyComplete fires near the contact point, before the spring's tail. Do not schedule cues with asyncAfter guesses."
  },
  {
   "name": "Harmony: feel the way it looks and sounds (intensity and sharpness match the motion)",
   "evidence": "WWDC19 810: 'Things should feel the way they look, the way they sound.' A sharp transient pairs with a chime with a sharp attack, and a smooth sound pairs with a continuous haptic ramp. For Apple Pay, mimicking the sound waveform failed and 'Two simple taps actually did a better job.' WWDC21 10278 (opened): 'A small ball should feel small and sound small.' HIG: match the intensity and sharpness of a haptic to the animation it accompanies.",
   "apply_to_kith": "Kith's motion is soft paper and glass bubbles, so the haptics should be soft too: CHHapticEvent sharpness 0.2-0.4, never rigid or heavy. Paper and envelope moments use a soft continuous ramp plus one rounded transient. The only peak (meeting and reveal) gets two taps 90 ms apart, Apple Pay style. EventView's .impact(weight: .heavy) on shake is the most out-of-place cue today: change it to .impact(flexibility: .soft, intensity: 0.8)."
  },
  {
   "name": "Utility and silence: at most 3 sounds in the whole app, saved for the peak and the end",
   "evidence": "WWDC19 810: 'Use moderation. Don't add sound and haptics just because you can.' Also: imagine the feedback after '100 times' of use. Google Design 'Good Vibrations' (design.google/library/ux-sound-haptic-material-design, opened): the more often an interaction happens, the quieter its feedback should be, and silence is like negative space. Google Assistant earcon guidance (search result, not opened): keep earcons few and distinguishable because each one has to be learned.",
   "apply_to_kith": "Kith's sound kit has exactly three earcons: (1) 'sobre', sending the letter into the island; (2) 'llegada', this week's proposal appearing for the first time; (3) 'encuentro', tapping phones to reveal (the peak, per the peak-end rule). Chips, tabs, scrolling, progress, buttons and errors stay silent and use haptics or nothing. Each earcon has a different rhythm (Brewster: vary note count): sobre = noise swoosh + 1 tok, llegada = 1 note, encuentro = 2 rising notes."
  },
  {
   "name": "Sound is optional and respects the silent switch, other apps' audio and the system volume",
   "evidence": "HIG Playing audio (JSON opened): in silent mode people expect nonessential sounds, 'sound effects ... and other audible feedback', to be silenced. The Ambient category 'Responds to the silence switch. Mixes with other sounds.' The AVAudioSession.Category.ambient doc (opened) says the app must also work with sound off. HIG haptics: 'Make haptics optional.' AudioServicesPlaySystemSound doc (opened) says there is no programmatic volume control, so it cannot be kept quiet.",
   "apply_to_kith": "Use AVAudioPlayer with the session in .ambient (mixes with Spotify, silenced by the switch) and player.volume 0.35. Do not use AudioServicesPlaySystemSound, which has no volume control. Add two toggles in Yo (@AppStorage 'kith.sonidos' default true, 'kith.vibraciones' default true). Skip sounds when AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint is true. Every piece of information is also shown visually, so sound never carries meaning on its own."
  },
  {
   "name": "Anticipation then release (dopamine prediction error without a slot machine)",
   "evidence": "WWDC19 810: ramping a haptic up and cutting it off before the sound 'creates anticipation' and gives a clear action and reaction (Apple Watch alarm example). Google Guided Frame (Good Vibrations): 2, 3 and 4 taps of rising intensity signal progress.",
   "apply_to_kith": "Envelope sent through the island: a continuous haptic ramps from intensity 0.15 to 0.6 (sharpness 0.25) over the 380 ms the envelope rises toward the island, cuts off 40 ms before contact, then one transient (intensity 0.7, sharpness 0.35) plays with the 'tok' as the island swallows it. 'Investigating' (Nova reading your LinkedIn): one .selection per fact that appears, at most 4, no sound. This mirrors Guided Frame's rising progress, and the silence is followed by the payoff."
  },
  {
   "name": "Haptics must not disturb the microphone or VoiceOver",
   "evidence": "HIG Playing haptics: 'Ensure that haptic vibrations don't disrupt experiences involving device features like the camera, gyroscope, or microphone.'",
   "apply_to_kith": "While Voice.isListening is true in InterviewView, suppress all haptics and sounds, including .sensoryFeedback(.selection, trigger: seleccion) at InterviewView.swift:446. With VoiceOver on, keep haptics but delay earcons until after UIAccessibility.post(.announcement) (≈600 ms) so they do not cover speech."
  }
 ],
 "do": [
  "Create one central vocabulary in ios/Kith/Theme/Haptics.swift (or a new Theme/Sensorial.swift, since Haptics.swift does not exist today and the views call .sensoryFeedback directly): enum Feel { case elegir, avanzar, asentar, sobre, llegada, encuentro, error }, so the same event always gets the same cue (HIG consistency). Mapping: elegir = .selection; avanzar = .impact(weight: .light) at intensity 0.6; asentar (card or sheet settling) = .impact(flexibility: .soft, intensity: 0.7); sobre = custom CHHapticPattern + sound; llegada = .impact(flexibility: .soft, intensity: 0.9) + 1-note sound; encuentro = two transients 90 ms apart (intensity 0.8 then 1.0, sharpness 0.4) + 2-note sound, playing alongside the existing .success at EncounterFlowView.swift:71 or replacing it; error = .error with no sound.",
  "Reserve .success for 3 places only: last onboarding answer (100%), mutual match (MatchView juntos), reveal (EncounterFlowView). Change PropuestaKith.swift:71, which plays .success when you accept, to .impact(flexibility: .soft): accepting is an action, not the final outcome, and should not spend the 'success' meaning.",
  "Sound assets: 3 files, 44.1 kHz mono .caf, each under 30 KB, normalized to about -20 LUFS, generated in-house (no licenses): kith-sobre.caf (filtered paper swoosh 280 ms + low 'tok' sine about 180 Hz, 60 ms, soft attack 5 ms); kith-llegada.caf (one bell or marimba note at E5 ≈ 659 Hz, 8 ms attack, 450 ms exponential decay); kith-encuentro.caf (two notes C5 then G5, 90 ms apart to match the two haptic taps, total ≤ 700 ms). Nothing over 0.8 s; a hero sound on Google Pixel is under 1.5 s.",
  "Sound player: a @MainActor final class Sonidos with 3 AVAudioPlayer instances preloaded with prepareToPlay() at launch, volume 0.35. Before playing, check UserDefaults 'kith.sonidos', secondaryAudioShouldBeSilencedHint, !voice.isListening, and a 1.5 s cooldown per earcon. Call setCategory(.ambient) + setActive(true) once at app start.",
  "Fix ios/Kith/Services/Voice.swift:86: stopListening() leaves the session in .playback/.spokenAudio. After the interview, any Kith sound would ignore the silent switch, against HIG. Restore .ambient when leaving the interview (keep .playback only while the agent is speaking).",
  "Optionally implement the envelope as one CHHapticPattern with a CHHapticAudioResourceID (registerAudioResource) so haptic and sound share one timeline, as in WWDC21 10278. Fall back to .sensoryFeedback + AVAudioPlayer when !CHHapticEngine.capabilitiesForHardware().supportsHaptics (SE and simulator). Recreate the engine in resetHandler and stoppedHandler.",
  "Timeline for 'Enviar carta' (no tap on the seal). t=0 the last answer closes the letter: .impact light + the letter folds (spring response 0.35, damping 0.85). t=350 ms the envelope rises toward the island (spring response 0.42, damping 0.82) while the continuous haptic ramps 0.15→0.6. t≈730 ms the island swallows it: transient + 'tok' + island bounce scale 1.0→1.08→1.0 (spring response 0.3, damping 0.6). t≈1.1 s the island shows 'Carta enviada · Kith está leyéndote' with a soft bubble pulse. Investigation phase: silent, 1 selection haptic per fact (max 4, every 700-900 ms). Final result: .success, no sound (sound is kept for the first proposal).",
  "Reduce Motion: keep haptics and sound (they are not motion), but use the short version, a single transient with no 380 ms ramp, matching the 200 ms fade.",
  "Toggle copy in Yo › Ajustes: 'Sonidos': 'Pequeños sonidos al enviar tu carta y al conoceros. Respetan el modo silencio.' 'Vibraciones': 'Toques suaves al elegir y avanzar.' Both on by default.",
  "Live demo: unmute the switch and raise the volume before going on stage. With .ambient, silent mode will play no sound, so the demo must not depend on sound to be understood.",
  "Do the '100 times' test from WWDC19 before shipping: go through onboarding and Hoy 5 times in a row. Any cue that feels tiresome gets dropped a level (sound → haptic only → nothing)."
 ],
 "avoid": [
  "Sound on chips, tabs, buttons, scroll, pull-to-refresh, typing or the progress bar. High frequency means silence (Google Good Vibrations, WWDC19 utility).",
  "Using .playback or .soloAmbient for effects (they ignore the silent switch or cut the user's music). Do not use AudioServicesPlaySystemSound either (no volume control).",
  "Heavy or rigid haptics anywhere (EventView.swift:66 today uses .heavy). They clash with the soft paper-and-glass language.",
  ".success for anything that is not a real outcome (accepting, sending, saving). It wears out the peak of the reveal.",
  "Firing the cue on touch-down or with fixed delays out of sync with the spring. Visual-to-feedback latency 'breaks the illusion' (WWDC19).",
  "Long or looping haptics or sounds during 'Kith está investigando' or loaders. HIG: prefer short haptics for discrete events.",
  "Random sounds or reward 'jackpots' (slot-machine variable reward). Delight should come from how well the match fits, not from audiovisual randomness. No dark patterns.",
  "Haptics or sounds while the microphone is listening in the interview, and earcons over VoiceOver announcements.",
  "Using sound as the only channel of information (HIG audio: never communicate important information with sound alone).",
  "Adding a fourth earcon or a sound library. Each new sound is one more meaning the user has to learn (Google earcon guidance; search result only, not opened)."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Reduce Motion swaps movement for fades, never removes the feedback",
   "evidence": "Apple HIG Accessibility (opened via developer.apple.com/tutorials/data/design/human-interface-guidelines/accessibility.json): when Reduce Motion is on, 'reduce automatic and repetitive animations, including zooming, scaling, and peripheral motion... Tightening animation springs to reduce bounce... Replacing transitions in x-, y-, and z-axes with fades... Avoiding animating into and out of blurs.' WCAG 2.2 SC 2.3.3 (w3.org Understanding page, opened): opacity and colour changes do not count as motion, but sliding and scaling do. Per an erratum, blur changes now count as motion too.",
   "apply_to_kith": "Add one `Theme.Motion` namespace with a single place to choose an animation: `func anim(_ kind: MotionKind, reduce: Bool) -> Animation`. Normal values: `.tap` = .snappy(duration: 0.25), `.advance` = .spring(duration: 0.45, bounce: 0.15), `.card` = .spring(duration: 0.55, bounce: 0.15) (already used in ProposalsView), `.peak` = .spring(duration: 0.7, bounce: 0.28) for the reveal and the match. With reduce on, every kind becomes .easeInOut(duration: 0.2) with bounce 0. Transitions go through `Theme.Motion.transition(reduce:)`: `.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity)` normally, `.opacity` when reduced. Never animate `FondoKith.desenfoque` (keep the blur radius fixed; the founder's 'less blur' is a static value). Nothing important may exist only as motion: every animation is paired with copy and a haptic."
  },
  {
   "name": "Auto-advancing backgrounds and loops must be stoppable",
   "evidence": "HIG Accessibility: reduce 'automatic and repetitive animations'. HIG Motion (opened): 'Make motion optional... avoid using it as the only way to communicate important information'. WCAG 2.2.2 Pause, Stop, Hide, cited on the Understanding 2.2.1 page I opened.",
   "apply_to_kith": "FondoKith's Metal bubble shader runs in a TimelineView. Use `TimelineView(.animation(minimumInterval: 1/30, paused: reduceMotion || lowPower))`, or render one frozen frame or the existing image fallback when `accessibilityReduceMotion` or `ProcessInfo.processInfo.isLowPowerModeEnabled` is true. Under Reduce Motion the bubbles stay visible and bright blue, just still. With `accessibilityReduceTransparency`, `kithGlass` becomes an opaque `Theme.noche.opacity(0.85)` fill and the background drops its blur, a solid Theme.azul→Theme.cielo gradient (add the tokens to Theme.swift)."
  },
  {
   "name": "Auto-advance on chip tap is a change of context: announce it beforehand and turn it off for assistive tech",
   "evidence": "WCAG 2.2 SC 3.2.2 On Input (opened): selecting an option that moves the user to 'anything that would look... as if they had moved to a new page' is a change of context and passes only if the user was told beforehand (technique G13). F36 (auto-submit on value change) is a listed failure. HIG Accessibility: 'Minimize use of time-boxed interface elements... Prefer dismissing views with an explicit action.' SwiftUI `accessibilityVoiceOverEnabled` (iOS 15, verified in the Apple docs JSON).",
   "apply_to_kith": "Sighted users: the chip tap sets the selection immediately (`.selection` haptic, chip fills white), then advances after 400 ms. Store the advance as a cancellable `Task` and restart it if another chip is tapped. Put the G13 advance notice in the first question's subtitle: 'Toca una y seguimos.' When `accessibilityVoiceOverEnabled` is true (also Switch Control: `UIAccessibility.isSwitchControlRunning`, UNVERIFIED whether a SwiftUI env key exists), do NOT auto-advance. The tap selects and posts `AccessibilityNotification.Announcement(\"Elegido: \\(chip)\")` (iOS 17, verified). A 'Siguiente' button appears and gets `@AccessibilityFocusState`. Multi-select questions never auto-advance and always show 'Listo'."
  },
  {
   "name": "Gestures always have an on-screen and an accessibility-action twin",
   "evidence": "HIG Accessibility (opened): 'Offer alternatives to gestures... if you use a swipe gesture to dismiss a view, also make a button available'. Minimum control size is 44x44 pt (28 minimum). Padding is ~12 pt around bezeled elements and ~24 pt around non-bezeled ones. `accessibilityAction(_:_:)` (iOS 13, verified).",
   "apply_to_kith": "Swipe right goes back in onboarding (DragGesture, translation.width > 80 and |height| < 40), and there is also a 44x44 chevron.left button top-left next to the progress bar. Add `.accessibilityAction(.escape) { atras() }` so the VoiceOver two-finger Z scrub goes back. 'Esta semana' cards that accept or pass by swipe also expose `.accessibilityAction(named: \"Aceptar café\")` and `(named: \"Ahora no\")`, plus visible buttons. Chips are at least 44 pt tall with 12 pt gaps between them."
  },
  {
   "name": "Dynamic Type: chips wrap, then stack; custom font scales",
   "evidence": "HIG Accessibility: support enlarging text 'by at least 200 percent'. Default iOS text is 17 pt, minimum 11 pt. 'Consider increasing the font size when using a thin weight.' `dynamicTypeSize` (iOS 15) and `ViewThatFits` (iOS 16) verified in the Apple docs.",
   "apply_to_kith": "Font.kith* in Theme must be `Font.custom(\"Allo\", size: s, relativeTo: .body/.title/.largeTitle)`. Without `relativeTo` Allo will not scale (the current Theme.swift on this branch does not show it yet, so check this when FondoKith/Font.kith land). Chips use a wrapping FlowLayout (custom `Layout`). When `dynamicTypeSize.isAccessibilitySize`, switch to one full-width column with left-aligned text and `.fixedSize(horizontal: false, vertical: true)` so labels wrap, not truncate. Use `@ScaledMetric(relativeTo: .body) var chipPad = 14` for padding. Clamp only decorative hero titles and the wordmark with `.dynamicTypeSize(...DynamicTypeSize.accessibility2)`. Never clamp questions or chip labels. Put each onboarding screen in a ScrollView so the 'Siguiente' button never goes off-screen at AX5."
  },
  {
   "name": "Contrast on Nova blue: measured, not guessed",
   "evidence": "HIG Accessibility table (opened): up to 17 pt needs 4.5:1, 18 pt+ needs 3:1, bold at any size 3:1. My computation with WCAG relative luminance: white on #1193FF = 3.16:1; Theme.noche #03192E on #1193FF = 5.6:1; white on noche = 17.8:1.",
   "apply_to_kith": "White text sits directly on the blue only when it is ≥18 pt or semibold/bold (questions, titles, chip labels at .semibold). Small helper copy (≤15 pt regular) uses Theme.noche on the blue, or white on a `kithGlass`/noche chip. Unselected chip: 1.5 pt white stroke + white semibold label. Selected chip: white fill + Theme.noche label + `checkmark` SF Symbol. The shape and icon change satisfies Differentiate Without Color; also add `.accessibilityAddTraits(on ? .isSelected : [])` as already done for franjas. With `colorSchemeContrast == .increased`, put a Theme.noche.opacity(0.3) scrim under the text block and dim the bubbles."
  },
  {
   "name": "Haptics: one meaning each, paired with a visual, silent while the mic is live",
   "evidence": "HIG Playing haptics (opened): 'Use system-provided haptic patterns according to their documented meanings'. Selection = 'values are changing'. Success = task completed. Impact light/soft = small or soft objects colliding. 'Avoid overusing haptics'. 'Make haptics optional'. Haptics 'don't disrupt experiences involving... the camera, gyroscope, or microphone'. Match intensity and sharpness to the animation.",
   "apply_to_kith": "Fixed map in Haptics.swift: chip tap → `.selection`. Auto-advance or step landing → `.impact(flexibility: .soft, intensity: 0.5)`. Envelope leaves the Dynamic Island / letter sent → `.impact(weight: .medium)` at the moment the envelope 'lands', then `.success` only when the server confirms. Onboarding 100% → `.success`. Reveal / match → `.success` (already in EncounterFlowView and MatchView). Error → `.error`. Do NOT use `.success` for accept-in-list (ProposalsView uses `.impact(.light)`, keep it). Suppress all haptics while InterviewView voice capture is recording. `sensoryFeedback` already respects Settings › Sounds & Haptics › System Haptics, so no in-app override is needed. An optional 'Vibraciones' toggle in Yo satisfies 'make haptics optional'. Keep haptics under Reduce Motion: they become the main carrier of the peak."
  },
  {
   "name": "Dynamic Island / notch choreography has a reduced and an announced version",
   "evidence": "HIG Motion (opened): motion must not be the only channel. 'Let people cancel motion... don't make people wait for an animation to complete'. HIG VoiceOver (opened): 'Inform VoiceOver when visible content or layout changes occur'.",
   "apply_to_kith": "Welcome: anchor the envelope to the top safe-area inset (`GeometryReader` safeAreaInsets.top). The island's bottom sits at about inset − 5 pt on Dynamic Island phones, so start the envelope's top edge at `insets.top - 6` with no gap. On notch phones start at the notch bottom (≈ inset − 14). On SE/home-button phones (inset ≤ 20) drop it from y = 0 with a fade. Do not detect models; derive from insets only. Sending: the envelope shrinks (scale 1 → 0.2) and travels to the island in .spring(duration: 0.6, bounce: 0.2), the island 'swallows' it, `.impact(.medium)`, label 'Enviada'. Reduce Motion version: the envelope crossfades out in 0.2 s and a small 'Enviada ✓' pill fades in under the island, same haptics. Always post `AccessibilityNotification.Announcement(\"Carta enviada. Kith está buscando a tu persona.\")`. A tap anywhere skips the choreography to its end state."
  },
  {
   "name": "The 'investigating you' moment must be honest, skippable and narrated",
   "evidence": "HIG Motion: let people cancel motion, avoid making people wait. HIG Accessibility: minimize time-boxed elements. HIG VoiceOver: report content changes.",
   "apply_to_kith": "Make the 'Kith te está leyendo' screen real progress tied to the /api calls (Nova profile, Claude match), max 3 steps: 'Leyendo tu perfil en Nova…', 'Cruzando lo que buscas con lo que das…', 'Tu persona está lista.' Show each for at least 900 ms but finish as soon as data arrives, with no fake wait over about 3 s in demo mode. The progress element is `.accessibilityElement(children: .ignore)` with `.accessibilityLabel(\"Kith está preparando tu propuesta\")` and `.accessibilityValue(paso)`. Announce only the final step, so three announcements do not interrupt each other. Add a visible 'Saltar' after 1.5 s in demo mode. Reduce Motion: no orbiting/scanning shimmer, just steps that crossfade with a static check per step."
  },
  {
   "name": "Progress and screen changes are navigable for VoiceOver",
   "evidence": "HIG VoiceOver (opened): 'Use titles and headings...'. 'Specify how elements are grouped'. `accessibilityFocused` (iOS 15, verified).",
   "apply_to_kith": "Onboarding progress bar = one element: label 'Progreso', value 'Paso 2 de 5' (replace the current 'Paso x de 3' in ImportedProfileView with the real count). The first segment is pre-filled (endowed progress) but the value still counts from the screen the user is on. Each step's question is `.accessibilityAddTraits(.isHeader)`, and on step change move `@AccessibilityFocusState` to it 0.1 s after the transition. Decorative FondoKith, KithArtwork in welcome and the envelope art stay `.accessibilityHidden(true)`. The sealed envelope's hint is real text in the label: 'Propuesta sellada: alguien de producto que busca lo que tú das. Jueves 10:00.'"
  },
  {
   "name": "Tab bar: system behaviour gives accessibility for free",
   "evidence": "SwiftUI `tabBarMinimizeBehavior(_:)` and `tabViewBottomAccessory(content:)` are iOS 26.0 (verified in the Apple docs JSON). `TabRole.search` is iOS 18 and is the separated trailing tab in the iOS 26 Liquid Glass bar. Using it for a non-search 'Yo' tab is a repurpose: UNVERIFIED how VoiceOver announces it.",
   "apply_to_kith": "On iOS 26 use the system `TabView` with `Tab` items Hoy · Quedadas · Kith. For 'Yo', prefer a separate `Tab` with `role: .search` only if VoiceOver reads its custom label ('Yo') and not 'Buscar'; test on device. Otherwise use `tabViewBottomAccessory` or a trailing glass circle button with `.accessibilityLabel(\"Yo, tu perfil\")` and `.accessibilityAddTraits(.isButton)`. Use `.tabBarMinimizeBehavior(.onScrollDown)`, which the system already handles for Reduce Motion. iOS 17–25: plain TabView with four tabs, never a custom-drawn bar, which loses VoiceOver tab traits and 'tab 2 of 4'. An avatar image in the Yo tab still needs a text label."
  }
 ],
 "do": [
  "Create `Theme.Motion` with exactly these presets, and with Reduce Motion map every one to `.easeInOut(duration: 0.2)` + `.opacity` transitions: tap .snappy(0.25), advance .spring(0.45, bounce 0.15), card .spring(0.55, bounce 0.15), peak .spring(0.7, bounce 0.28).",
  "Pause the FondoKith shader TimelineView under Reduce Motion and Low Power Mode, showing a static frame. Under Reduce Transparency use an opaque Theme.noche glass and an unblurred blue gradient.",
  "Chip tap: `.selection` haptic + immediate white fill + checkmark, then a cancellable 400 ms Task to advance. The timer restarts on a new tap.",
  "Under VoiceOver or Switch Control: no auto-advance. Announce 'Elegido: X', show 'Siguiente', and move accessibility focus to it.",
  "Subtitle on the first question: 'Toca una y seguimos.' (WCAG 3.2.2 G13 advance notice).",
  "Back: 44x44 chevron button + swipe right (>80 pt horizontal) + `.accessibilityAction(.escape)`.",
  "Accept/pass on 'Esta semana' cards: visible buttons plus `.accessibilityAction(named:)` custom actions. Each card is one combined element whose label includes the hint, day and time.",
  "`Font.custom(\"Allo\", size:, relativeTo:)` for every Font.kith* token, `@ScaledMetric` chip padding, FlowLayout chips that become one full-width column at `isAccessibilitySize`, and every onboarding step inside a ScrollView.",
  "Text on #1193FF: white only at ≥18 pt or semibold+ (3.16:1). Small helper text in Theme.noche (5.6:1) or on a noche/glass chip.",
  "Selected chip = white fill + noche label + checkmark (shape change, not only colour) + `.isSelected` trait.",
  "Haptic map: selection=chip, soft impact 0.5=advance, medium impact=envelope lands in island, success=onboarding complete / letter confirmed / reveal, error=failure. No haptics while the mic is recording.",
  "Anchor the envelope-from-island animation to `safeAreaInsets.top` (island bottom ≈ inset−6, notch ≈ inset−14, inset ≤ 20 = SE: fade-drop from top). Never hard-code device models.",
  "Every choreography (envelope send, investigate, reveal) can be skipped with a tap to its end state and posts one `AccessibilityNotification.Announcement` with the outcome.",
  "'Investigating you' runs on real API progress, 3 steps, ≥900 ms each, ends when data arrives, about 3 s max in demo, with 'Saltar' after 1.5 s. Only the final step is announced.",
  "Progress bar is a single element ('Progreso', 'Paso n de N'). Each question has `.isHeader` and receives focus after the step transition.",
  "Prefer the system TabView on iOS 26 (Liquid Glass, minimize on scroll) with a separate Yo item. On iOS 17–25 use a plain four-tab TabView.",
  "Test pass before demo: Accessibility Inspector audit on Welcome, Interview, Proposals, Reveal. Run previews with `.environment(\\.dynamicTypeSize, .accessibility3)` and `.environment(\\.accessibilityReduceMotion, true)`. Do one full VoiceOver onboarding on device."
 ],
 "avoid": [
  "Animating the blur radius (`desenfoque`) in or out. HIG lists animating blurs as something to avoid under Reduce Motion, and WCAG errata now count blur as motion.",
  "Auto-advancing while VoiceOver or Switch Control is running, or on multi-select questions (WCAG F36-style failure).",
  "Swipe-only actions with no button or accessibility action (HIG: offer alternatives to gestures).",
  "Auto-dismissing toasts or timed screens ('Carta enviada' vanishing after 1.5 s). Prefer persistent state or an explicit dismiss (HIG: minimize time-boxed elements).",
  "Using `.success` haptic for routine taps or accepts; it loses its meaning as the peak. Also avoid haptics with no visible counterpart.",
  "Small regular-weight white text directly on #1193FF (3.16:1 fails 4.5:1).",
  "Colour-only selected state on chips (white vs translucent white) with no checkmark or trait.",
  "`Font.custom` without `relativeTo`. Clamping Dynamic Type on questions or chip labels. Truncating chips with lineLimit(1).",
  "A custom-drawn tab bar replacing TabView. It loses tab traits, 'n of N' and system minimize/Reduce Motion handling.",
  "Fake long 'investigating' waits that can't be skipped, or announcing every shimmer step to VoiceOver.",
  "Making the reveal/notch peak depend on motion alone. Under Reduce Motion the peak must still land through copy, haptic and announcement.",
  "Decorative FondoKith, KithArtwork or envelope art exposed to VoiceOver (keep them `.accessibilityHidden(true)`, as WelcomeView already does)."
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Concentric corners: inner radius = outer radius - padding (or capsule)",
   "evidence": "WWDC25 'Get to know the new design system' (developer.apple.com/videos/play/wwdc2025/356, opened): 'concentric shapes calculate their radius by subtracting padding from the parent's' and 'If something feels off... Its shape probably needs to be concentric'. ConcentricRectangle doc (developer.apple.com/documentation/swiftui/concentricrectangle.md, opened): iOS 26+, resolves against containerShape(_:), use .concentric(minimum:) as fallback. Kith audit of origin/main: SobreCarta (ProposalCard.swift:157-166) puts a radius-14 white letter 12pt inside a radius-20 pocket, so the inner corner should be 8. The letter corners bulge past the pocket curve, which is the 'weird borders' Angel sees. PasosAlta.swift:238 uses a white 24 card with 14 padding, so the inner should be 10. Radii in use: 12, 14, 16, 18, 19, 20, 24, 28.",
   "apply_to_kith": "Keep three radii and the capsule. Theme.radioGrande = 28: cards, sheets, envelope body, 'Esta semana' tiles. Theme.radioMedio = 20: the letter paper inside the envelope (8pt inset) and panels inside a card with 8pt padding. Theme.radioPeque = 12: inner blocks inside a 28 card with 16pt padding. Everything tappable (buttons, chips, tab bars, Dynamic Island pill) is a Capsule. Remove 14, 16, 19 and 24. On iOS 26, set .containerShape(.rect(cornerRadius: 28)) on cards and use ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true) for inner fills. On iOS 17-18, use the fixed tokens."
  },
  {
   "name": "One edge per surface: glass has no stroke and no shadow; paper has one shadow and no stroke",
   "evidence": "Apple 'Applying Liquid Glass to custom views' (opened): glass 'blurs content behind it, reflects color and light', so it carries its own rim. Group several glass views in GlassEffectContainer and 'Limit the use of Liquid Glass effects onscreen at the same time'. WWDC25 356: glass 'requires clear separation from content'. Kith audit: CardModifier (Theme.swift:236-243) stacks noche 0.72 fill + glassEffect + strokeBorder(Theme.line), giving three edges. KithCard.swift:63-66 stacks night 0.88 + glass + sky 0.26 stroke. With an opaque fill under it, the glass has nothing to refract, so you get a dark slab with a double rim. That is a big part of why cards read as black on the blue.",
   "apply_to_kith": "Glass surfaces (cards on blue, tab bars, chips on blue) are kithGlass(in:) alone: no fill under them, no .overlay stroke, no .shadow. Keep the noche fill only in the Reduce Transparency branch, which already exists in KithGlass. Paper objects (letter, envelope, revealed profile card) are white, have no stroke, and take ONE token: Theme.sombraPapel. That token is two layers: noche.opacity(0.10) radius 2 y 1 (contact) plus noche.opacity(0.14) radius 24 y 12 (ambient). Only one paper object casts a shadow at a time. Remove the .shadow on the selected chip (PasosAlta.swift:47) and the white glow on the progress bar (AltaView.swift:357). Show selection with fill and scale instead."
  },
  {
   "name": "A spring vocabulary of 5 tokens, bounce never above 0.4",
   "evidence": "WWDC23 'Animate with springs' (developer.apple.com/videos/play/wwdc2023/10158, opened): duration is perceptual. 'When you're not sure, use a spring with bounce 0'. '15%... feels a little more brisk', '30% noticeable bounciness', 'be cautious about using values higher than around 0.4'. Bounce 'can make sense... at the end of a gesture'. Springs keep velocity when retargeted, so they are interruptible. Kith audit: about 25 distinct spring configs. Two use bounce 0.5 (above Apple's ceiling). EntradaKith and SobreCarta use easeInOut(duration: 1.15), which feels sluggish and cannot be interrupted.",
   "apply_to_kith": "Add enum Theme.Muelle with: presion = .spring(duration: 0.22, bounce: 0.25) for press scale 0.97; avance = .spring(duration: 0.35, bounce: 0.12) for chip select and step change; llegada = .spring(duration: 0.5, bounce: 0.28) for the envelope landing, card in, and island growing; suave = .spring(duration: 0.45, bounce: 0) for layout, backgrounds and progress fill; climax = .spring(duration: 0.6, bounce: 0.35), used only for the reveal and the seal. Swap every literal spring for a token. Change bounce 0.5 to 0.35. Replace easeInOut(1.15) entrances with llegada: 12pt offset, opacity 0 to 1, rotation3D -3° to 0, a 60 ms stagger per element, and at most 4 staggered elements. Reduce Motion: .easeInOut(duration: 0.2), opacity only."
  },
  {
   "name": "4-pt spacing scale, one leading edge",
   "evidence": "Kith audit: spacing values 0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 28 and paddings of 10, 14, 18 and 22 are mixed with top paddings of 56, 60, 70 and 80 (magic numbers). WWDC25 356 ties margins to shared centers. The specific scale here is common industry practice, not an Apple source (unverified as an Apple rule).",
   "apply_to_kith": "Add enum Theme.Espacio { xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 32, hero = 48 } and keep Theme.margin = 20 as the single screen leading edge. Text inside a card: 16 between related lines, 24 between groups. Card padding is 16 or 20 to stay concentric with 28: inner 12 or 8. Replace .padding(.top, 56/60/70/80) with safe-area-relative layout plus Espacio.xxl or hero. All screen text aligns left on Theme.margin. Center only the Welcome hero, empty states and the reveal. Icon + label pairs use HStack(alignment: .firstTextBaseline)."
  },
  {
   "name": "Safe areas and the Dynamic Island: measure, overlap, never leave a gap",
   "evidence": "Code: WelcomeView.swift and EnvioView.swift hardcode a 126×37 capsule at islaY = max(8, top - 48). The mask edge is islaY + 37*1.3 + 2, which assumes the capsule stays at scale 1.3. When it shrinks back to 1.0, an 11pt slit opens between the island and the envelope: that is the gap Angel reported. The mask also sits 2pt below the capsule even at full size. On notch phones (top inset 44-50) and the SE (20), the code draws a black capsule floating over the status bar. Secondary source (search result citing a developer reference, not opened): iPhone 17 / Pro / Pro Max top inset 62, iPhone Air 68. 'Air 68' would put islaY at 20 under the current formula, which is probably wrong (unverified).",
   "apply_to_kith": "1) Drive the capsule with frame(width:height:), not scaleEffect, from one @State islaTam. Derive the mask edge from the same value: maskY = islaY + islaTam.height - 4, so the paper always starts INSIDE the black hardware and no gap is possible. Animate both with Theme.Muelle.llegada. 2) let tieneIsla = topInset >= 51. On island devices, islaY = 11 (14 Pro–16 Pro, unverified: check on the 16 Pro, 17 Pro Max and Air simulators and keep a small per-inset table). On notch and SE devices, draw no capsule: the envelope slides down from y = -height (behind the notch or status bar) with the same spring, so the effect degrades gracefully. 3) Island grow for 'llega tu carta': width 126 to 190, height 37 to 46 (Live-Activity-like: mostly horizontal), llegada spring, Haptics.golpeSuave at peak. Shrink starts 120 ms after the envelope clears, with suave. 4) Island 'send' (replaces 'Abre tu carta'): the letter folds into the envelope (0.35 s, avance), then the envelope scales to 0.16 and moves up to the island centre (0.5 s, suave). On contact the island widens to 230×44 and shows a check plus 'Enviada' (Allo 15 semibold, white) for 1.2 s, with .impact(flexibility: .rigid, intensity: 0.8) exactly on contact. Then it contracts with suave. Reduce Motion: a 0.2 s crossfade to 'Carta enviada'. 5) Test matrix: SE 3rd gen (top 20, bottom 0: add Espacio.l under the CTA), 13 mini (notch), 16 Pro (island), 17 Pro Max, Air."
  },
  {
   "name": "Split, expanding tab bar",
   "evidence": "WWDC25 356 (opened): 'The tab bar is one of the most persistent parts of your app'. 'Tab bars can also support persistent features using accessory views'. 'Avoid placing screen-specific actions here'. Docs (opened): tabBarMinimizeBehavior(_:) is iOS 26.0+ (.onScrollDown). tabViewBottomAccessory(isEnabled:content:) is iOS 26.1+: 'when the tab bar is normal size, the accessory appears above it; when the tab bar is collapsed, the accessory displays inline'. Placement is read from tabViewBottomAccessoryPlacement. TabRole.search is iOS 18+. Its separate trailing circle on iOS 26 is observed behaviour, not documented (unverified). Current code: legacy .tabItem with 4 equal tabs (KithApp.swift:136-145).",
   "apply_to_kith": "iOS 26: use the Tab(value:) API: Hoy, Quedadas, Kith in the main bar. 'Yo' is the separate trailing item: Tab(value: .yo, role: .search) with the user's blind avatar as its image and .accessibilityLabel(\"Yo\") so VoiceOver does not say 'Buscar'. Do not attach .searchable. If the role hack misbehaves, use the fallback below. Add .tabBarMinimizeBehavior(.onScrollDown). Add .tabViewBottomAccessory(isEnabled: hayProximoCafe) showing 'Jue 10:00 · Café con alguien' plus a countdown, expanded above the bar and compact inline when minimized: these are the 'bars that expand'. iOS 17-18 fallback: hide the system bar and draw GlassEffectContainer-free HStack(spacing: 12) { Capsule bar with 3 items + a selection pill moved with matchedGeometryEffect and avance; Circle 56pt for Yo }, padded Theme.margin, 8pt above the home indicator. Selection haptic: .selection only. No custom background behind the bar: the FondoKith blue shows through."
  },
  {
   "name": "Right background everywhere, less blur, ambient 30 Hz, interactions 120 Hz",
   "evidence": "Apple 'Optimizing iPhone and iPad apps to support ProMotion displays' (opened): low-speed ambient animation such as a progress bar is fine at 15-48 Hz. 'fast-moving objects... benefit from a higher refresh rate'. Without the CADisableMinimumFrameDurationOnPhone key, 'Core Animation won't access higher frame rates (above 60Hz)' for CADisplayLink/CAAnimation hints. Kith: FondoKith uses TimelineView at 1/30 (good) with blur 10 over a full-screen shader. The Info.plist has no CADisableMinimumFrameDurationOnPhone. Dark backgrounds remain at KithApp.swift:41 (Theme.background once paso == .listo), MeView.swift:80 .background(Theme.background), and presentationBackground(Theme.background) at MeView.swift:51 and NetworkView.swift:63. KithApp also forces .preferredColorScheme(.dark), which tints system glass dark over the blue.",
   "apply_to_kith": "Set FondoKith.desenfoque from 10 to 6, so bubbles read and the full-screen blur pass costs less. Keep the 30 Hz timeline. Pause it (static image branch) while a sheet is presented or the user is scrolling fast. Map backgrounds: tab Hoy = .propuestas, Quedadas = .faro, Kith = .red, Yo = .datos, sheets = presentationBackground { FondoKith(fondo: .datos) }, Match/Reveal = .match. Replace Theme.background at the four sites above. Add CADisableMinimumFrameDurationOnPhone = true to project.yml info properties. Whether this matters for pure SwiftUI springs is unverified, but it does no harm and unlocks 120 Hz for CA-backed motion. Test .preferredColorScheme(.light) against .dark on iOS 26: glass over a bright blue should not look grey-black."
  },
  {
   "name": "Optical sizing and legibility on #1193FF",
   "evidence": "From the brief: white on #1193FF is about 3.2:1, which passes only for large or bold text (WCAG large text: 18.66px bold or 24px regular). General optical-alignment practice (circles look smaller than squares, round glyphs overshoot) is not from an Apple doc opened here (unverified).",
   "apply_to_kith": "On blue: body copy no smaller than Allo 17 semibold, captions 15 semibold. Anything smaller goes on a glass chip. Tracking: 36pt hero at -0.9 (keep), 28pt -0.6, 22pt -0.3, 17pt 0, 13pt and below +0.2. Circular icons (Yo avatar, seal) draw 6-8% larger than square icons in the same row so they look equal. The 'Poso' seal and the drop logo centre on visual mass, not bounding box: nudge 1pt up. Use one-ink KithArtwork(.wordmark).fill(.white) on blue and .fill(Theme.noche) on paper, never a blue i. Chips and buttons are at least 48pt tall (above 44 for one-tap onboarding). Numbers use kithDato with contentTransition(.numericText())."
  },
  {
   "name": "Haptics paired 1:1 with visual peaks",
   "evidence": "Haptics.swift already defines a ladder (ambient 0.3-0.45 < tap 0.4 < confirm 0.7 < rigid seal 0.9). The research summary in the brief sets .selection on chip, light impact on advance, and .success only at 100% and reveal.",
   "apply_to_kith": "Fire each haptic on the exact frame of the visual peak, not on button-up: island contact = rigid 0.8, envelope landing = golpeMedio, chip = .selection, auto-advance (400 ms after the choice) = impact light 0.5, progress 100% and reveal = .success, tab change = .selection. Never fire two haptics within 120 ms. With Reduce Motion, keep haptics but drop the ambient golpeSuave."
  }
 ],
 "do": [
  "Add Theme tokens: Espacio (4/8/12/16/24/32/48), radioGrande 28 / radioMedio 20 / radioPeque 12 + Capsule, Muelle (presion 0.22/0.25, avance 0.35/0.12, llegada 0.5/0.28, suave 0.45/0, climax 0.6/0.35), sombraPapel (noche 0.10 r2 y1 + noche 0.14 r24 y12). Replace literals across Views.",
  "Fix the envelope pocket: radius 28 outside, letter paper radius 20 at 8pt inset (ProposalCard.swift SobreCarta: currently 20 outside / 14 inside at 12pt inset). ResumenCarta: white radius 28, padding 16, inner blocks radius 12.",
  "Make CardModifier and KithCard pure kithGlass: delete the noche 0.72/0.88 fill and the strokeBorder overlay outside the Reduce Transparency branch.",
  "Drive the Dynamic Island capsule with frame(width:height:) and compute the envelope mask as islaY + islaHeight - 4 from the same animated state, so there is never a gap. Gate the capsule on topInset >= 51. On notch and SE phones, slide the envelope from above the screen edge.",
  "Replace 'Abre tu carta / Toca el sello' with an automatic send: the letter folds in (0.35 s), the envelope flies into the island (0.5 s), the island widens to 230x44 with a check and 'Enviada' for 1.2 s, rigid 0.8 haptic on contact.",
  "On iOS 26, build the tab bar with Tab(value:): Hoy · Quedadas · Kith in the main bar and Yo as a separate trailing avatar. Add .tabBarMinimizeBehavior(.onScrollDown) and, on iOS 26.1+, .tabViewBottomAccessory for the next coffee (inline when minimized). On iOS 17-18, fall back to a custom capsule bar plus a 56pt circle.",
  "Replace every Theme.background / presentationBackground(Theme.background) with FondoKith per tab (Hoy .propuestas, Quedadas .faro, Kith .red, Yo .datos, sheets .datos).",
  "Lower FondoKith.desenfoque from 10 to 6. Keep the 30 Hz ambient timeline and pause it while sheets are up. Add CADisableMinimumFrameDurationOnPhone = true in project.yml.",
  "Stagger entrances at 60 ms with 12pt offset using Muelle.llegada, at most 4 elements. Under Reduce Motion, use a 0.2 s opacity crossfade.",
  "Run a visual QA pass on the SE 3rd gen, 13 mini, 16 Pro, 17 Pro Max and Air simulators, checking island alignment, the bottom CTA above the home indicator (add 16pt when the bottom inset is 0) and Dynamic Type at accessibility2."
 ],
 "avoid": [
  "Glass on top of an opaque fill, or glass plus a stroke plus a shadow (the current CardModifier and KithCard): it reads as a black slab with a double border.",
  "Inner radius equal to or larger than the outer radius minus padding (14 inside 20 at 12pt inset): the corners bulge.",
  "Spring bounce above 0.4 (two sites use 0.5), and easeInOut 1.15 s entrances: sluggish and not interruptible.",
  "Magic top paddings (56/60/70/80) and odd spacings (10/14/18/22) that do not follow the scale.",
  "A hardcoded island formula (top - 48) and a mask computed from the max scale only: it causes the gap and breaks on notch, SE and Air phones.",
  "Drawing a fake black capsule on devices without a Dynamic Island.",
  "Drop shadows on chips or on the progress bar to show selection: use fill, scale and haptics instead.",
  "Small regular-weight white text on #1193FF (3.2:1).",
  "A blue i or any 'by Nova' lockup: one-ink KithArtwork only.",
  "Screen-specific actions in the tab bar accessory (WWDC25: 'a checkout button... belongs with the content').",
  "Running the blurred full-screen shader at 60-120 Hz, or with blur 10 during heavy foreground springs: it competes for the GPU and drops frames."
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "SobreCarta (lines 144-228) is the envelope the founder rejected. It is a night (#03192E) triangle flap plus a night rounded body (lines 156-157), with a white scroll card inset 12pt inside a 14pt radius (163), inside a 20pt night radius, and a white V-front stroked in cielo (178-179). Three radii and colours stack up, so the edges look odd. The night pocket is also the dark block on the blue Hoy screen, and the 92pt front plus the PosoView seal hide the bottom of the letter (the card pads its bottom by bolsillo+8 only to make room for it).",
   "fix": "Delete SobreCarta, SolapaAbierta, FrenteSobre and BordeV. Replace them with a new `PropuestaHoja` in ProposalCard.swift. It is a single continuous shape, `RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)`, with content in white on the blue: `.background(Theme.noche.opacity(0.28), in: shape).kithGlass(in: shape)` and `.overlay(shape.strokeBorder(.white.opacity(0.22), lineWidth: 1))`. Use one radius only, with no inner white card, flap or seal. If some envelope cue should stay, add a 3pt top strip on the card in Theme.accent, nothing more. Drop the ScrollView so the card sizes to its content, and cap porqueParaTi at lineLimit(3); 'Ver el porqué' covers the rest. Keep the entry motion as `.entradaKith(0.12)` on the card in place of the private `dentro` offset.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "The card is ink-on-white: noche/pizarra text (lines 25, 29, 38, 53, 74), the azul700 link (43) and hielo chips with noche text (AporteTexto, 133-138). This breaks the brief's 'content sits on the blue in white' and makes the week screen look like a form. Theme.pizarra at 14pt medium would also fail contrast once the card is on blue/glass.",
   "fix": "Once the card is on glass, set the role to `.foregroundStyle(.white)` with kithDisplay(26, .heavy). For the subtitle and the 'Os juntamos porque' / 'Te aporta' labels use `Theme.cielo` with kithTexto(14, .semibold): cielo sits on noche-tinted glass, and white on #1193FF only passes semibold or larger. Set porqueParaTi to .white at kithDisplay(19, .bold). For AporteTexto, swap `Theme.hielo` + `Theme.noche` for `.foregroundStyle(.white)` on `.kithGlass(in: Capsule())` plus `Capsule().strokeBorder(.white.opacity(0.3))`. Make 'Ver el porqué' white semibold with an `arrow.up.right` or `chevron.right` glyph. Pass `ConTapado(tinta: Theme.cielo)` and give BarraTapada `color: .white.opacity(0.35)` so the hidden name reads as a frosted bar rather than a black slab. If the semantic names are clearer, add `Theme.tintaSobreAzul = .white` and `Theme.tintaSuaveSobreAzul = cielo` to Theme.swift.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "Line 51 sets `.foregroundStyle(Theme.noche)` on the whole screen, so the 'Esta semana' header, the countdown, the '1 de 3' pager and the final/empty state all render as dark navy on the bright blue FondoKith. These are the 'black' bits the founder still sees, and the 15pt countdown and 13pt pager in noche look muddy.",
   "fix": "Replace it with `.foregroundStyle(.white)`. Header: kithDisplay(34, .heavy), white. Countdown: kithTexto(15, .semibold), white at opacity 0.85 (semibold keeps it readable). Replace the '1 de 3' Text (lines 113-117) with a page indicator: `HStack(spacing: 6) { ForEach(baraja) { Capsule().fill(.white.opacity(p.id == pagina ? 1 : 0.4)).frame(width: p.id == pagina ? 22 : 7, height: 7) } }`, animated with `.animation(.snappy, value: pagina)` and with `.accessibilityLabel(\"\\(actual+1) de \\(baraja.count)\")` kept. Have the final state use white text too.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "The accept moment is flat. 'Aceptar el café' is a generic noche capsule (kithPrimarySobreClaro, a dark block on blue) next to a plain white xmark circle (lines 95-113). The parent then flies the card off the top with a 4 degree tilt. There is no anticipation, no reward and no 'your yes is sealed' beat, and in the `.aceptada` state (117-120) a sentence replaces the buttons in noche text.",
   "fix": "Make Accept the hero: a full-width white capsule with Theme.azul700 text (white fill + azul700 is high contrast; add `PrimaryButtonStyle(sobreBlanco:)` or a new `AceptarCafeStyle` in Theme.swift) and the `cup.and.saucer.fill` icon. Give it `.symbolEffect(.bounce, value: busy)` and Haptics.confirmar on release. Make Pass a 56pt `.kithGlass(in: Circle())` button with a white xmark and Haptics.elegir. On accept, before the fly-out, run a 0.35s 'sello' beat: scale the PosoView/KithArtwork(.symbol) from 1.4 to 1 onto the card corner, fire Haptics.sello and show the KithArtwork(.symbol) glyph burst (6-8 white drops, opacity and offset, skipped with reduceMotion). Then the card lifts with `.offset(y:-1000)`, kept. For `.aceptada`, show a glass pill on the card: `Label(\"Has dicho que sí · esperando su respuesta\", systemImage: \"checkmark.seal.fill\")` in white semibold, with a pulsing LiveDot so the wait feels alive.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/MatchView.swift",
   "problem": "The match celebration is the emotional peak but uses noche text on the blue FondoKith(.match) (lines 33, 39, 58). The only motion is two PosoView seals sliding together for 1.7s with a single .success haptic (67). There is no build-up and no particles, and 'Ahora no' is a noche text button. Lines 36-40 run three clauses of body copy at 16pt regular.",
   "fix": "Make all text `.white`. Title: kithDisplay(40, .heavy), white. Body: kithTexto(17, .semibold), white, cut to 'También ha dicho que sí. Al juntar los iPhone sabréis quién es.' with the role in its own `Text(propuesta.otro.rol).font(.kithDisplay(20,.bold))` line. Replace DosTazas with the two KithArtwork(.drop) halves (white) merging into KithArtwork(.symbol), the 'Se funden' metaball, using `.blur` + alphaThreshold-style or scale/offset so they fuse. Fire PatronAnillos.shared.reproducir() at contact and `.sensoryFeedback(Haptics.sello, ...)`. Add a one-shot ring ripple (2 white Circle strokes scaling 0.6 to 2.2, opacity to 0) and keep the reduceMotion path static. Make 'Ahora no' white at 0.8 opacity, kithTexto(16, .semibold). The CTA on blue should be the white capsule with azul700 text, the same style as Accept, not the noche kithPrimarySobreClaro.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "Loading state `CargandoSobre()` (line 93) shows the old SobreView envelope, a white card with the wordmark, under noche text 'Preparando tu café'. That ties the screen back to the rejected envelope metaphor, and the noche text sits on blue. It also gives no 'Kith is looking for your person' anticipation.",
   "fix": "Replace it with a 'buscando' state on the blue: KithArtwork(.symbol) filled white, 72pt, breathing (scale 1 to 1.04, 2s, off with reduceMotion), above a rotating line of white kithTexto(16, .semibold) text that changes every 1.4s with `.contentTransition(.opacity)`: 'Leyendo lo que buscas…', 'Cruzando con la red…', 'Eligiendo a tres personas…'. This gives anticipation without faking data. Use `CargandoSobre(texto:tinta: .white)` only if a minimal change is needed.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "The final/empty state (lines 154-173) reuses DosTazas (the white PosoView seals with noche rims) and noche copy. The CTA 'Ver mis quedadas' is a noche capsule on the blue, which reads as a black block, and it has no sense of completion for the week.",
   "fix": "Use a completion moment: KithArtwork(.symbol) in white, 88pt, with `.symbolEffect`-style scale-in. Title in white kithDisplay(26, .heavy). Subcopy white kithTexto(16, .semibold), opacity 0.9. The CTA becomes the white capsule with azul700 text (same new style as Accept). Add a row of three small dots, filled white for accepted and outlined for passed, as a quiet 'tu semana' summary: count `semana?.propuestas` by estado.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "There is no curiosity hint, though the brief asks for 'curiosity hints'. The card gives role, level and distance plus one reason. Fields the model already has go unused: `otro.sector`, `otro.comunidad`/`propuesta.comunidad`, `leAportas` (what you give, the reciprocity hook) and `pregunta` (the icebreaker, hidden in the sheet).",
   "fix": "In the card, add a white-text row 'Le aportas' with leAportas chips in outline style (glass + white stroke), so the reciprocal value is visible. Add a single teaser line `«\\(propuesta.pregunta)»` in white kithTexto(15, .semibold).italic(), clipped to 1 line and fading at the trailing edge with a mask, labelled 'Para romper el hielo'. If `otro.comunidad` exists, show a glass chip 'Os une: \\(comunidad)' with `person.2.fill`. The name stays behind the frosted BarraTapada.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "The card motion during the swipe-up drag gives no feedback. `dy` only moves the card (line 124), with no scale, tilt, glow or threshold cue, so users never learn that swipe-up accepts. There is no haptic at the -140pt threshold either.",
   "fix": "Map progress `t = min(1, -arrastre/140)`. Apply `.scaleEffect(1 + 0.03*t)` and a white shadow glow `.shadow(color: .white.opacity(0.35*t), radius: 24*t)`, and fade in a 'Suelta para aceptar' glass pill above the card at opacity t. Fire `.sensoryFeedback(Haptics.confirmar, trigger: t >= 1)` once when the threshold is crossed. Skip the scale/glow with reduceMotion.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "PorQueSheet (lines 231-275) uses `.presentationBackground(Theme.niebla)`, a near-white sheet with noche text, inside an otherwise blue brand. The icebreaker block is a solid `Theme.noche` rounded rect (line 259), one of the remaining black blocks.",
   "fix": "Use `.presentationBackground { FondoKith(fondo: .propuestas) }`, or `.presentationBackground(.ultraThinMaterial)` over the blue. Make every text white: labels in Theme.cielo semibold, body white kithTexto(16, .semibold). Make the icebreaker block `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` with a white stroke at 0.25 instead of Theme.noche. Give CitaVerificadaView (Sellos.swift) the same glass treatment.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/TiradaComponents.swift",
   "problem": "EventHeroCard (lines 66-100) is a solid `Theme.noche` card, the black block the founder wants gone, with an azul capsule in noche text. EventChip (103-117) is a hielo capsule with noche/pizarra text that clashes with the white-on-blue system.",
   "fix": "EventHeroCard: replace `.background(Theme.noche, in: .rect(cornerRadius: Theme.cardRadius))` with `.background(Theme.noche.opacity(0.28), in: shape).kithGlass(in: shape)` with a white 0.22 strokeBorder. Make the button the white capsule with Theme.azul700 text. EventChip: `.foregroundStyle(.white)`, `.kithGlass(in: Capsule())`, distance in white at 0.8 opacity semibold, and add a leading `mappin` glyph.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "EventBanner (lines 247-264) uses `Theme.surface` (dark #0A2A47) as its capsule background and Theme.textSecondary. It is a dark-theme leftover, used in EventView.",
   "fix": "Use `.kithGlass(in: Capsule())` plus a white text/chevron at 0.8. Move it to TiradaComponents.swift next to EventChip so the event chrome lives in one place.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/MatchView.swift",
   "problem": "EventoAvisoSheet (lines 95-127) is styled for the old dark theme: `.presentationBackground(Theme.surface)`, Theme.textSecondary, a `.kithPrimary` blue button with noche text, and a `.system(size: 32)` SF font in the pin, which bypasses the font token.",
   "fix": "Use `.presentationBackground { FondoKith(fondo: .faro) }` and white text, with secondary lines in white at opacity 0.85 semibold. The pin goes in a white glass circle with `.font(.kith(.title, .semibold))`. The button becomes the white/azul700 capsule.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/Sellos.swift",
   "problem": "SelloEncontradoConNova shows 'Encontrado con Nova' on the card in hielo with azul700 text. The brand is now a standalone SaaS with no 'by Nova' anywhere, and the chip is off-palette on blue. CitaVerificadaView is a white card with a 4pt azul bar, another white-card-on-blue block.",
   "fix": "Rename it to `SelloVerificado`. Change the text to 'Perfil comprobado' with `checkmark.seal.fill`, using white semibold on `.kithGlass(in: Capsule())`. Keep the Nova provenance only in PorQueSheet copy if the demo needs it for judges. CitaVerificadaView: white text on glass, with the 4pt bar in `.white.opacity(0.6)` and the caption in Theme.cielo semibold.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/TiradaComponents.swift",
   "problem": "AporteChip uses `color.opacity(0.14)` with the default Theme.accent. On a blue background it is invisible (accent on accent), and it is unused in this area. Two parallel chip components (AporteChip and the private AporteTexto) drift apart.",
   "fix": "Merge them into one `ChipKith(texto:icono:estilo: .relleno/.contorno)` in TiradaComponents.swift: white text, glass capsule, white 0.3 stroke for `.contorno`, minHeight 32. Use it for 'Te aporta' (relleno) and 'Le aportas' (contorno) in ProposalCard, and delete AporteTexto. Keep the `icono()` lookup for an optional leading SF symbol in white.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "`FondoKith.desenfoque = 10` blurs the bubbles until the 'Esta semana' background reads as a flat blue. Line 51 in ProposalsView plus the dark tokens (surface, surface2, line, textSecondary) are still the de-facto palette for these screens, so the blue system has no named tokens for white-on-blue.",
   "fix": "Lower `desenfoque` to 6 so the bubbles read. Add tokens: `static let tinta = Color.white`, `static let tintaSuave = Color.white.opacity(0.85)` (semibold only), `static let cristalBorde = Color.white.opacity(0.22)`, `static let cristalTinte = noche.opacity(0.28)`, and a `kithCristal(in:)` modifier (tinte + kithGlass + borde). That lets ProposalCard, MatchView, EventHeroCard and PorQueSheet share one card look instead of hand-built backgrounds.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "Pantalla NEGRA. EventView se abre con navigationDestination desde ProposalsView, pero `.kithFondo(.propuestas)` está puesto en el VStack raíz de ProposalsView y no llega al destino. El ScrollView de EventView no tiene fondo propio y la app fuerza `.preferredColorScheme(.dark)` (KithApp.swift:11), así que se ve el negro del sistema. La barra de navegación inline también queda negra.",
   "fix": "Añadir al ScrollView de EventView `.scrollContentBackground(.hidden)`, `.background { FondoKith(fondo: .faro) }` (o `.kithFondo(.faro)`) y `.toolbarBackground(.hidden, for: .navigationBar)`. Mejor aún, ocultar la barra con `.toolbar(.hidden, for: .navigationBar)` y poner un botón atrás propio de cristal (`Image(systemName: \"chevron.left\")` de `Theme.minTouch` con `.kithGlass(in: Circle())`), igual que la X de EncounterFlowView. Poner `.foregroundStyle(.white)` en el VStack, como en el resto de pantallas sobre azul.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "Hay islas oscuras sobre lo que debería ser azul. `shakeCard`, el bloque del match (`.kithCard(highlighted: true)`) y las filas de `sala` usan `kithCard()`, que pinta `Theme.noche.opacity(0.72)` con borde `Theme.line`: tarjetas casi negras. `EventBanner` usa `Theme.surface` (navy oscuro). Además los textos van en `Theme.textSecondary` (bruma #B4C6D9, pensado para noche), que sobre azul #1193FF tiene poco contraste.",
   "fix": "Quitar `.kithCard()` y dejar el contenido directamente sobre el azul en blanco: el título con `.kithDisplay` en blanco, las descripciones en `.kithTexto(16, .semibold)` blanco y las filas de sala separadas por `Rectangle().fill(.white.opacity(0.25)).frame(height: 1)`. Si hace falta un contenedor, usar solo `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, sin el fondo noche (otra opción: añadir en Theme.swift una variante `kithCard(sobreAzul: true)` que omita el `background` noche y use un borde `.white.opacity(0.35)`). En EventBanner cambiar `Theme.surface` por `.kithGlass(in: Capsule())`. Sustituir todos los `Theme.textSecondary` de este archivo por `.white` con peso semibold, o por un token nuevo `Theme.textoSobreAzul = .white.opacity(0.9)` usado solo con peso semibold o mayor.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "Los botones «Estoy aquí» y «Acercaos y haced tap» usan `.kithPrimary`, que es azul accent con texto noche, pensado para fondo noche. Cuando la pantalla esté sobre FondoKith azul serán un azul sobre azul invisible. El icono de shakeCard en `Theme.accent` tampoco se verá. `BlindRow` pinta la distancia en `Theme.accent` sobre `accent.opacity(0.14)`.",
   "fix": "Cambiar ambos botones a `.buttonStyle(.kithPrimarySobreClaro)` (noche con texto blanco). Poner el icono de shakeCard en `.foregroundStyle(.white)` a 56 pt y cambiar `.symbolEffect(.bounce)` por `.symbolEffect(.wiggle, options: .repeating, isActive: !shaking)`. El chip de distancia de BlindRow pasa a `.foregroundStyle(Theme.noche)` sobre `.background(.white, in: .capsule)`. Para BlindRow.detail, usar `.kithTexto(15, .semibold)` en blanco.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "El clímax del producto no enseña a la persona. El comentario de TiempoRevelado dice «Aparece la foto», pero RevealView solo muestra texto. Las dos tazas Poso se funden y desaparecen bajo una tarjeta blanca genérica, y `PersonaRevelada.fotoUrl` no se usa nunca. Además, `PersonAvatar` ya existe en Components.swift.",
   "fix": "En la fase `.fundidos`/`.persona`, colocar `PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 112)` justo en el punto de fusión. Que entre con `.scaleEffect(fase >= .persona ? 1 : 0.2)` y `.spring(duration: 0.5, bounce: 0.35)`, con un anillo `Circle().strokeBorder(.white, lineWidth: 4)`. Después que suba hasta la cabecera de la servilleta, con `matchedGeometryEffect(id: \"cara\", in: ns)` o con offset. El golpe háptico de `TiempoRevelado.nombre` ya cae ahí. Con Reduce Motion: aparece con fundido, sin escala.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "La servilleta tiene «bordes raros» (la misma queja que el fundador hace de la carta). Usa `.background(Color.white, in: .rect(cornerRadius: 14))` con esquinas circulares, no continuas, y un radio distinto de `Theme.cardRadius` (28). Encima lleva `.rotationEffect(.degrees(-0.8))`, que dentro de un ScrollView rasteriza los bordes en diagonal con dientes de sierra y deja ver el clip del scroll en las esquinas. No tiene sombra, así que el blanco queda plano sobre el azul.",
   "fix": "Usar `.background(.white, in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))` y `.shadow(color: Theme.noche.opacity(0.18), radius: 24, y: 12)`. Quitar la rotación, o aplicarla solo durante la entrada (de -2° a 0° con muelle) y añadir `.compositingGroup()` antes de rotar. Poner `.scrollClipDisabled()` en el ScrollView para que no corte la sombra.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "Justo después del revelado, en la tarjeta, Teléfono y Correo salen como dos barras negras (`BarraTapada`, de color noche y fracción 1) bajo la nota «solo si esa persona los ha querido compartir». En el pico emocional, lo más visible es contenido tapado, y eso corta el subidón. Además, el accessibilityLabel fijo de BarraTapada dice «Se sabe al acabar el café» cuando el café ya ha acabado, así que VoiceOver se contradice.",
   "fix": "Quitar las dos FilaTicket de Teléfono y Correo, y la nota, de RevealView. El revelado queda en nombre, foto, papel, pregunta y dónde/cuándo; el contacto se ve en el detalle de la conexión. Si se mantienen, añadir a BarraTapada un parámetro `etiqueta: String = \"Tapado. Se sabe al acabar el café\"` y pasar aquí «Solo si lo comparte». Pintarla con `Theme.hielo` en lugar de noche para que no parezca censura.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "Hay dos FondoKith con shader Metal a la vez. EncounterFlowView ya pinta `FondoKith(fondo: .match)` en las fases revelado/valoración (líneas 49-53) y RevealView vuelve a pintar otro `FondoKith(fondo: .match)` encima. Son dos TimelineView a 30 fps con `colorEffect` y blur justo durante la animación más cara, lo que da riesgo de tirones en el momento clave. Además, el fondo pasa de .faro a .match antes de que empiece la ceremonia, cuando debería cambiar en el destello.",
   "fix": "Borrar `FondoKith(fondo: .match)` de RevealView.body y dejar solo el del padre. Para que el cambio de fondo forme parte de la coreografía, en EncounterFlowView mantener `.faro` durante `.revelado` y pasar a `.match` en el instante del fundido: exponer un callback `onFundido` desde `ceremonia()` en el momento de `TiempoRevelado.fundido` y cambiar el fondo con `withAnimation(.easeOut(duration: 0.4))`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "Al destello le falta fuerza. Es solo un `Circle().fill(Color.white).blur(radius: 34)` de 168 pt al 80 %, detrás de dos discos blancos (los PosoView): blanco sobre blanco, apenas se nota. No hay ningún estallido de marca en el pico.",
   "fix": "En `.fundidos`, añadir un overlay a pantalla completa `Color.white.opacity(fase == .fundidos ? 0.55 : 0).ignoresSafeArea().blendMode(.plusLighter)` con `.easeOut(duration: 0.25)`. Añadir también un anillo `Circle().strokeBorder(.white, lineWidth: 3)` que escale de 0.3 a 3 mientras la opacidad va de 1 a 0 en 0,6 s (el mismo patrón que `LatidoOnda`), y 8-12 gotas `KithArtwork(mark: .drop)` blancas que salgan en radial con keyframeAnimator. Con Reduce Motion solo el fundido de opacidad. Esto refuerza el golpe háptico de `TiempoRevelado.nombre` que ya existe.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "El tap no tiene respuesta visual. Cuando `encounter.tapped` pasa a true suena `hapticos.tap()`, pero lo único que cambia en pantalla es un ProgressView dentro del botón «Estamos juntos». Durante los 1-30 s de `/api/tap` el usuario ve la misma pantalla con «Esperando al otro iPhone…» en footnote. El momento físico de juntar los móviles no tiene eco en pantalla.",
   "fix": "En FaceToFaceView, cuando `tapping || encounter.tapped`, juntar del todo las DosTazas (`juntas: true` con un offset extra de 0) y lanzar una onda `LatidoOnda` blanca continua (por ejemplo, subiendo `latidos` cada 0,8 s mientras `tapping`). Sustituir el texto del título por «Conectando…» con `.contentTransition(.opacity)`. Mostrar el status en `.kithTexto(16, .semibold)` blanco, no en footnote noche. El ProgressView del botón puede quedarse.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "Todo el flujo lleva el color de texto forzado a noche (`.foregroundStyle(Theme.noche)` en el Group, línea 68, y en cada Text). El brief pide que el contenido vaya en blanco sobre el azul. Los titulares «Estáis en la misma mesa.» y el rol del otro salen azul oscuro, lo que contradice la marca y el resto de pantallas nuevas.",
   "fix": "Cambiar el `.foregroundStyle(Theme.noche)` de la línea 68 por `.white`. Dejar en blanco los titulares (`kithDisplay` de 22-34 pt) y la cifra `kithDato(56)`. Los textos pequeños (13-15 pt: «Cuando estéis cara a cara…», «Juntad la parte de arriba…», peerStatus) pasan a `.kithTexto(15, .semibold)` blanco, por el contraste de 3,2:1. Mantener noche solo para «Aquí» y para la aguja dentro del disco relleno de azul.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "La brújula es un disco blanco opaco (`Color.white.opacity(0.86)`) de 280 pt con marcas `Theme.azul700`. Ocupa media pantalla y tapa las burbujas del fondo, así que Buscar parece un widget plano y no la marca. El frame fijo de 280x280, con `padding(.top, 56)` y tres Spacers, no deja sitio en el iPhone SE, donde la cifra de 56 pt y el botón se comprimen.",
   "fix": "Cambiar el disco por `Circle().fill(.clear).kithGlass(in: Circle())` y añadir un aro `Circle().strokeBorder(.white.opacity(0.6), lineWidth: 1.5)`. Las marcas pasan a `.white.opacity(0.7)`, la aguja a blanco y el punto del otro a `Theme.noche`. Al llegar se mantiene el relleno `Theme.azul`, o mejor blanco con «Aquí» en noche. Hacer el tamaño adaptable con `.frame(maxWidth: 280, maxHeight: 280).aspectRatio(1, contentMode: .fit)` y escalar el offset de las marcas (-128) con un GeometryReader, en proporción `r * 0.457`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "En RatingView, «No» y «Sí» son dos botones primarios noche idénticos, sin jerarquía. Además, `onDone()` se llama en cuanto vuelve la red, sin ninguna confirmación, así que la pantalla desaparece de golpe. El título usa `.kith(.largeTitle, .bold)` en noche.",
   "fix": "Dejar «Sí» en `.kithPrimarySobreClaro` y poner «No» en `.kithSecundarioClaro` (o en glass con texto blanco). Cambiar `.sensoryFeedback(.selection)` por `.sensoryFeedback(.success, trigger: sent) { _, v in v == true }`. Antes de `onDone()`, mostrar un `Text(\"Gracias\")` con PosoView haciendo un bounce de escala 1.15 y esperar unos 600 ms con `Task.sleep`, saltándolo si Reduce Motion está activo. Poner título y texto en blanco: el título con `.kithDisplay(34, .heavy)` y el texto en `.kithTexto(16, .semibold)`. «Más tarde» en blanco y semibold.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "El botón de cerrar es un disco blanco sólido (`Color.white, in: .circle`) pegado arriba a la izquierda con `padding(.top, 4)`. Visualmente pesa más que el contenido y no sigue el lenguaje de cristal.",
   "fix": "Usar `.foregroundStyle(.white).kithGlass(in: Circle())` en lugar del fondo blanco, con el mismo tamaño `Theme.minTouch`. Opcionalmente moverlo a `.topTrailing` para no competir con el título.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Components/ObjetosPantallas.swift",
   "problem": "`SecundarioSobreClaro` no responde al pulsar como el primario: solo cambia la opacidad a 0.7, sin escala, muelle ni háptico. Los botones secundarios se sienten muertos al lado de PrimaryButtonStyle. Su radio y `TrozoTicket` (radio 20, no continuo) no casan con `Theme.cardRadius`.",
   "fix": "Copiar el feedback de PrimaryButtonStyle: `.scaleEffect(configuration.isPressed ? 0.97 : 1)`, `.animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)` y `.sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }`. En TicketView/TrozoTicket, usar `radio: Theme.cardRadius` y construir el UnevenRoundedRectangle con `style: .continuous`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Components/ObjetosPantallas.swift",
   "problem": "`BarraTapada` tiene el accessibilityLabel fijo «Tapado. Se sabe al acabar el café», y se usa también en RevealView, cuando el café ya ha terminado. `ConTapado` usa por defecto `Theme.pizarra`, que sobre azul tiene poco contraste si se reutiliza fuera de una tarjeta blanca.",
   "fix": "Añadir el parámetro `var etiqueta = \"Tapado. Se sabe al acabar el café\"` y usarlo en `.accessibilityLabel(etiqueta)`. Documentar que `ConTapado(tinta:)` debe recibir `.white` cuando va directamente sobre FondoKith.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "Restos y código duplicado. Hay dos `.onChange(of: encounter.tapped)` (líneas 100 y 111). `revealCount` solo se incrementa y no se lee nunca. El comentario «La cifra en Martian Mono» está desfasado, porque `kithDato` ya es Allo.",
   "fix": "Fusionar los dos onChange en uno: `if tapped { hapticos.tap(); if phase == .buscar { withAnimation(.smooth) { phase = .caraACara } } }`. Borrar `revealCount`, o usarlo como `trigger` del destello del revelado. Corregir el comentario a «Allo con cifras tabulares».",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "No existe el momento \"Kith está investigando\". Tras sellar, solo hay un odómetro (\"Kith está buscando entre N personas\") y luego hasta unos 13 s con el sobre latiendo en la isla y el texto fijo \"Preparando tu primer café\" (líneas 134-158 y 231-236). No se ve ningún paso real (leer tu perfil en Nova, buscar en tu comunidad, elegir persona), así que no hay ilusión de trabajo ni sensación de algo hecho a medida, y la espera parece un cuelgue.",
   "fix": "Sustituir `cuenta` por un `InvestigandoView` que vaya en un VStack bajo la isla (no con `.position`). Lista de 4 pasos con icono que pasa de spinner a check (`Image(systemName: \"checkmark.circle.fill\")`, `.contentTransition(.symbolEffect(.replace))`), texto blanco `.kithTexto(17, .semibold)` y un `Haptics.golpeSuave` por cada check. Cada paso depende de un evento real, con un mínimo de unos 700 ms. (1) \"Leyendo tu perfil de Nova\" se marca al resolver `peticion`; si `r.usuario.novaImportado` es false, usar el copy \"Leyendo tu carta\" para no mentir. (2) \"Entendiendo qué buscas: \\(modelo.resumenBusca)\". (3) \"Buscando en \\(r.usuario.comunidades.first ?? \"tu comunidad\")\" con el `OdometroView` en línea a `size: 34` hasta `r.candidatos`. (4) \"Eligiendo a una persona para ti\" se marca cuando vuelve `app.intentar { try await $0.propuestas() }`. El contenedor va con `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, sin fondo blanco. Con Reduce Motion, los checks aparecen sin animación. Añadir un timeout (unos 20 s): si se supera, pasar a `.listo` con el copy \"Te avisamos en cuanto la encontremos\".",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "Todo el texto va en `Theme.noche` sobre el fondo azul: `titulos` (línea 104), `cuenta` (156), `OdometroView` (cuyo color por defecto es `Theme.noche`) y `error` (174, 178). Contradice \"blue backgrounds, white text\", y en azul el texto noche se ve apagado y sin marca.",
   "fix": "Cambiar `.foregroundStyle(Theme.noche)` por `.foregroundStyle(Theme.textPrimary)` (blanco) en `titulos` (que ya usa 30 heavy, apto para blanco sobre #1193FF) y en `cuenta`; pasar `OdometroView(..., color: Theme.textPrimary)`. El texto pequeño (\"Preparando...\", de 15 medium) sube a `.kithTexto(16, .semibold)` o va dentro de un chip con `kithGlass`, por el contraste de 3,2:1. Añadir una sombra suave `Theme.noche.opacity(0.25), radius 8` en los titulares para separarlos de las burbujas.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "La isla falsa (líneas 61-62 y 161-169) es una `Capsule` negra fija de 126×37 en `y = max(8, arriba - 48)`. En iPhones con notch (top inset de 47) pinta una píldora negra más alta que el notch, que asoma por debajo. En el SE (inset de 20) aparece una mancha negra sobre la barra de estado. El sobre vuela hacia `islaY + 18.5` también en esos modelos, donde no hay isla. Es el mismo problema de robustez que pidió arreglar en la bienvenida.",
   "fix": "Detectar la isla con `arriba >= 51 && UIDevice.current.userInterfaceIdiom == .phone`. Con isla, usar la cápsula; sin isla, no pintarla y hacer que el sobre salga por arriba (`sobreY = -y0 - altoSobre`, `.easeIn`) con un fundido. Extraer `IslaGeometria` (y, alto 37, ancho 126, `existe`) a un helper compartido con `WelcomeView`, que hoy duplica `max(8, arriba - 48)`, para que ambas pantallas casen en todos los tamaños.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "Cuando falla la red, `secuencia()` pone `app.sinServidor = true` (línea 223). RootView inserta entonces `AvisoSinServidor` como `safeAreaInset(.top)` con fondo `Theme.accentAlt`. Eso aumenta `fuera.safeAreaInsets.top`, de modo que la isla falsa (`arriba - 48`) y los títulos bajan unos 60 pt: aparece una píldora negra en mitad de la pantalla, con el aviso duplicado (franja y tarjeta de error).",
   "fix": "Calcular la posición de la isla desde la ventana (`UIApplication.shared.connectedScenes...keyWindow?.safeAreaInsets.top`), no desde el GeometryReader afectado por el inset. Otra opción es no poner `app.sinServidor = true` aquí y dejar solo `errorEnvio`. Además, en RootView, ocultar `AvisoSinServidor` mientras `EnvioView` está activo.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "La carta que se pliega (`cartaGrande`, líneas 125-132) es una `ResumenCarta`, que ya trae fondo `Theme.noche` con radio 14, metida dentro de otro rectángulo blanco con `.padding(10)` y el mismo radio 14. Resultado: un marco blanco con esquinas interiores que no casan (el radio interior debería ser 14 - 10). Son los \"bordes raros\" que mencionó Ángel. Además, `cartaAlto` es fijo (unos 288 pt) y el contenido no se recorta: con Dynamic Type el texto se sale del papel, y al plegar con `scaleEffect(y:)` se aplasta.",
   "fix": "Rediseñar la carta como una sola pieza: papel blanco `RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)` con el texto en `Theme.noche` (sin la ventanilla noche interior), o bien la ventanilla noche sin el marco blanco. Nunca las dos a la vez. Añadir a `ResumenCarta` un parámetro `papel: Bool` en lugar de envolverla. Poner `.clipShape(...)` y `.fixedSize(horizontal: false, vertical: true)` y quitar la altura fija. Para plegar, usar `rotation3DEffect` por tercios o desvanecer el texto antes de escalar (el umbral de 2,2 ya lo hace, pero conviene bajar el contenido a `opacity 0` antes del primer pliegue).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift (PasoCarta, dependencia del envío)",
   "problem": "Antes del envío sigue el paso \"Abre tu carta. / Toca el sello.\" (líneas 16-95 del extracto de PasoCarta) con un latido infinito, y luego hay que pulsar \"Enviar mi carta\" o \"Firmar con Apple\". Son dos o tres toques que Ángel pidió quitar: la carta debe enviarse directamente.",
   "fix": "Eliminar el estado `fuera`/`abrir()` y `TrasAbrirCarta`. Al llegar a `.carta`, mostrar `ResumenCarta` ya abierta durante 1,2 s como confirmación, con los botones de firma visibles desde el principio (`modelo.cartaAbierta = true` en `onAppear`). Si ya hay sesión (`app.token != nil`), poner `enviando = true` automáticamente al terminar `regla`, sin botón intermedio.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift (RootView, traspaso tras EnvioView)",
   "problem": "El traspaso a la primera propuesta es un corte seco: `app.paso = .listo` (EnvioView, línea 236) y RootView cambia el fondo a `Theme.background` (noche #03192E, línea `.background((app.paso == .listo ? Theme.background : Theme.azul)...)`). Durante el `.animation(.smooth)` aparece un fogonazo negro entre el azul y la pestaña Hoy. No hay continuidad entre el sobre de la isla y la propuesta.",
   "fix": "Cambiar el fondo raíz a `FondoKith(fondo: .propuestas)` (o `Theme.azul`) en todos los pasos. Para la continuidad: al terminar, el sobre sale de la isla (lo inverso de `entrarEnIsla`: `islaGolpe` y luego `sobreY` hacia el centro) y se usa `matchedGeometryEffect` o un `app.sobreEntrante = true` que `ProposalsView` lea para hacer entrar la primera tarjeta desde arriba. También vale un `.transition(.asymmetric(insertion: .opacity.combined(with: .scale(0.96))))` en `MainTabView` con un `Haptics.confirmar`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "La tarjeta de error (líneas 171-184) es un rectángulo blanco sólido (`.background(Color.white, in: .rect(cornerRadius: 28))`) con texto noche. Es justo la \"tarjeta blanca\" que se pidió eliminar, y además se posiciona con un `y` absoluto (`y0 + altoSobre/2 + 150`) que se solapa con el sobre en un SE o con texto grande.",
   "fix": "Usar `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` con fondo `Theme.noche.opacity(0.35)` y texto `Theme.textPrimary` en `.kithTexto(17, .semibold)`. El \"Volver a mis respuestas\" va en blanco. Colocarla en el VStack inferior (`.frame(maxHeight: .infinity, alignment: .bottom)` y `.padding(.bottom, abajo + 16)`), no con `.position`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "El layout usa posiciones absolutas: `y0 = height * 0.42`, `cuenta` en `y0 + altoSobre/2 + 120`, títulos con `padding(.top, arriba + 40)` y `anchoSobre` fijo de 280. En un SE (375×667) y con Dynamic Type grande, el título, el sobre y el contador se pisan. `.padding(.horizontal, 0)` (línea 89) no hace nada.",
   "fix": "Usar `anchoSobre = min(280, geo.size.width - 2 * Theme.margin - 20)`. Organizar `titulos`, el hueco del sobre y la cuenta en un VStack con `Spacer`s y medir el centro del hueco con `onGeometryChange`, como hace `WelcomeView.fijarHueco`, en lugar de usar `y0` fijo. Borrar `.padding(.horizontal, 0)`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "La subida a la isla se queda corta como clímax: el sobre se escala a 0,1 (28 pt) hacia una isla de 126 pt, se desvanece en 0,2 s y la isla solo crece un 25 %. No hay \"absorción\" ni reacción de la isla (no se expande en ancho como una Live Activity), que es lo que más le gusta a Ángel.",
   "fix": "En `entrarEnIsla`, animar la cápsula a una isla expandida (`frame(width: 126 → 200, height: 37 → 44)` con `.spring(duration: 0.45, bounce: 0.35)`) que muestre dentro un mini `KithArtwork(mark: .drop)` blanco y el texto \"Enviada\" (`.kithTexto(13, .semibold)`, blanco sobre negro, donde el contraste sí pasa). Después contraerla y dejarla latiendo con un punto `Theme.accent` mientras se investiga. Que el sobre se estire hacia arriba (`scaleEffect(x: 0.6, y: 1.2)`) justo antes de entrar, para dar sensación de succión, y acompañar con `PatronAnillos.shared.crecer(duracion: 0.6)`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "Se pinta `FondoKith(fondo: .bienvenida)` dos veces: AltaView (línea 42) ya lo tiene debajo y EnvioView añade otro (línea 64). Son dos shaders Metal a 30 fps en el momento más animado de la app, y el fondo no cambia aunque cambie la fase (de escribir a buscar).",
   "fix": "Quitar el `FondoKith` de EnvioView o, mejor, pasar a `FondoKith(fondo: .faro)` con `.transition(.opacity)` cuando empieza la investigación. Así el cambio de burbujas marca que Kith está buscando, y el de AltaView desaparece con `enviando`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "`FondoKith.desenfoque = 10` (línea 67) difumina tanto las burbujas que en el envío se ve un azul casi plano. Ángel pidió \"blurrear un poquito menos para que se vean bien\".",
   "fix": "Bajar `static let desenfoque: CGFloat = 6`. Si algún texto pierde legibilidad, añadir un token `Theme.veloTexto = Theme.noche.opacity(0.12)` como overlay solo detrás de los bloques de texto, no de toda la pantalla.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/ObjetosMarca.swift (PosoView, sello del sobre)",
   "problem": "El sello `PosoView` pinta el símbolo con `LinearGradient([Theme.accent, Theme.noche])`, es decir, en dos tintas. La regla del logo es una sola tinta (ningún elemento azul). Además, el doc de `OdometroView` dice \"Martian Mono\", que ya no se usa.",
   "fix": "Usar `KithArtwork(mark: .symbol).fill(Theme.noche)`, en una tinta. Corregir el comentario a \"Allo con cifras tabulares (kithDato)\".",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift",
   "problem": "Copy y comentarios desactualizados o fríos. El comentario de cabecera dice \"Poso lo sella\" (Poso ya no existe). El copy \"Kith está buscando entre / N / personas.\" es impersonal, y \"Preparando tu primer café\" no explica qué pasa. Con Reduce Motion, el único feedback es \"Tu carta ya va de camino.\" y luego el número.",
   "fix": "Actualizar el comentario. Usar copy cercano: el título \"Tu carta ya va de camino.\" y, en la investigación, \"Leyéndote…\", \"Buscando a quien puedas ayudar\" y \"Ya está: tienes café esta semana\". Anunciar cada paso con `AccessibilityNotification.Announcement(...).post()` para VoiceOver.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/DatosFinalesView.swift",
   "problem": "Este archivo es código muerto: ninguna vista lo referencia (el nombre se pide en `PasoNombre`). Además rompe la marca: usa `.system(.title, design: .rounded)` y `.system(estilo)` en lugar de Allo, campos blancos sobre fondo `Color.white.opacity(0.94)`, todo el texto en `Theme.noche`, `error = Theme.noche` (los errores no se distinguen aunque existe `Theme.error`), un círculo `Theme.accent` sobre fondo azul que es casi invisible y previews en `.dark`.",
   "fix": "Borrar el archivo, ya que no se usa y confunde a otros agentes. Si se quiere conservar, sustituir `titulo/cuerpo` por `.kithDisplay`/`.kithTexto`, poner los campos en `kithGlass` con texto blanco, usar un error con `Theme.errorSobreNoche` sobre un chip noche, usar `PrimaryButtonStyle(sobreClaro: true)` y quitar `.preferredColorScheme(.dark)` de las previews.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift (AltaRaiz)",
   "problem": "El cargador que se ve al reabrir con sesión (líneas 9-14) es un `ProgressView().tint(Theme.noche)` suelto sobre el azul, sin texto. Es un estado de carga pobre justo antes del envío o la reanudación.",
   "fix": "Usar `.tint(Theme.textPrimary)` y añadir debajo \"Recuperando tu carta…\" en `.kithTexto(17, .semibold)` blanco, o reutilizar la isla latiendo de EnvioView.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "La lista de Quedadas no pinta ningún fondo: el ScrollView (l.19-50) queda sobre el `Theme.background` noche que pone RootView (KithApp.swift:41, `app.paso == .listo ? Theme.background`). Es la pestaña que se ve negra en vez de azul, al contrario que Hoy (`.kithFondo(.propuestas)`) y Kith (`.kithFondo(.red)`).",
   "fix": "Tras `.padding(.bottom, 24)` del ScrollView añade `.scrollContentBackground(.hidden)`, `.foregroundStyle(Theme.textPrimary)` y `.kithFondo(.faro)`; es el fondo de café/encuentro y no se repite con Hoy ni con Kith. Ponlo dentro del NavigationStack, en el ScrollView, igual que NetworkView.swift:40-41. Para que el pull-to-refresh se vea sobre el azul, añade `.tint(.white)` al ScrollView.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "El detalle no tiene fondo propio: al hacer push sale el fondo noche del sistema (dark scheme). La barra fija «Proponer» lleva además `.background(Color(.systemBackground))` (l.141), que en modo oscuro es una franja negra pegada abajo. Así toda la pantalla de elegir sitio y hora se ve negra.",
   "fix": "Al ScrollView del body (l.24) añade `.kithFondo(.match)` y `.foregroundStyle(Theme.textPrimary)` (el comentario de la l.3 ya la llama «04 Match»). En botonProponer quita `.background(Color(.systemBackground))` y pon un degradado de tokens que deje ver las burbujas: `.background { LinearGradient(colors: [Theme.accent.opacity(0), Theme.accent.opacity(0.85)], startPoint: .top, endPoint: .bottom).ignoresSafeArea() }`. Si prefieres el efecto de cristal, envuelve el botón en `.kithGlass(in: Capsule())` con padding de 6.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "Los botones principales de esta pantalla usan `.kithPrimary` (Theme.accent con texto noche): «Proponer · …» (l.135) y «Confirmar» (l.99). Sobre FondoKith, que también es #1193FF, el botón queda azul sobre azul y no se distingue: la siguiente acción no se ve. El spinner usa `Theme.onAccent`.",
   "fix": "Cámbialos a `.buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))`, como hacen WelcomeView/AltaView: botón noche con texto blanco, que se lee bien sobre el azul. Pasa el ProgressView a `.tint(.white)`. Revisa también `.kithPrimary` en el vacío y en SinServidorView si se reutilizan aquí.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "El tint global es `Theme.accent` (KithApp.swift:12), así que en el detalle el chevron de volver de la barra de navegación y el botón «Volver a la propuesta de Kith» (l.84-86, `.foregroundStyle(Theme.accent)`) salen azul sobre azul y no se ven. Además la barra inline pone su material oscuro al hacer scroll.",
   "fix": "En el body del detalle añade `.toolbarBackground(.hidden, for: .navigationBar)` y `.tint(.white)`. En el botón de volver pon `.foregroundStyle(Theme.textPrimary)` y `.font(.kith(.subheadline, .bold))`, envuelto en `.padding(.horizontal, 14).kithGlass(in: Capsule())` para que tenga área de toque de pastilla.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "LocalCard (l.262) y HoraChip (l.288) usan los tokens de la paleta noche: sin elegir, `Theme.surface` (#0A2A47 opaco, bloques casi negros sobre el azul); elegido, `Theme.azul`, que es justo el color del fondo, así que la opción elegida se pierde. Encima la tinta elegida es noche y la no elegida `Theme.cielo`/`textSecondary`.",
   "fix": "Invierte el esquema. Sin elegir: `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, texto `Theme.textPrimary` y secundarios en blanco `.semibold` (barrio, «min para los dos»). Elegido: `.background(Color.white, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, tinta `Theme.noche`, check `checkmark.circle.fill` en `Theme.accent` y `.shadow(color: Theme.noche.opacity(0.2), radius: 16, y: 8)`. Haz lo mismo en HoraChip con `Theme.cornerRadius`. Cambia `.sensoryFeedback(.selection…)` por `Haptics.elegir` y quita el comentario «Martian Mono» (l.269), que está desfasado.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "problem": "QuedadaFila (l.422) y QuedadaAnterior (l.460) son tarjetas opacas `Theme.surface`: rectángulos azul-noche sobre el fondo azul, que es justo lo que el fundador llama «fondos negros». Sus iconos (`person.2.fill` en `Theme.accent`, l.457) y el chevron `textSecondary` no se ven sobre azul.",
   "fix": "Cambia `.background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))` por `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`. Pon los títulos en `Theme.textPrimary` y los secundarios en blanco con `.font(.kith(.subheadline, .semibold))` (la regla de contraste: blanco solo en semibold o mayor). Icono y chevron en `Theme.textPrimary.opacity(0.85)`. Añade `.entradaKith(Double(i) * 0.06)` escalonado, como ConnectionRow en NetworkView. Para que respondan al toque, envuelve las filas en NavigationLink con `.buttonStyle(.softPlain)` en lugar de `.plain`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "No hay tokens de tinta para contenido sobre el azul. Por eso las vistas de Quedadas reutilizan `Theme.textSecondary`/`bruma` (#B4C6D9), `Theme.line`, `Theme.surface2` y `Theme.accent`, que están pensados para noche y sobre #1193FF dan ~1,6-2:1. Pasa en las etiquetas de sección («En curso», «Anteriores», l.61-66), en los subtítulos «Con …», en «Sitio, a mitad de camino», en «Hora», en el pie de la propuesta, en «Para romper el hielo» (`Theme.bruma`, MeetupComponents l.295) y en los textos de cancelada/conectados.",
   "fix": "Añade a Theme: `static let tintaSobreAzul = Color.white` (solo semibold o mayor), `static let tintaSobreAzulSuave = Theme.noche` (5,6:1 para texto pequeño), `static let trazoSobreAzul = Color.white.opacity(0.35)` y `static let trazoSobreAzulActivo = Color.white`. Después sustituye en Meetups/*: `Theme.textSecondary` por `Theme.tintaSobreAzul` + `.semibold` si es ≥15 pt, o por `Theme.tintaSobreAzulSuave` si es <15 pt regular. `Theme.bruma` en «Para romper el hielo» pasa a `Theme.tintaSobreAzul` + `.semibold`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "problem": "En PasosQuedada (l.73-96) los puntos hechos y el actual son `Theme.accent`, el halo es `Theme.accent.opacity(0.25)`, los pendientes `Theme.surface2` y las líneas `Theme.line`/`Theme.accent`: sobre azul o cristal el progreso es invisible. Los iconos usan `.font(.system(size:))`, que se salta Allo y Dynamic Type. Además el detalle no muestra esta línea de pasos, que es la mejor forma de enseñar «qué toca ahora».",
   "fix": "Puntos hechos y actual en `Color.white` con el símbolo en `Theme.accent`; pendientes en `Theme.trazoSobreAzul`; líneas activas en `Theme.trazoSobreAzulActivo`; halo en `Color.white.opacity(0.3)`, que con Reduce Motion desactivado puede latir con un `.phaseAnimator` de escala 1→1,15. Iconos con `.font(.kith(.caption2, .bold))`. Títulos en `Theme.tintaSobreAzul` (actual `.bold`, resto `.semibold` con opacidad 0,8). Inserta `PasosQuedada(actual: PasoQuedada(q))` bajo el título en `confirmed`, `arrived` y `chooser` del detalle.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "Al confirmar falta la recompensa. `act()` (l.212-219) solo hace `withAnimation(.snappy) { quedada = q }`: pasar de propuesta a confirmada no tiene vibración de éxito, ni sello, ni transición del ticket. Es el momento más dopamínico de Quedadas y ahora es un simple cambio de vista.",
   "fix": "En el body añade `.sensoryFeedback(.success, trigger: quedada?.estado) { antes, ahora in antes != .confirmada && ahora == .confirmada }`. En `confirmed(q)` superpón al QuedadaHero un sello `Image(\"SelloKith\")` (o `PosoView(size: 72)`) que entre con `.transition(.scale(scale: 1.6).combined(with: .opacity))` y `.spring(duration: 0.45, bounce: 0.35)`, con `.rotationEffect(.degrees(-8))` en la esquina superior derecha del ticket y `Haptics.sello`. Con Reduce Motion, solo opacidad. Pon `.contentTransition(.numericText())` en la cuenta atrás.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/PropuestaKith.swift",
   "problem": "`.sensoryFeedback(.success, trigger: quedada.yoAcepto == true)` (l.69) vibra en cualquier cambio del Bool, también de true a false, que es un falso éxito. En la propuesta, «Cambiar» y «Aceptar» pesan lo mismo (HStack 50/50, l.54-61) aunque Aceptar es la acción principal. Tras aceptar, el aviso «Has aceptado…» se queda en texto pizarra sin ningún cambio visual.",
   "fix": "Usa `.sensoryFeedback(.success, trigger: quedada.yoAcepto) { _, nuevo in nuevo == true }`. Deja Aceptar a ancho completo con `SoftPressStyle(base: .kithPrimarySobreClaro)` y baja Cambiar a un botón de texto debajo (`.font(.kith(.subheadline, .semibold))`, `.foregroundStyle(Theme.azul700)`, `minHeight: Theme.minTouch`). Así hay una sola acción clara. Si `yoAcepto == true`, muestra una fila con `checkmark.seal.fill` en `Theme.accent` y «Aceptado · falta la otra persona», con `.symbolEffect(.bounce, value: quedada.yoAcepto)`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "El estado vacío (l.68-83) usa `.kithSecondary`, que es cristal con borde `Theme.line` (#1F4D78), un trazo sucio sobre el azul, y el subtítulo va en `textSecondary`, ilegible sobre azul. La carga usa CargandoSobre (un sobre) en una pantalla de tickets, mientras Kith usa esqueletos (FilaFantasma).",
   "fix": "Pon el botón con `SoftPressStyle(base: .kithPrimarySobreClaro)` como en NetworkView l.80, y el subtítulo con `.font(.kithTexto(16, .semibold))` en `Theme.tintaSobreAzul`. Anima `DosTazas(size: 88, juntas:)` de false a true en onAppear con `.spring(bounce: 0.4)` y `.entradaKith(0.1)`. Para cargar, sustituye CargandoSobre por un TicketView fantasma: `TicketView { Color.clear.frame(height: 150) } abajo: { Color.clear.frame(height: 76) }` con `.redacted(reason: .placeholder)` y `.opacity(0.5)`, o mueve FilaFantasma a Components y reutilízalo.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "El héroe de la próxima quedada se abre con `.contentShape(.rect).onTapGesture` (l.30-31) y lleva botones dentro. No hay respuesta visual ni háptica al pulsarlo, VoiceOver no lo anuncia como botón y, si tocas cerca de un botón, se disparan dos acciones. La cabecera es solo «Quedadas», sin dato de estado, cuando Hoy sí tiene subtítulo con la cuenta atrás.",
   "fix": "Añade `.accessibilityAddTraits(.isButton)` y `.accessibilityAction { path = [proxima.id] }` al QuedadaHero. Da feedback de pulsación con `@GestureState` + `.scaleEffect(pulsado ? 0.98 : 1)` y `Haptics.pulsar`, o quita el onTapGesture y deja solo el botón del talón. En la cabecera añade `Text(subtitulo).font(.kithTexto(15, .semibold))` con «Tu próximo café, \\(Formato.cuentaAtras(proxima.hora) ?? \"por cerrar\")» o «\\(enCurso.count) en curso», igual que la cabecera de ProposalsView.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "problem": "El ticket blanco de QuedadaHero/PropuestaKithCard (TicketView) queda plano sobre el fondo de burbujas: no tiene sombra ni profundidad. El estado «Esperando a que confirme» (l.340-345) es una cápsula `Theme.hielo` del tamaño de un botón, que parece un botón desactivado. La pregunta para romper el hielo (l.293-302) va suelta, sin contenedor.",
   "fix": "Añade al TicketView, en QuedadaHero y en PropuestaKithCard, `.shadow(color: Theme.noche.opacity(0.22), radius: 28, x: 0, y: 14)` y `.entradaKith()`. Sustituye la cápsula de espera por un HStack sin fondo: `Image(systemName: \"hourglass\").symbolEffect(.pulse)` y `Text(\"Esperando a que confirme\").font(.kithTexto(15, .semibold)).foregroundStyle(Theme.pizarra)`, a `minHeight: Theme.minTouch`. Mete la pregunta en `.padding(18).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` con la etiqueta en `Theme.tintaSobreAzul` semibold.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "La jerarquía de títulos es incoherente: «Esperando a que llegue» va a 24 pt (l.177) y el resto a 34. El título de página «Cita para dos» (l.153) repite el encabezado del ticket (MeetupComponents l.265). Cancelada (l.32-38) y Conectados (l.182-187) son solo texto, con `.kithSecondary` y sin el momento de celebración de «Ya sois kith».",
   "fix": "Usa `.kithDisplay(34, .heavy, relativeTo: .largeTitle)` en todos los títulos de estado. En confirmada cambia el título por algo propio, como «Tenéis café» con el subtítulo `Formato.cuentaAtras` en `.kithDato(17, .semibold)`. En cancelada añade `DosTazas(size: 72, juntas: false)` y el botón «Ver la tirada de esta semana» (`app.selectedTab = .propuestas`) con `.kithPrimarySobreClaro`. En conectados anima `DosTazas(juntas: true)` con `.sensoryFeedback(.success, …)` y pon el botón «Ir a tus kith» en `.kithPrimarySobreClaro`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "En el selector, MapaLocales se recorta con `.clipShape(.rect(cornerRadius: Theme.cardRadius))` (l.110), sin estilo continuous y sin borde, así que el mapa claro choca con las tarjetas de cristal. Las etiquetas «Sitio, a mitad de camino» y «Hora» son de 14 pt medium en `textSecondary`, poco jerárquicas y de bajo contraste.",
   "fix": "Usa `.clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` y añade `.overlay(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).strokeBorder(Color.white.opacity(0.6), lineWidth: 1))` y la misma sombra noche del ticket. Las etiquetas de sección pasan a `.font(.kithTexto(15, .bold)).foregroundStyle(Theme.tintaSobreAzul)` con `.padding(.top, 8)`.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "The Quedadas list has no FondoKith, so it shows the dark night background from KithApp.swift:41 (Theme.background, #03192E). It is the only main tab apart from Yo that does not use the blue background. ProposalsView uses .kithFondo(.propuestas) and NetworkView uses .kithFondo(.red).",
   "fix": "Add .kithFondo(.match) (or add a new KithFondo case .quedadas reusing the Match image and shader index 2) on the ScrollView, next to .toolbar(.hidden, for: .navigationBar). Add .scrollContentBackground(.hidden) so nothing paints over it.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "The coffee detail screen also has no FondoKith, so it is black/navy. The bottom 'Proponer' bar uses .background(Color(.systemBackground)), which draws an opaque black strip because the app forces .preferredColorScheme(.dark).",
   "fix": "Add .kithFondo(.match) to the ScrollView in body. In botonProponer, remove .background(Color(.systemBackground)). On iOS 26 put the button in .safeAreaBar(edge: .bottom). On older iOS keep .safeAreaInset and use a gradient fade: .background(LinearGradient(colors: [Theme.azul.opacity(0), Theme.azul], startPoint: .top, endPoint: .bottom).ignoresSafeArea()). The button style becomes .kithPrimarySobreClaro (night on blue): the current .kithPrimary is blue on blue.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "On blue, LocalCard and HoraChip break. When selected they paint Theme.azul, which is the same colour as the background, so the selected item disappears. When not selected they paint Theme.surface (#0A2A47), so dark cards sit on the bright blue. Their secondary text is Theme.textSecondary or Theme.cielo, which is unreadable on #1193FF.",
   "fix": "In LocalCard (lines 236-266) and HoraChip (lines 270-294), use Color.white with Theme.noche ink and a Theme.accent checkmark when selected. When not selected, use .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)) with Theme.textPrimary in semibold. Replace the Theme.cielo and Theme.textSecondary sub-lines with Theme.textPrimary at .opacity(0.9) in .semibold. Add one token to Theme.swift, e.g. `static let tintaSuaveSobreAzul = Color.white.opacity(0.88)`, and use it everywhere for secondary text on blue. Keep .isSelected.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "problem": "QuedadaFila and QuedadaAnterior use .background(Theme.surface): opaque navy cards, not the glass style the brand asks for. In the compact PasosQuedada, Theme.accent dots and lines vanish on blue, and Theme.surface2 / Theme.line look like dark smudges. The person.2.fill icon in Theme.accent is also invisible on blue.",
   "fix": "Replace .background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius)) with .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)) in both rows. In PasosQuedada, add a `sobreAzul` mode, or switch tokens: done/current = Color.white, pending = Color.white.opacity(0.35), and the current-step halo = white.opacity(0.3). Add those as Theme tokens (e.g. Theme.pasoHecho, Theme.pasoPendiente). Use Theme.textPrimary for the icon.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift + MeetupDetailView.swift",
   "problem": "Small secondary text on blue uses Theme.textSecondary (bruma #B4C6D9) at 14-16pt regular, which is about 1.9:1 on #1193FF. This affects: the section labels 'En curso'/'Anteriores', 'Con <rol>', 'Sitio, a mitad de camino', 'Hora', the helper paragraphs, the empty-state body and 'Para romper el hielo' (Theme.bruma). It fails WCAG and the brief's rule that only large or semibold white text goes on blue.",
   "fix": "Use Theme.textPrimary (or the new Theme.tintaSuaveSobreAzul) at weight .semibold for every secondary label on blue. Section labels: .font(.kithTexto(15, .semibold)), white, with .accessibilityAddTraits(.isHeader). In QuedadaHero line 295, replace Theme.bruma with the same token.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "No live updates in the detail. In state .llegado the screen says 'Esperando a que llegue' but never polls, so 'Los dos habéis llegado' never shows until you leave and come back. The same applies to 'Has aceptado, falta la otra persona' and 'Esperando a que confirme'. There is no .refreshable either, so the demo can get stuck on a stale state.",
   "fix": "Add .refreshable { await cargar() }. Add a polling task keyed on state: .task(id: quedada?.estado) { while esperando(quedada), !Task.isCancelled { try? await Task.sleep(for: .seconds(4)); await cargarSilencioso() } }. Use app.intentar(silencioso: true) so failures do not raise alerts. esperando = .llegado && !otroLlegado, or .propuesta && (yoAcepto == true || propuestaPorMi == true). Update with withAnimation(.snappy) and fire Haptics.confirmar when it changes.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "The emotional peak (the coffee gets confirmed) has no confirmation moment. act() swaps quedada silently. Proponer, Confirmar and the other person accepting give no success haptic and no animation: the screen just cuts from the picker to 'Cita para dos'. The only success feedback is PropuestaKithCard's .success when yoAcepto flips.",
   "fix": "In body, add .sensoryFeedback(.success, trigger: quedada?.estado) { old, new in new == .confirmada && old != .confirmada }. Wrap the state switch in a .transition(.asymmetric(insertion: .scale(0.96).combined(with: .opacity), removal: .opacity)) keyed by .id(q.estado). On reaching .confirmada, play a one-shot DosTazas toast that animates from juntas: false to true (PatronAnillos.shared.reproducir() for the haptic), and replace the title with 'Hecho. Os veis <Formato.cuando>'. Respect accessibilityReduceMotion (opacity only). Also post an AccessibilityNotification.Announcement('Quedada confirmada').",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "When the other person proposes (q.estado == .propuesta, not by me, not by Kith), two primary actions compete. 'Confirmar' (.kithPrimary) sits inline, and the sticky 'Proponer sitio y hora' bar is also visible, with the whole map, locations and hour pickers below. The user cannot tell which one to press, and the flow takes more taps than needed.",
   "fix": "Treat it like the Kith proposal. Show a PropuestaKithCard-style ticket (title 'Te propone') with Aceptar/Cambiar, and only show picker(q) when cambiando == true. Update mostrandoSelector so it is false in this case: `!(q.estado == .propuesta && (q.propuestaPorKith || q.propuestaPorMi != true) && !cambiando)`. The bottom bar then appears only while actively changing.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "Loading never ends on a non-network error. If app.intentar returns nil for quedadas (decode or server error), quedadas stays nil and CargandoSobre spins forever. CargandoSobre is also the envelope motif the founder said does not work here.",
   "fix": "In cargar(), on a nil result set `quedadas = quedadas ?? []` and set an @State `fallo = true`. Show a glass error block: 'No hemos podido cargar tus quedadas' plus a .kithPrimarySobreClaro 'Reintentar' button. Replace CargandoSobre with 2-3 skeleton glass rows (QuedadaFila placeholder + .redacted(reason: .placeholder) + a shimmer that is disabled under Reduce Motion), or DosTazas breathing.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "Same problem in the detail: if cargar() fails, 'Abriendo la quedada' (envelope) loads forever with no retry or back hint.",
   "fix": "Track a `fallo` @State. When intentar returns nil and quedada == nil, show a message and a 'Reintentar' button (.kithPrimarySobreClaro) that calls cargar(). Replace CargandoSobre with a skeleton of the ticket: TicketView with .redacted(reason: .placeholder).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "The confirmed state repeats 'Cita para dos' twice: the page title (line 153) and the ticket header (QuedadaHero line 265). When the coffee is not today, it also shows a 'He llegado' secondary button (lines 158-161), which contradicts the copy and invites a wrong action days early.",
   "fix": "Change the page title to the when, e.g. Text(Formato.cuando(q.hora) ?? \"Cita para dos\") or 'Os veis \\(Formato.cuentaAtras(q.hora) ?? \"pronto\")'. Remove the else branch with the 'He llegado' button, or show it only when the start is within ±90 min or in demo mode (gate on the demo flag already in Models/AppModel), so the demo still works.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "Cancelled and connected states are dead ends. Cancelada shows two lines and no action. Conectados shows 'Ya sois kith / Está en tus kith.' with a glass .kithSecondary button and no celebration, even though the name is now revealed.",
   "fix": "Cancelada: add DosTazas(juntas: false) and a .kithPrimarySobreClaro 'Ver la tirada de esta semana' button → app.selectedTab = .propuestas. Conectados: show PersonAvatar plus the name (as in QuedadaAnterior) and DosTazas(juntas: true) with a spring entrance (.entradaKith()). Use the copy 'Ya sois kith. ¿Lo presentas a alguien?' with a primary button (.kithPrimarySobreClaro) 'Ver en tus kith' and a secondary 'Presentar' leading to Presentaciones.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "The picker is too much work. hora starts as nil when the coffee is .eligiendo, so the user must tap a location and an hour before 'Proponer' enables. horas() is a hardcoded list (today 18:30, tomorrow 9:00...) that ignores the user's franjas (Logic/Franjas.swift). If q.hora is not one of the generated slots, no chip looks selected yet the button says 'Proponer · <that time>'.",
   "fix": "Preselect the first slot: `if hora == nil { hora = q.hora ?? Self.horas().first?.iso }`. Build the slots from the user's franjas (Franjas.momentos hour/minute for the next 5 days, keeping only the user's ids). If q.hora is not in the list, prepend it, so the selected chip is always visible. The happy path becomes one tap: Proponer.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "'Volver a la propuesta de Kith' uses .foregroundStyle(Theme.accent): blue text that is invisible on the blue background. Choosing a location gives no haptic (only HoraChip vibrates), and the map is a static picture: tapping a pin does nothing.",
   "fix": "Make the back link Theme.textPrimary semibold, or better a glass capsule (.buttonStyle(.softPlain) + .kithGlass(in: Capsule())). Add .sensoryFeedback(Haptics.elegir, trigger: localId) to the location list. Make MapaLocales selectable: Map(initialPosition:, selection: $localId) with .tag(local.id) on each Marker, and allow tap hit-testing, while still disabling pan/zoom via interactionModes: [].",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "The hero ticket in the list navigates through .onTapGesture on the whole card, which also contains real Buttons (calendar, cómo llegar). VoiceOver does not announce it as a button and it has no activation action. It also has no press feedback. NavigationLink rows use .buttonStyle(.plain), which gives no press scale and no haptic.",
   "fix": "For QuedadaHero in the list: add .accessibilityAddTraits(.isButton), .accessibilityAction(named: \"Abrir quedada\") { path = [proxima.id] } and a light scale on press (wrap the top half in a Button with .buttonStyle(.softPlain) instead of using onTapGesture). For the rows, replace .buttonStyle(.plain) with .buttonStyle(.softPlain) (SoftPressStyle) to get the press-down and Haptics.pulsar.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "problem": "In QuedadaHero, the waiting states ('Esperando a que confirme', 'En tu calendario') are drawn as hielo capsules exactly like buttons. They look tappable but do nothing (a false affordance). The countdown (Formato.cuentaAtras) is computed once and never updates.",
   "fix": "Render waiting states as a status line, not a capsule: an HStack with a pulsing Circle in Theme.azul700 (phaseAnimator, static under Reduce Motion) and the text 'Esperando su sí · te avisamos'. 'En tu calendario' becomes a Label with checkmark.circle.fill, no background. Wrap the countdown in TimelineView(.periodic(from: .now, by: 60)) and add .contentTransition(.numericText()).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "problem": "QuedadaAnterior rows (past coffees, the person now revealed) are not tappable and lead nowhere. Users expect to open the person.",
   "fix": "Wrap each row in a Button (.buttonStyle(.softPlain)) that sets app.selectedTab = .red and opens that conexion (reuse the AppModel deep-link pattern used by quedadaAbierta, e.g. app.kithAbierto = conexion.id). Add a chevron.right in Theme.textPrimary.opacity(0.7).",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "The empty state has a single action rendered as .kithSecondary glass, so it is weak. The copy 'Ver la tirada de esta semana' uses the old 'tirada' wording. Nothing animates and nothing invites action.",
   "fix": "Use .buttonStyle(.kithPrimarySobreClaro) with the copy 'Ver tu café de esta semana'. Animate DosTazas from juntas: false to true on appear (spring, disabled under Reduce Motion) and add .entradaKith(0.1) to the text block. Body copy in white semibold: 'Cuando digáis que sí los dos, tu café aparece aquí.'",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupsView.swift",
   "problem": "The list title is a plain Text inside the ScrollView with the navigation bar hidden. It does not collapse, and content scrolls under the Dynamic Island with no scroll-edge treatment once the background is blue.",
   "fix": "Keep the custom title but add .accessibilityAddTraits(.isHeader). Apply .scrollEdgeEffectStyle(.soft, for: .top) on iOS 26 (guarded with #available), or on older iOS a top safeAreaInset with a Theme.azul→clear gradient so text does not collide with the status bar.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Meetups/PropuestaKith.swift",
   "problem": "After 'Aceptar', the ticket only swaps text. The other person's acceptance ('La otra persona ya ha aceptado') is a plain small label with no motion. The .kithSecundarioClaro buttons (SecundarioSobreClaro) only change opacity on press: no scale and no haptic, unlike the primary.",
   "fix": "When yoAcepto becomes true, animate the 'Aceptar' button turning into a check (withAnimation(.spring(bounce: 0.4)), symbolEffect(.bounce) on checkmark.circle.fill). Show otroAcepto as a pill with person.fill.checkmark and a .pulse symbol effect. In ObjetosPantallas.swift, wrap SecundarioSobreClaro in SoftPressStyle(base:) or add scaleEffect(0.97) plus .sensoryFeedback(Haptics.pulsar) to match PrimaryButtonStyle.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "problem": "llegar() gives no feedback when the server does not move the state to .llegado: the user taps 'He llegado', the spinner stops and nothing happens. The busy state only shows inside the hero. The standalone secondary button has no spinner.",
   "fix": "After act, if the state did not change, show an inline message under the button: 'No hemos podido marcar tu llegada. Prueba otra vez.' in Theme.textPrimary semibold, plus .sensoryFeedback(.error, trigger: falloLlegada). On success, fire Haptics.confirmar before presenting EncounterFlowView (Haptics.confirmarAhora(), because the view changes).",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "Pantalla negra. EventView se abre con navigationDestination desde ProposalsView, y la app fuerza .preferredColorScheme(.dark). El kithFondo(.propuestas) de la raíz no llega a la vista de destino, así que el modo evento sale sobre el fondo negro del sistema. Además usa piezas pensadas para noche: kithCard (noche al 72 %), Theme.textSecondary (bruma) y EventBanner con Theme.surface.",
   "fix": "Añadir `.kithFondo(.faro)` (o `.background { FondoKith(fondo: .faro) }`) al ScrollView, junto con `.scrollContentBackground(.hidden)` y `.toolbarBackground(.hidden, for: .navigationBar)`. Poner `.foregroundStyle(.white)` en el VStack. Cambiar `.kithCard()` por `.padding(18).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, sin la capa noche. Pasar el texto secundario de Theme.textSecondary a `.white.opacity(0.9)` en semibold. En EventBanner, cambiar `.background(Theme.surface, in: .capsule)` por `.kithGlass(in: Capsule())`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "El fondo se dibuja dos veces en el momento clave. EncounterFlowView ya pinta FondoKith(fondo: .match) en las fases revelado y valoración, y RevealView vuelve a poner su propio FondoKith(fondo: .match) debajo. Son dos TimelineView con el shader Metal a 30 fps más dos desenfoques a pantalla completa justo durante la animación del revelado: puede haber tirones en iPhones antiguos. Además, al pasar a la valoración el fondo de RevealView desaparece con un fundido y el dibujo de burbujas da un salto.",
   "fix": "Quitar la línea `FondoKith(fondo: .match)` del ZStack de RevealView y dejar un único fondo en EncounterFlowView. Si hace falta en las previews, añadir `.kithFondo(.match)` solo dentro de `#Preview`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "Entre el tap físico y la respuesta del servidor (hasta 30 s de reintentos) no pasa nada en pantalla, salvo un ProgressView dentro del botón (y solo si se había pulsado «Estamos juntos») y un texto de estado de 13 pt. El tap es el pico del producto: el háptico hapticos.tap() suena, pero la interfaz no lo celebra. Tampoco hay háptico ni movimiento cuando el tap falla.",
   "fix": "Pasar `encounter.tapped` a FaceToFaceView. Cuando sea true: llamar a `DosTazas(juntas: true)` con un muelle `.spring(duration: 0.35, bounce: 0.45)`, encender un destello blanco (`Circle().fill(.white).blur(radius: 34)`, igual que en RevealView.tazas) y sustituir el texto por un estado grande en blanco: «¡Hecho! Esperando a su iPhone…» con `.kithDisplay(22, .bold)`. Si `status` acaba en el mensaje de fallo, añadir `.sensoryFeedback(.error, trigger: status) { _, s in s?.hasPrefix(\"No ha llegado\") == true }` y un temblor con el mismo keyframeAnimator que usa la Brujula. Al empezar cada intento de tap, poner `status = nil` en tap(), justo después de `tapping = true`, para que no se quede el error anterior.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "El revelado contradice lo que acaba de pasar. Teléfono y correo aparecen siempre tapados con BarraTapada, cuyo texto de VoiceOver dice «Tapado. Se sabe al acabar el café», pero el café ya ha acabado. El texto de abajo («Teléfono y correo: en la app, solo si…») también confunde. Encima, el revelado no enseña la cara ni las iniciales de la persona, aunque Conexion.otra trae fotoUrl: el comentario del código habla de «la foto», pero no se pinta.",
   "fix": "Quitar las dos FilaTicket de Teléfono y Correo y la línea de texto (orden 5). Encima de «Era …» añadir `PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 96).aparece(visible, orden: 0, reduceMotion: reduceMotion, muelle: true)`. Con ello, la secuencia tazas → destello → cara → nombre queda alineada con el golpe háptico en TiempoRevelado.nombre. Si se quiere mencionar el contacto, usar una sola línea: «Su contacto ya está en Tus kith.»",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "La servilleta es una tarjeta blanca con esquinas de 14 pt sin estilo continuo, girada -0,8°. Es justo lo que el fundador critica: tarjeta blanca con bordes raros y fuera de estilo. No usa Theme.cardRadius y no comparte lenguaje con el resto de la app (contenido en blanco sobre el azul).",
   "fix": "Quitar `.background(Color.white, in: .rect(cornerRadius: 14))` y `.rotationEffect(-0.8)`. Poner el contenido directamente sobre el azul: «Era» con `.kithTexto(20, .semibold)`, el nombre con `.kithDisplay(44, .heavy)`, ambos en `.white`, y el papel en `.white` con `.kithTexto(17, .semibold)` (contraste 3,2:1, así que nada de pesos finos). La pregunta «Empieza por aquí» va en un bloque `.padding(16).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`. Las FilaTicket que queden (Dónde, Cuándo) se pasan a blanco: la etiqueta en `.white.opacity(0.85)` semibold en vez de Theme.pizarra, y el divisor en `Color.white.opacity(0.25)` en vez de Theme.hielo.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "«Guardar en mis kith» engaña y añade un toque de más. La conexión ya queda guardada en el servidor cuando /api/tap devuelve .conectados; el botón solo lleva a la valoración. El cierre son tres toques (Guardar → Sí/No → se cierra), cuando el fundador pide menos botones.",
   "fix": "Juntar la valoración con el revelado. Cuando `visible`, debajo de la pregunta mostrar «¿Os ha servido?» y dos chips en blanco (No / Sí) que llamen a `app.intentar { try await $0.valorar(...) }` y cierren con `dismiss()`. Añadir un botón de texto «Ahora no» que también cierre. Con esto desaparece la fase `.valoracion` de EncounterFlowView. Si se prefiere mantener dos pasos, cambiar el texto a «Seguir», porque ya está guardado.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "En RatingView, «No» y «Sí» tienen el mismo estilo (kithPrimarySobreClaro, noche) y no muestran cuál se ha elegido. Tras pulsar, solo se ve un pequeño crecimiento del sello y se cierra sin confirmación. Si la llamada falla, app.intentar escribe errorMessage, pero la alerta está en RootView y no se ve mientras hay un fullScreenCover abierto: el error se pierde en silencio o salta después, fuera de contexto. El título usa `.kith(.largeTitle, .bold)` en noche, mientras el resto pide blanco sobre azul.",
   "fix": "«Sí» con `.kithPrimarySobreClaro` y «No» con `.kithSecundarioClaro`. Añadir `.accessibilityAddTraits(sent == x ? .isSelected : [])` y, al elegir, sustituir los botones por «Gracias, lo tendremos en cuenta» en blanco durante 0,6 s antes de onDone, con `.sensoryFeedback(.success, trigger: sent)` en lugar de `.selection`. Usar `app.intentar(silencioso: true)`, porque la valoración es opcional y no merece una alerta. Pasar el texto a `.white`, con `.kithDisplay(34, .heavy)` para el título.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "`.foregroundStyle(Theme.noche)` está forzado en todo el flujo: Buscar, cara a cara, revelado y valoración. El texto queda en noche sobre el azul brillante, en contra de la marca («contenido en blanco sobre el azul»). Los textos pequeños («Cuando estéis cara a cara…» a 13 pt y «Juntad la parte de arriba…» a 14 pt) van en peso regular; al pasarlos a blanco no llegarían al contraste mínimo. El botón de cerrar es un círculo blanco opaco con aspa noche que pesa visualmente.",
   "fix": "Cambiar `.foregroundStyle(Theme.noche)` de la línea 68 por `.foregroundStyle(.white)`. Subir los textos pequeños a `.kithTexto(15, .semibold)`, o meterlos en una cápsula `kithGlass(in: Capsule())`. En el botón de cerrar, cambiar `.background(Color.white, in: .circle)` + Theme.noche por `.foregroundStyle(.white).kithGlass(in: Circle())`. Dentro de la Brujula, mantener noche y azul700, porque van sobre el disco blanco.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "Demasiados toques y estados que se pierden. Primero hay que pulsar «Estoy aquí» aunque ProposalsView ya sepa por geocerca que estás en el evento (app.estaEnEvento). `checkedIn` es @State: al volver atrás y entrar de nuevo, se reinicia y pide check-in otra vez. Tras el match hay que pulsar «Acercaos y haced tap», que espera a la red sin ningún indicador (solo se desactiva el botón).",
   "fix": "En `.task`: `if app.estaEnEvento(evento) { await checkin() }` para registrar la llegada sola, y dejar el botón solo como alternativa. Guardar los eventos con check-in en AppModel (por ejemplo `var checkinEventos: Set<String>`) en vez de en @State. En el botón del match, mostrar `if abriendo { ProgressView().tint(.white) } else { Label(...) }`. Opcionalmente, abrir el encuentro directamente al hacer match si hay quedadaId, tras un retardo corto de 1,2 s para celebrar.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "Los hápticos y el movimiento del agitar no informan del resultado. Cada intento suena con un `.impact(.heavy)` igual, y no hay respuesta distinta cuando hay match y cuando no. El match aparece con `.scale` dentro de un ScrollView sin desplazarse hasta él. El aviso «Nadie ha agitado a la vez» se queda para siempre. Las filas de «Te conviene aquí» parecen tarjetas pero no se pueden tocar: callejón sin salida. Si la sala está vacía, no hay estado vacío.",
   "fix": "Añadir `.sensoryFeedback(.success, trigger: match?.propuesta?.id)` y `.sensoryFeedback(.warning, trigger: noMatch) { _, n in n }`. Envolver en ScrollViewReader y llamar a `proxy.scrollTo(\"match\", anchor: .top)` al recibirlo. Borrar `noMatch` a los 3 s con un `.task(id: noMatch)`. Mostrar las filas de la sala sin aspecto de tarjeta (glass plano, sin chevron) o hacerlas tocables. Si `sala.isEmpty` tras el check-in, poner «Aún no hay nadie que te encaje aquí. Agita cuando tengas a alguien cerca».",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "Si falta el permiso de Dispositivos cercanos, el texto manda a Ajustes pero no hay botón: el usuario tiene que salir de la app y volver. En modo .encuentro sin par conectado y sin quedada, «Estamos juntos» no aparece y solo se ve «Buscando el otro iPhone…» sin límite de tiempo ni salida. El título «Estáis en la misma mesa.» no encaja con un encuentro en un evento o en la calle.",
   "fix": "En FindView, cuando `encounter.finder.permisoDenegado`, añadir `Button(\"Abrir Ajustes\") { UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) }.buttonStyle(.kithSecundarioClaro)`. En FaceToFaceView, si a los 15 s `!encounter.link.isConnected`, mostrar la ayuda «Abrid Kith los dos en esta pantalla y acercad los iPhone». Si hay quedada, el título se queda como está; si no, usar «Ya estáis cara a cara.»",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "El revelado celebra poco para ser el pico de dopamina: un único destello blanco y una ficha que aparece a escalones. No usa la Dynamic Island, la animación que más le gusta al fundador, ni la gota de la marca. VoiceOver anuncia el nombre, pero no lleva el foco al nombre.",
   "fix": "Al pasar a `.fundidos`, soltar `KithArtwork(mark: .drop)` desde la parte superior del área segura (la Dynamic Island), con offset y.from = -safeAreaTop y `.spring(duration: 0.5, bounce: 0.35)`. Que caiga hasta el punto de fusión de las tazas y explote en 8 a 12 burbujas blancas (Circle con opacity y escala por keyframeAnimator, solo transform y opacidad). Con Reduce Motion, solo fundido. Añadir `@AccessibilityFocusState var foco: Bool` en el nombre y ponerlo a true en anunciar().",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "Al pasar de cara a cara al revelado, el fondo cambia de `.faro` a `.match` con un if/else. El shader salta de índice de golpe (cambia la colocación de las burbujas) en el mismo instante del revelado. Además hay dos `.onChange(of: encounter.tapped)` duplicados.",
   "fix": "Usar un único `FondoKith(fondo: isFinal ? .match : .faro)` con `.animation(.smooth(duration: 0.8), value: isFinal)`, o mantener `.faro` en todo el flujo para que el fondo no salte. Juntar los dos onChange de `encounter.tapped` en uno: `if tapped { hapticos.tap(); if phase == .buscar { withAnimation(.smooth) { phase = .caraACara } } }`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Encounter/EncounterFlowView.swift",
   "problem": "La Task de llegar() no se guarda ni se cancela: si cierras en menos de 1,2 s, cambia la fase de una vista que ya se ha ido. Si no hay quedada, el encabezado deja un Text vacío. Si no hay rol, el título dice «Buscando» como si fuera un nombre. El comentario de `cifra` todavía menciona Martian Mono.",
   "fix": "Guardar `@State private var llegadaTask: Task<Void, Never>?`, asignarla en llegar() y cancelarla en onDisappear. Poner `if !header.isEmpty { Text(header) }`. Cambiar el título por defecto a «Tu café de hoy». Actualizar el comentario a «Allo con cifras tabulares (kithDato)».",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "La coreografía no cuadra con el háptico. TiempoRevelado.pulsos [0; 0,35; 0,7] no coincide con el brindis visual: las tazas llegan a juntarse hacia los 0,55 s con el muelle de 0,55 s, y se funden en `fundido` = 0,55. No hay pulso exactamente en el choque de las tazas. Además, hapticos.tap() y revelado() pueden solaparse si el servidor responde muy rápido.",
   "fix": "En HapticsEncuentro, cambiar `TiempoRevelado.pulsos` a [0; 0,25; TiempoRevelado.fundido] para que el tercer pulso, el más fuerte, coincida con el choque y el destello. En ceremonia(), si `hapticos?.desdeUltimoPulso < .milliseconds(250)`, esperar la diferencia antes de lanzar revelado().",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Components/ObjetosPantallas.swift",
   "problem": "SecundarioSobreClaro solo cambia la opacidad al pulsar: no se hunde, no vibra y no se atenúa cuando está desactivado. No es coherente con PrimaryButtonStyle ni con SoftPressStyle. El fondo hielo destaca demasiado sobre el azul de FondoKith. BarraTapada lleva siempre el texto de VoiceOver «Se sabe al acabar el café», aunque se use en otros contextos. CargandoSobre sigue usando el sobre (SobreView), que el fundador quiere quitar, y TicketView pinta trozos blancos opacos (las tarjetas blancas criticadas).",
   "fix": "Devolver en `kithSecundarioClaro` un `SoftPressStyle(base: SecundarioSobreClaro())` y, dentro del estilo, usar `.kithGlass(in: Capsule())` con `.foregroundStyle(.white)` en vez de Theme.hielo con noche. Añadir a BarraTapada `var etiquetaAccesible = \"Tapado. Se sabe al acabar el café\"`. Cambiar en CargandoSobre `SobreView(ancho: 220, abre: 0)` por `KithArtwork(mark: .drop).fill(.white).frame(width: 64, height: 80)` respirando igual, y la tinta por defecto a `.white`. En TicketView, poner la opción `cristal: Bool` que use `kithGlass(in: TrozoTicket(...))` en lugar de `Color.white`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Event/EventView.swift",
   "problem": "La pista de accesibilidad «También puedes tocar para simular el gesto» se lee también en Release, en un iPhone real, donde tocar simula el agitado sin explicarlo. El icono usa `.font(.system(size: 44))`, que no escala con Dynamic Type, y el título «Agita para descubrir» sale antes del check-in, cuando todavía no se puede agitar.",
   "fix": "Poner el texto en `.accessibilityHint(\"Toca para buscar a quien ha agitado contigo\")`, válido en las dos versiones. Para el icono, usar `.font(.kithDisplay(44, .regular, relativeTo: .largeTitle))` (Allo con símbolo SF). Mostrar «Agita para descubrir» solo si `checkedIn`; antes, «¿Estás en \\(evento.nombre)?».",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "Aceptar ahora mismo es un anticlímax roto. responder() lanza la tarjeta hacia arriba (offset -1000, opacidad 0) mientras espera a la red. Si el servidor devuelve .aceptada, la devuelve a su sitio con un muelle (líneas 223-226) y aparece la frase pasiva \"Has aceptado el café...\". El usuario ve la carta irse y volver. La vibración (aceptadas += 1, línea 213) suena antes de saber si ha ido bien. Tampoco hay vibración de error ni aviso a VoiceOver, y la tarjeta aceptada se queda en pantalla: hay que deslizar a mano a la siguiente.",
   "fix": "Rehacer la secuencia como momento cumbre. (1) Al pulsar: Haptics.sello con .sensoryFeedback(Haptics.sello, trigger: aceptadas) y la tarjeta encoge con .scaleEffect(0.96) en .spring(duration:0.3,bounce:0.3). No sale volando. (2) Cuando vuelve nueva.estado == .aceptada: overlay del sello que cae (PosoView escalando de 1.4 a 1 con rotación de -8° a 0) y texto blanco \"Enviado. Si dice que sí, os avisamos.\", .sensoryFeedback(.success) y AccessibilityNotification.Announcement(\"Café aceptado\").post(). Tras 0,9 s, withAnimation(.snappy) { pagina = siguiente pendiente }. (3) Si falla: .sensoryFeedback(.error) y un shake (offset x con keyframeAnimator, ±8 pt), sin teletransportes. Mover aceptadas += 1 después del await. Opcional, muy en la línea de lo que pide el fundador: sacar la cápsula de la isla de EnvioView.isla(y:) a un componente reutilizable IslaKith (Views/Components) y hacer que la tarjeta en miniatura entre en la isla al aceptar (\"enviado\").",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "Al deslizar hacia arriba se puede aceptar un café sin querer. deslizarArriba() es un simultaneousGesture sobre la tarjeta, y la carta lleva dentro un ScrollView vertical (SobreCarta, línea 158 de ProposalCard). En un iPhone SE o con Dynamic Type grande, al hacer scroll para leer la carta el dedo sube más de 140 pt y se dispara responder(acepta: true). Además el gesto no se descubre (no hay pista) y no tiene acción para VoiceOver.",
   "fix": "Quitar el ScrollView interno: la carta nueva tiene que caber sin scroll, y el porqué largo va en la hoja. Si se queda el gesto, que solo arranque desde una zona de agarre o el botón, que el umbral vibre al cruzarlo (.sensoryFeedback(Haptics.elegir, trigger: arrastre < -140)) y que el fondo de la tarjeta se tiña con Theme.cielo según el progreso. Añadir .accessibilityAction(named: \"Aceptar el café\") { ... } y .accessibilityAction(named: \"Pasar\"). Si no da tiempo hoy, desactivar el gesto (lo más seguro para la demo).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "El sobre de SobreCarta es justo lo que el fundador dice que no funciona. Forro noche (negro sobre el azul), carta blanca con radios que no encajan (forro 20, carta 14 con un margen de 12: no son concéntricos, por eso los \"bordes raros\"), .clipShape(Rectangle()) que corta en seco la carta desplazada, un frente blanco que tapa 92 pt de contenido, BordeV en cielo de 3 pt y un sello Poso de 64 pt encima del texto. Es una tarjeta blanca sobre azul, contra la regla de que no haya cartas blancas.",
   "fix": "Sustituir SobreCarta por una tarjeta \"Kith\" de cristal: VStack con el contenido en blanco sobre .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)), con un borde interior de 1 pt en .white.opacity(0.35) y la sombra Theme.noche.opacity(0.18), radio 24, y = 12. Arriba a la izquierda un sello pequeño KithArtwork(mark: .drop) a 28 pt de una sola tinta, no PosoView a 64 pt. Rol en .kithDisplay(28,.heavy) blanco, subtítulo en .kithTexto(16,.semibold) blanco a 0.85, y el porqué en .kithDisplay(20,.bold) blanco. Sin ScrollView ni frente ni solapa. Borrar SolapaAbierta, FrenteSobre y BordeV.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "Si falla la carga, Esta semana se queda cargando para siempre. cargar() solo asigna semana si intentar devuelve algo, así que con error semana sigue en nil y CargandoSobre respira sin fin. No hay reintento, ni pull-to-refresh, ni recarga al volver a la pestaña o a primer plano: un match que llega mientras miras otra pestaña no aparece.",
   "fix": "Añadir @State var fallo = false: si intentar devuelve nil, fallo = true y se muestra un estado de error en blanco sobre el azul (\"No llegamos a Kith. Vuelve a intentarlo.\" y Button(\"Reintentar\") con .kithPrimarySobreClaro, que vibra con Haptics.confirmar). Añadir .refreshable { await cargar() } al contenedor y recargar en .onChange(of: scenePhase) a .active y al volver a la pestaña con .onChange(of: app.selectedTab).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "La tirada no se ve como un mazo premium. Cada tarjeta ocupa todo el ancho (containerRelativeFrame) y las siguientes no asoman, así que no se percibe que hay 3. El indicador es texto plano \"1 de 3\" en 13 pt. Pasar de página no vibra ni se anima, y las tarjetas cargadas no tienen entrada: .entradaKith(0.12) está en `contenido`, y la entrada se gasta con el estado de carga.",
   "fix": "Usar .contentMargins(.horizontal, 28, for: .scrollContent) con LazyHStack(spacing: 12) para que asome la siguiente, y .scrollTransition { c, f in c.scaleEffect(f.isIdentity ? 1 : 0.92).rotationEffect(.degrees(f.value * 3)).opacity(f.isIdentity ? 1 : 0.55) }. Cambiar el texto por tres cápsulas (la activa 22×6 blanca, las demás 6×6 blanco a 0.4, la aceptada con check) animadas con .spring y con .accessibilityValue(\"\\(actual+1) de \\(n)\"). Añadir .sensoryFeedback(Haptics.elegir, trigger: pagina). Llevar .entradaKith(Double(i)*0.08) a cada tarjeta dentro del ForEach (con enumerated) para la entrada escalonada.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "La carta casi no despierta curiosidad ni deja ver la reciprocidad. Solo muestra el rol, el nivel con la distancia, una barra tapada, el porqué y \"Te aporta\". Faltan leAportas (lo que tú das, el centro del producto), comunidad/otro.comunidad, sector, la cita verificada y la pregunta para romper el hielo. Todo eso existe en el modelo Propuesta/Ficha y solo se ve en la hoja.",
   "fix": "Añadir una franja de pistas en chips de cristal con texto blanco semibold: sector, la comunidad en común (\"Los dos en <comunidad>\") y la distancia. Debajo, dos columnas \"Te aporta\" / \"Le aportas\" con AporteTexto en estilo cristal. Un adelanto de la pregunta difuminado (Text(pregunta).blur(radius: 6) con la etiqueta \"Para romper el hielo · se abre al aceptar\"): curiosidad sin trampas. Usar el asset AvatarCiego con BarraTapada en lugar de \"Con:\" solo. Sin porcentajes: si encajeMutuo existe, como mucho un medidor de 3 tazas.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "Los colores no siguen las reglas de marca sobre azul. AporteTexto es una cápsula hielo con tinta noche, \"Ver el porqué\" va en azul700 sobre blanco y el subtítulo en pizarra: todo pensado para la tarjeta blanca. Al pasar a cristal sobre azul, el texto pequeño en blanco a 14 pt regular no llega al contraste (unos 3,2:1).",
   "fix": "En la carta de cristal: chips con .kithGlass(in: Capsule()) y texto .kithTexto(15,.semibold) blanco. Etiquetas pequeñas (\"Os juntamos porque\", \"Te aporta\") en .kithTexto(14,.bold) blanco a 0.9. \"Ver el porqué\" como cápsula de cristal con chevron, en .kithTexto(15,.semibold) blanco, minTouch 44, sin el hack .padding(.vertical,-10). Si hace falta, añadir en Theme.swift tokens como Theme.textoSobreAzul = .white y Theme.textoSobreAzulSuave = .white.opacity(0.85), para no repartir opacidades por las vistas.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "Pasar es irreversible y no da ninguna señal. El botón X (círculo blanco de 56 sin texto) quita la propuesta al instante, sin vibración y sin deshacer. En una tirada de solo 3 por semana, un toque sin querer cuesta caro. El X blanco sobre azul pesa tanto como la acción principal.",
   "fix": "Hacer el X un círculo de cristal (.kithGlass(in: Circle())) con icono blanco y .buttonStyle(.softPlain). Al pasar: Haptics.golpeSuave, la tarjeta sale hacia abajo y aparece 4 s un toast de cristal \"Pasada · Deshacer\". Retrasar la llamada responder(acepta:false) hasta que se cierre el toast, o hasta pasar de página. Con VoiceOver, el toast se anuncia.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "El estado aceptado es un callejón sin salida pasivo: la frase \"Has aceptado el café. Te avisamos si la otra persona también.\" en noche 16, sin icono, sin animación y sin nada que hacer después.",
   "fix": "Sustituirlo por una cápsula de cristal con un checkmark dibujado (Image(systemName:\"checkmark.circle.fill\").symbolEffect(.bounce, value: aceptada)) y el texto \"Enviado · esperando su sí\" en blanco semibold, más un LiveDot que late (ya existe en TiradaComponents). Si quedan pendientes, añadir un botón secundario \"Siguiente\" que haga scroll a la siguiente.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/MatchView.swift",
   "problem": "La celebración del match es floja y está desincronizada. .sensoryFeedback(.success, trigger: juntos) suena en el instante en que se pone juntos = true (onAppear), no cuando las tazas chocan (1,7 s después). Los textos van en Theme.noche sobre el azul, en contra de la regla del blanco. No hay estallido ni segundo latido. \"Ahora no\" es un botón sin estilo, sin hundido ni vibración.",
   "fix": "Separar el choque: @State var choque = 0. En onAppear: withAnimation(.spring(duration:1.2,bounce:0.25)) { juntos = true }, luego Task { try? await Task.sleep(for:.seconds(1.15)); choque += 1 }. Engancharlo con .sensoryFeedback(Haptics.sello, trigger: choque) y un .success 0,2 s después. Añadir un estallido de 12 gotas KithArtwork(mark: .drop) en blanco con keyframeAnimator (escala 0 → 1 → 0, desplazamiento radial) desde el punto de choque, solo sin Reduce Motion. Título \"Os toca un café.\" en .kithDisplay(36,.heavy) blanco y cuerpo en .kithTexto(17,.semibold) blanco. \"Ahora no\" con .buttonStyle(.softPlain) en blanco. Anunciar con AccessibilityNotification.Announcement(\"Match. Os toca un café\").",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Proposals/MatchView.swift",
   "problem": "La pantalla salta al cargar la quedada. DosTazas cambia de 104 a 76 y el título de 36 a 30 cuando llega propuestaKith, y el botón \"Elegir sitio y hora\" se cambia por el ticket. Todo se mueve en plena celebración.",
   "fix": "Reservar el hueco desde el principio: mientras quedada == nil && propuesta.quedadaId != nil, mostrar un placeholder del ticket del mismo alto con .redacted(reason:.placeholder) y shimmer. Dejar fijo el tamaño de las tazas (88) y del título (32), o animar el cambio solo después del choque.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "La cabecera y el final van en Theme.noche sobre el azul (.foregroundStyle(Theme.noche), línea 51), en contra de la regla del blanco. La cuenta atrás va en .kithTexto(15,.medium): en blanco no pasaría el contraste.",
   "fix": "Cambiarlo por .foregroundStyle(.white). Poner la cuenta atrás en una cápsula de cristal: .kithDato(15,.semibold) blanco con un icono \"clock\" y .kithGlass(in: Capsule()), alto 32. En el final, título blanco 26 heavy, cuerpo 17 semibold blanco a 0.9, y \"Ver mis quedadas\" como está.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "El estado de carga sigue siendo el sobre (CargandoSobre) con \"Preparando tu café\". Es el motivo del sobre, que se va a quitar, y no le dice al usuario qué está haciendo Kith.",
   "fix": "Sustituirlo por un esqueleto de la nueva tarjeta de cristal (mismo tamaño, .redacted(reason:.placeholder) y un shimmer que recorre el cristal cada 1,6 s, quieto con Reduce Motion) y una línea que rota con contentTransition(.opacity): \"Leyendo tu carta\" → \"Buscando en la red\" → \"Eligiendo a tres\". Así parece que Kith investiga, en línea con lo que pide el fundador.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalCard.swift",
   "problem": "PorQueSheet obliga a más toques y no sigue el estilo. Fondo claro Theme.niebla con texto noche, y no se puede aceptar desde la hoja: lees el porqué, cierras y luego pulsas aceptar.",
   "fix": "Poner .presentationBackground { FondoKith(fondo: .propuestas) } con los bloques en .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius)) y texto blanco semibold. Añadir un pie fijo con .safeAreaInset(edge: .bottom) y Button(\"Aceptar el café\") con .kithPrimarySobreClaro, que cierra la hoja y llama a onAnswer(true): pasar un cierre onAceptar a PorQueSheet. El bloque \"Para romper el hielo\" puede quedarse en Theme.noche (contraste alto).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/TiradaComponents.swift",
   "problem": "EventHeroCard y EventChip meten bloques oscuros u hielo sobre el azul de Hoy. EventHeroCard es Theme.noche y es justo lo \"negro\" que se queja el fundador. AporteChip no se usa en ningún sitio (código muerto).",
   "fix": "EventHeroCard: .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style:.continuous)) con texto blanco y el botón \"Ver quién hay\" con .kithPrimarySobreClaro. EventChip: cápsula de cristal con texto blanco semibold. Borrar AporteChip.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Proposals/MatchView.swift",
   "problem": "EventoAvisoSheet usa presentationBackground(Theme.surface), un azul noche casi negro, y un círculo accent a 0.18 con textSecondary: no es el fondo azul de marca.",
   "fix": "Usar .presentationBackground { FondoKith(fondo: .faro) }, el icono blanco sobre un círculo de cristal, título .kithDisplay(24,.heavy) blanco, cuerpo .kithTexto(17,.semibold) blanco, y botón .kithPrimarySobreClaro en lugar de .kithPrimary. Añadir .sensoryFeedback(.success) al presentarse.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "EventBanner (lo usa EventView) usa Theme.surface (cápsula oscura) y textSecondary: otro fondo negro sobre azul.",
   "fix": "Cápsula .kithGlass(in: Capsule()), punto LiveDot en vez de Circle accent y texto blanco .kithTexto(15,.semibold).",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "La salida de la tarjeta usa un offset fijo de -1000 y rotación a mano en vez de transiciones. Las tarjetas que salen no se quitan con una .transition, sino con un salida = nil después del await.",
   "fix": "Usar .transition(.asymmetric(insertion: .scale(0.95).combined(with:.opacity), removal: .move(edge:.top).combined(with:.opacity))) sobre los elementos del ForEach. Para la salida al pasar: removal .offset(y: 80) más .opacity con .spring(duration:0.45,bounce:0.1). Así sobra el estado salida.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/ProposalsView.swift",
   "problem": "El final de la tirada empuja fuera de la app (bien hecho) pero no da un siguiente paso valioso cuando no hay match, y DosTazas se queda quieto.",
   "fix": "Añadir una cuenta atrás grande hasta el lunes en .kithDato(40,.semibold) blanco con contentTransition(.numericText()), y un CTA secundario ético: \"Mientras, presenta a dos de tus kith\" que lleve a la pestaña Kith (app.selectedTab = .red) con .kithSecundarioClaro. Animar DosTazas(juntas:) de separadas a juntas al aparecer, como en MatchView.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Proposals/Sellos.swift",
   "problem": "SelloEncontradoConNova (solo en modo demo) usa hielo y azul700: es una pastilla clara dentro de la carta y no casa con el cristal. CitaVerificadaView es una tarjeta blanca con barra azul.",
   "fix": "Restilar SelloEncontradoConNova como cápsula de cristal con texto blanco .kithTexto(13,.bold) e icono \"checkmark.seal.fill\". Mantener el texto, porque muestra que el matching viene de Nova, pero no usarlo nunca como marca (\"by Nova\"). CitaVerificadaView: fondo .kithGlass, barra blanca y texto blanco semibold, para usarla también en la carta como pista.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "La barra de pestañas es un TabView de iOS 17 con cuatro `.tabItem` iguales (Hoy, Quedadas, Kith, Yo), en las líneas 134-147. No hay una barra para todo y otra aparte para la persona, ni barras que se expandan ni que se minimicen.",
   "fix": "Con `if #available(iOS 18, *)`, pasar a la API `Tab`: `Tab(\"Hoy\", image: \"KithPropuestas\", value: AppModel.Tab.propuestas) { ConServidor { ProposalsView() } }`, y lo mismo para Quedadas y Kith. Yo pasa a `Tab(\"Yo\", image: \"KithYo\", value: .yo, role: .search) { MeView() }`: en iOS 26 la pestaña con rol `.search` se separa en su propia burbuja de cristal a la derecha (la barra de la persona); en iOS 18 sale como la última pestaña. Añadir un ViewModifier `BarraKith26` con `if #available(iOS 26, *) { content.tabBarMinimizeBehavior(.onScrollDown).tabViewBottomAccessory { ProximoCafeBar() } }`. `ProximoCafeBar` es una cápsula con el café de esta semana (\"Jueves · 10:00 · 1 propuesta\" o \"Kith está buscando a tu persona…\"). Al pulsarla, `app.selectedTab = .propuestas` y `Haptics.elegir`. Al bajar con el scroll se encoge dentro de la barra y al subir se expande: son las barras que se expanden. Con `@Environment(\\.tabViewBottomAccessoryPlacement)`, enseñar la versión corta cuando esté `.inline`. Para iOS 17 se queda el `.tabItem` de ahora. Contrapartida: el rol `.search` es un uso no canónico. La alternativa es una barra propia (`GlassEffectContainer` con dos cápsulas, `.toolbar(.hidden, for: .tabBar)` y la pestaña activa con la etiqueta expandida mediante `glassEffectID`), pero cuesta más y es más arriesgada antes de la demo. Mantener `#if DEBUG DebugNav`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "Fondo negro o noche en la app principal. RootView pinta `Theme.background` (#03192E) cuando `paso == .listo` (línea 41), y en las pestañas o destinos sin `kithFondo` se ve noche o el negro del sistema. MeetupsView (pestaña Quedadas) no tiene fondo: su NavigationStack enseña systemBackground, que es negro porque se fuerza `.preferredColorScheme(.dark)`. Pasa lo mismo con EventView (un push desde Hoy), MeetupDetailView (un push) y SinServidorView.",
   "fix": "Línea 41: dejar siempre `.background(Theme.azul.ignoresSafeArea())`. Añadir `.kithFondo(.faro)` (o `.propuestas`) a la raíz del ScrollView de MeetupsView, `.kithFondo(.match)` a EventView y MeetupDetailView, y `.kithFondo(.datos)` a SinServidorView. Si no, que ConServidor aplique `.kithFondo` a `SinServidorView()`. Regla para todo el equipo: cada raíz de NavigationStack y cada `navigationDestination` lleva su propio `.kithFondo`, porque el fondo de RootView no se ve a través de los controladores de TabView y NavigationStack.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "Dependencias del tema que siguen en negro o noche: MeView usa `.background(Theme.background)` (línea 80) y `.presentationBackground(Theme.background)` (línea 51), y `Theme.surface` en tarjetas (líneas 30 y 166). Además, NetworkView:63 usa `.presentationBackground(Theme.background)`, MatchView:126 `.presentationBackground(Theme.surface)` y MeetupDetailView:141 `.background(Color(.systemBackground))`, que es negro, en la barra inferior de Proponer.",
   "fix": "MeView: `.scrollContentBackground(.hidden)` + `.kithFondo(.datos)` y quitar `Theme.background`. Las hojas pasan a `.presentationBackground { FondoKith(fondo: .datos) }`, como ya hace NetworkView:68. Cambiar las tarjetas `Theme.surface` por `kithGlass(in: .rect(cornerRadius: Theme.cardRadius))`, o por el nuevo token `Theme.cristalSobreAzul` (ver el token más abajo). MeetupDetailView:141: `.background(.ultraThinMaterial)` o `.kithGlass(in: Rectangle())` en lugar de `Color(.systemBackground)`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "PrimaryButtonStyle usa por defecto (`.kithPrimary`) una cápsula `Theme.accent` con texto noche. Ahora que todas las pantallas van sobre FondoKith azul, el botón principal es azul sobre azul y casi no se ve; por ejemplo, SinServidorView usa `.kithPrimary` (KithApp.swift:120). Además, desactivado usa opacity 0.4 sobre azul, que no se lee.",
   "fix": "Invertir el valor por defecto: `var sobreClaro = true`, es decir, noche con texto blanco, o mejor blanco con texto `Theme.azul700` para el efecto más dopamínico sobre el azul. Dejar `.kithPrimarySobreNoche` solo para los pocos sitios con fondo oscuro. Quitar el estado desactivado con opacidad y usar `Theme.noche.opacity(0.35)` con texto `.white.opacity(0.7)`. Revisar con grep `kithPrimary\\b` todas las llamadas (MeetupDetailView, SinServidorView…).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "El desenfoque de FondoKith es 10 pt (`static let desenfoque: CGFloat = 10`, línea 67) y el fundador pide que se vean más las burbujas. Además, en Aumentar contraste se superpone `Theme.cielo.opacity(0.35)` (línea 80): aclara el azul y baja aún más el contraste del texto blanco (ya está en unos 3,2:1).",
   "fix": "Bajar a `static let desenfoque: CGFloat = 6`, o hacerlo por fondo con `var desenfoque: CGFloat { fondo == .datos ? 8 : 5 }` (los formularios necesitan más calma que bienvenida o match). En contraste aumentado, cambiar el overlay por `Theme.noche.opacity(0.35)`, que oscurece el azul y sube el contraste del blanco. En el fallback de imagen, mantener `opaque: true`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "CardModifier (`.kithCard`, líneas 232-245) pinta `Theme.noche.opacity(0.72)` más un borde `Theme.line` (#1F4D78). Son tarjetas oscuras con bordes raros sobre el azul, justo lo contrario de \"contenido en blanco sobre el azul, sin tarjetas\". La usa EventView (líneas 48, 58 y 104). SecondaryButtonStyle también añade `strokeBorder(Theme.line)`, un borde navy sobre el cristal que se ve como un filo sucio.",
   "fix": "CardModifier: quitar el fondo noche y el `strokeBorder(Theme.line)`. Usar solo `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` y, para `highlighted`, `strokeBorder(.white.opacity(0.9), lineWidth: 1.5)`. SecondaryButtonStyle: quitar el `.overlay(Capsule().strokeBorder(Theme.line))`. Si hace falta borde, usar el nuevo token `Theme.lineaSobreAzul = .white.opacity(0.35)`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "Faltan tokens para contenido sobre azul y los que hay son de la paleta de noche. `textSecondary` es bruma (#B4C6D9), `textTertiary` #7F93AB, `surface`, `surface2` y `line` son navys, y `accentSoft` es #0B3358. Sobre #1193FF, bruma y textTertiary tienen un contraste de 2:1 o menos. Por eso las vistas meten `Color.white.opacity(...)` a mano (NetworkView:49, 84 y 151) en vez de tokens.",
   "fix": "Añadir un bloque de tokens sobre azul: `static let sobreAzul = Color.white`, `sobreAzulSecundario = Color.white.opacity(0.86)` (solo en semibold o más), `cristalSobreAzul = Color.white.opacity(0.16)`, `cristalSobreAzulFuerte = Color.white.opacity(0.24)`, `lineaSobreAzul = Color.white.opacity(0.35)` y `sombraSobreAzul = Theme.noche.opacity(0.18)`. Documentar que `textSecondary`, `textTertiary`, `surface`, `surface2` y `line` son solo para superficies noche (sheets oscuras) y marcarlos con `@available(*, deprecated, message: \"usa sobreAzul*\")` para que el compilador saque los sitios que quedan. Quitar los duplicados: `background` == `noche`, `accentAlt` == `cielo`, `azul700` == `accentDeep` y `textSecondary` repite el hex de bruma. Basta con alias (`static let background = noche`).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Components/Components.swift",
   "problem": "Chip usa `Theme.surface` (navy) + `strokeBorder(Theme.line)` sin seleccionar, y `Theme.cielo` con texto noche seleccionado: es un chip oscuro sobre el azul, contra la regla de \"chips en blanco\". Pill usa `Theme.azul.opacity(0.2)` con texto cielo: azul sobre azul, invisible. Tampoco exponen `.isSelected` a VoiceOver. Ahora mismo no se usan (cada pantalla se hace los suyos: HoraChip, EventChip, los chips de PasosAlta), así que no hay un componente único.",
   "fix": "Chip: sin seleccionar, `.foregroundStyle(Theme.sobreAzul)`, `.background(Theme.cristalSobreAzul, in: .capsule)`, `.overlay(Capsule().strokeBorder(Theme.lineaSobreAzul))`, fuente `.kith(.subheadline, .semibold)`. Seleccionado, fondo `.white` con texto `Theme.azul700` y un checkmark que entra con `.transition(.scale.combined(with: .opacity))`. Añadir `.accessibilityAddTraits(selected ? .isSelected : [])` y `.sensoryFeedback(Haptics.elegir, trigger: selected)`. Pill: `.foregroundStyle(.white)`, `.background(Theme.noche.opacity(0.28), in: .capsule)`. Después, migrar HoraChip y EventChip, y los chips del alta, a `Chip`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "`.tint(Theme.accent)` en toda la app (línea 12): el icono de la pestaña seleccionada, los toggles, los ProgressView y los enlaces salen en #1193FF sobre fondos #1193FF o sobre un cristal que lo transparenta, así que la pestaña activa apenas se distingue.",
   "fix": "Mantener `.tint(Theme.accent)` global para las sheets, pero aplicar en el TabView `.tint(Theme.tabActiva)`, con un nuevo token `static let tabActiva = Color.white` (o `Theme.noche` si en el dispositivo el cristal de iOS 26 se adapta a claro sobre el azul). Verificarlo en el simulador de iOS 26 y en iOS 17. En SinServidorView, `ProgressView().tint(Theme.onAccent)` pasa a `.tint(.white)` cuando el botón sea noche.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "SinServidorView pone el texto secundario en `Theme.textSecondary` (bruma, línea 112) sobre el azul, que no se lee, y no tiene fondo propio (cae al noche de RootView). AvisoSinServidor es una franja sólida `Theme.accentAlt` pegada arriba, que rompe el cristal.",
   "fix": "SinServidorView: `.foregroundStyle(Theme.sobreAzulSecundario)` con `.kithTexto(16, .semibold)`, `.kithFondo(.datos)` y `.buttonStyle(.kithPrimary)` ya invertido (noche/blanco). AvisoSinServidor: `.kithGlass(in: Capsule())`, con padding horizontal y `Theme.margin`, en vez de la franja cielo a todo el ancho. Mejor como cápsula flotante bajo la isla, en línea con el lenguaje del notch.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "Vocabulario de vibraciones duplicado e incoherente. PrimaryButtonStyle dispara `.impact(weight: .medium, intensity: 0.7)` al hundir (línea 202) y SecondaryButtonStyle `.impact(weight: .light, intensity: 0.6)`, mientras Haptics.swift define `pulsar` (0.4) para el hundido y `confirmar` (0.7) para soltar. Si un botón primario va envuelto en SoftPressStyle, vibra dos veces al pulsar.",
   "fix": "En los dos estilos, cambiar `.sensoryFeedback(...)` por `.sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }` y quitar la vibración de SoftPressStyle cuando la base ya es un estilo de marca (un `var vibrar = true` en SoftPressStyle, a false en `.kithPrimary` y `.kithSecondary` envueltos). Que la confirmación al soltar quede solo en `Haptics.confirmar`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/Haptics.swift",
   "problem": "Al vocabulario le faltan los momentos de dopamina que pide el nuevo flujo: sobre enviado por la isla, cambio de pestaña, éxito o match, error y avance automático del alta. Además, el comentario de `sello` dice \"El sello de Poso\" (marca antigua) y el comentario de la cabecera de Theme habla de \"para que Nova lo adopte\".",
   "fix": "Añadir `static let pestaña = SensoryFeedback.selection`, `static let avanzar = SensoryFeedback.impact(flexibility: .soft, intensity: 0.5)` (el chip elegido que avanza solo), `static let exito = SensoryFeedback.success`, `static let aviso = SensoryFeedback.warning` y `static let error = SensoryFeedback.error`, y en PatronAnillos un `func envioIsla()`: tres pulsos que suben mientras el sobre entra en la Dynamic Island y un golpe seco al cerrarse. En el TabView: `.sensoryFeedback(Haptics.pestaña, trigger: app.selectedTab)`. Corregir los comentarios: \"El sello de Kith\" y \"Único sitio con la marca\" (sin Nova).",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "El movimiento no tiene tokens. EntradaKith usa `.easeInOut(duration: 1.15)` (línea 126), lento y nada dopamínico frente al muelle de 0,5 s de `entradaSuave`. Los botones usan `.spring(duration: 0.25, bounce: 0.3)` y SoftPressStyle `.spring(duration: 0.3, bounce: 0.2)`: tres curvas distintas para lo mismo. Además, EntradaKith guarda el estado con un `State(initialValue:)` manual en vez de `@State`.",
   "fix": "Añadir `enum Movimiento { static let pulsar = Animation.spring(duration: 0.28, bounce: 0.25); static let entrar = Animation.spring(duration: 0.55, bounce: 0.18); static let celebrar = Animation.spring(duration: 0.7, bounce: 0.35) }` en Theme. Que los dos ButtonStyle y SoftPressStyle usen `Theme.Movimiento.pulsar` y que EntradaKith use `.entrar.delay(demora)`. Cambiar `estado` por `@State private var visible = false`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/KithCard.swift",
   "problem": "KithCard no se usa en ninguna pantalla. Además, rompe las reglas de la marca: colores RGB a mano (`sky`, `night`, `primaryBlue`, líneas 35-37), fuentes del sistema (`.title2.bold()`, `.subheadline`, `.body`, `.headline`) en vez de Allo, un fondo noche al 0.88 y un trazo cielo de 0.26: el estilo de carta oscura con bordes raros que el fundador rechaza.",
   "fix": "Borrar KithCard.swift (con XcodeGen basta con quitar el archivo y regenerar). Si se quiere conservar como plantilla de \"Esta semana\", reescribirla con tokens: `Theme.cielo`, `Theme.noche` y `Theme.azul`, fuentes `.kith(.title2)`, `.kith(.headline)` y `.kithTexto(16)`, fondo `kithGlass` sin trazo y botón `.buttonStyle(.kithPrimary)`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "KithGlass, con Reducir transparencia, pinta `Theme.surface2` (#123C60): bloques navy opacos sobre el azul. Es el mismo problema de fondos oscuros, pero para usuarios de accesibilidad.",
   "fix": "Cambiar el fallback sólido por `Theme.azul700`, un azul más profundo y opaco que mantiene la marca y da 4,9:1 al texto blanco, o por un nuevo token `Theme.cristalSolido`.",
   "impact": "bajo"
  },
  {
   "file": "ios/project.yml",
   "problem": "El launch screen usa `UIColorName: LaunchBackground`, que vale noche #03192E. Al abrir la app hay un destello oscuro y luego el azul de la bienvenida, justo el negro que el fundador quiere quitar. El asset LaunchAzul (#1193FF) existe y no se usa.",
   "fix": "Cambiar `UILaunchScreen: UIColorName: LaunchAzul` en project.yml y regenerar con XcodeGen. Si LaunchBackground no lo usa nadie más, borrarlo.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Components/Components.swift",
   "problem": "KithWordmark rellena `.wordmark` y `.drop` por separado con la misma tinta (líneas 91-94). Hoy es correcto (una tinta), pero facilita que alguien vuelva a teñir la i de azul, y el path de `.drop` ya va dentro de `.wordmark`. El asset KithOriginal.svg sí lleva #1193FF (la i azul) y sigue en el catálogo.",
   "fix": "Dejar solo `KithArtwork(mark: .wordmark).fill(tinta)` y quitar el ZStack. Borrar del Assets.xcassets KithOriginal (y KithLogoClaro, KithLogoOscuro y KithInterfaz si no se usan, porque el grep no encuentra referencias) para que nadie vuelva a poner el logo con la i azul.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "La barra de pestañas no está dividida y no se expande. MainTabView (l.129-158) usa el `.tabItem` antiguo con cuatro pestañas iguales: no hay una barra para todo y otro botón aparte para Yo, ni minimización al hacer scroll, ni accesorio que se expanda. Es justo lo que pidió el fundador.",
   "fix": "Hacer dos ramas. Con `if #available(iOS 18, *)`, usar la API `Tab`: `TabView(selection: $app.selectedTab) { Tab(\"Hoy\", image: \"KithPropuestas\", value: .propuestas) { ConServidor { ProposalsView() } }; Tab(\"Quedadas\", image: \"KithQuedadas\", value: .quedadas) {…}; Tab(\"Kith\", image: \"KithRed\", value: .red) {…}; Tab(\"Yo\", image: \"KithYo\", value: AppModel.Tab.yo, role: .search) { MeView() } }`. En iOS 26, `role: .search` es la única vía pública para sacar la pestaña a la cápsula separada de la derecha. Para que VoiceOver no la anuncie como «Buscar», poner `.accessibilityLabel(\"Yo\")` en el contenido. Añadir también `.tabBarMinimizeBehavior(.onScrollDown)` y `.tabViewBottomAccessory { ProximoCafeAccesorio() }`, ambos dentro de `if #available(iOS 26, *)`: es la barra que se expande. El accesorio muestra la próxima quedada o «Tu café de esta semana» y, al tocarlo, pone `app.selectedTab = .quedadas`. Con `@Environment(\\.tabViewBottomAccessoryPlacement)` se compacta a una línea cuando la barra está minimizada. En iOS 17 se queda la rama actual con `.tabItem`. Mantener el bloque DEBUG de `kithTab`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "`.tint(Theme.accent)` en la raíz (l.12) tiñe de #1193FF la pestaña seleccionada, ProgressView, Toggle, los enlaces y los botones de las alertas. Sobre FondoKith, que es del mismo azul, la pestaña activa y los controles desaparecen.",
   "fix": "Cambiar la tinta global a `.tint(.white)` o añadir el token `Theme.tintaSobreAzul = Color.white` en Theme.swift y usarlo aquí. Las hojas o formularios con fondo claro, si los hay, se tiñen aparte con `.tint(Theme.azul700)`. En iOS 17-18, sobre la barra, añadir `.toolbarBackground(.visible, for: .tabBar)` y `.toolbarBackground(Theme.azul700.opacity(0.85), for: .tabBar)` para que no quede la barra negra del sistema.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "Cuando `app.paso == .listo`, el fondo raíz es `Theme.background` (noche #03192E) (l.41), y Quedadas y Yo no llevan FondoKith: MeetupsView l.18-50 y MeView l.12-46 se ven en negro y azul oscuro. Las hojas tienen el mismo problema: `presentationBackground(Theme.background)` en MeView l.51, Ajustes en l.80 y NetworkView l.63.",
   "fix": "En la raíz, poner siempre `.background(Theme.azul.ignoresSafeArea())`: evita el destello negro entre transiciones. Añadir `.kithFondo(.faro)` al ScrollView de MeetupsView y `.kithFondo(.datos)` al de MeView. En las hojas, usar `.presentationBackground { FondoKith(fondo: .datos) }`, igual que ya hace NetworkView l.68. Así no queda ninguna pantalla en noche.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "PrimaryButtonStyle, por defecto (`sobreClaro = false`, l.191-199), pinta una cápsula azul #1193FF con texto noche. Con todos los fondos en azul, los 7 usos de `.kithPrimary` (SinServidorView, MeetupDetailView l.99/135, MeView l.184, EventView l.32/45, MatchView l.120) quedan como un botón azul sobre azul, invisible. Además, el texto no tiene padding horizontal: con Dynamic Type grande toca los bordes.",
   "fix": "Invertir la variante por defecto para fondos azules: cápsula `Color.white` con texto `Theme.noche`, que da ~16:1 y es la que más destaca. Dejar `sobreClaro` (fondo noche, texto blanco) solo para superficies hielo o blancas. Añadir a la etiqueta `.padding(.horizontal, 20).multilineTextAlignment(.center)`. El estado desactivado se atenúa con `.opacity(isEnabled ? 1 : 0.45)` en todo el botón, no solo en el relleno. Actualizar los `.tint(Theme.onAccent)` de los ProgressView en botones a `.tint(Theme.noche)`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "CardModifier (`kithCard`, l.232-245) apila un relleno `Theme.noche.opacity(0.72)`, el cristal y el borde `Theme.line` (#1F4D78). Sobre el azul se lee como una tarjeta negra con un borde raro, que es exactamente la queja de «bordes raros» y «no sigue el estilo». SecondaryButtonStyle (l.214) también lleva el borde `Theme.line`.",
   "fix": "Quitar el `.background(Theme.noche.opacity(0.72))` y el borde `Theme.line`. En iOS 26, la tarjeta pasa a `kithGlass` con `.glassEffect(.regular.tint(Theme.noche.opacity(0.12)), in:)`. En iOS 17-18, borde `Color.white.opacity(0.22)` de 0.5 pt. Para `highlighted`, borde blanco de 1.5 pt en vez de accent, porque el accent sobre azul no se ve. En SecondaryButtonStyle, quitar el overlay en iOS 26 (el cristal ya tiene canto) y usar `Color.white.opacity(0.35)` en el fallback.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "Faltan tokens para texto sobre azul. `textSecondary` (bruma #B4C6D9), `textTertiary`, `sectionLabel()` (cielo, caption) y `onAccentSoft` dan ~1.5-2:1 sobre #1193FF. Las pantallas que pasen a FondoKith heredan texto secundario ilegible: «Cuando os elijáis…» en MeetupsView l.71, «Tu agente te pregunta…» en MeView l.34 y SinServidorView l.112.",
   "fix": "Añadir a Theme: `static let sobreAzul = Color.white` (titulares y texto semibold de 17 pt o más) y `static let sobreAzulSuave = Color.white.opacity(0.9)`, solo con peso `.semibold` y 15 pt o más. Documentar que el texto pequeño sobre azul va en un chip `kithGlass` o en `Theme.noche`. Cambiar `sectionLabel()` a `.font(.kith(.footnote, .bold)).foregroundStyle(Theme.sobreAzul)`. Marcar `surface`, `surface2`, `line`, `textSecondary` y `textTertiary` como «solo sobre noche (encuentro)».",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "AvisoSinServidor entra con `.safeAreaInset(edge: .top)` (l.38-40) en la bienvenida y el alta. Cuando aparece, empuja todo el contenido hacia abajo y rompe el sobre que sale de la Dynamic Island: es el hueco isla-sobre del que se queja el fundador. Además, la franja usa `Theme.accentAlt` con texto `Theme.onAccent`, en otro estilo.",
   "fix": "Sacarlo del flujo del layout: `.overlay(alignment: .bottom) { if app.paso != .listo { AvisoSinServidor().padding(.horizontal, Theme.margin).padding(.bottom, 8) } }` como una cápsula `kithGlass(in: Capsule())` con texto blanco semibold. Así la geometría superior, isla y sobre, nunca se mueve. Que entre con `.transition(.move(edge: .bottom).combined(with: .opacity))` y `Haptics.fallo` (ver el hallazgo de háptica) al aparecer.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Services/AppModel.swift",
   "problem": "Sin conexión, el usuario recibe el aviso dos veces. `intentar` (l.163-164) pone `sinServidor = true` y además `errorMessage = \"No hay conexión…\"`, así que se muestra la vista vacía SinServidorView y, encima, la alerta modal «Algo ha fallado» de RootView l.48-55. Son dos interrupciones y un toque extra para cerrar. El texto de la alerta además es técnico («Yo › Servidor»), y los demás errores muestran `error.localizedDescription` en crudo.",
   "fix": "En la rama `KithError.sinRespuesta`, no asignar `errorMessage`: el estado ya se ve en la pantalla. Reservar la alerta para errores que no tienen estado visible. Cambiar el título a «Vaya, no ha salido», mapear los errores conocidos a frases cortas en tú y dejar el botón «Vale».",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "SinServidorView (l.102-127) es un callejón sin salida: el botón «Probar otra vez» con `.kithPrimary` se ve azul sobre azul, el texto es `textSecondary` y no se ofrece el modo demo. Va contra la regla del proyecto de tener siempre un modo demo con datos precargados para la demo en directo.",
   "fix": "Fondo `.kithFondo(.faro)`. Botón principal blanco (ver el hallazgo de PrimaryButtonStyle) con un ProgressView `.tint(Theme.noche)`. Añadir un segundo botón `.kithSecondary` con «Ver la demo», que active el modo demo local o servidorDemo si existe, más `Haptics.confirmar`. Copy: «No llegamos a tu café» / «Mira la conexión y lo intentamos otra vez.».",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "Ajuste de FondoKith. `desenfoque = 10` (l.67): el fundador pide menos desenfoque para ver las burbujas. Con Contraste aumentado, el overlay es `Theme.cielo.opacity(0.35)` (l.80): aclara el fondo y baja el contraste del texto blanco, lo contrario de lo que pide el ajuste. Al salir de `.active` (Centro de control, notificaciones), la vista cambia de shader a imagen y se nota un salto visual. El blur de 10 a 30 fps sobre el shader es caro en batería.",
   "fix": "Bajar `desenfoque` a 6, con un velo opcional `Theme.noche.opacity(0.10)` solo detrás de zonas de texto pequeño. Con Contraste aumentado, overlay `Theme.noche.opacity(0.35)`. En lugar de cambiar de rama por `escena`, usar `TimelineView(.animation(minimumInterval: 1/30, paused: escena != .active))` y dejar la imagen solo para Reducir movimiento y Contraste aumentado.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Haptics.swift",
   "problem": "Al envolver los botones principales, el press-down suena dos veces. WelcomeView l.93, AltaView l.205 y EnvioView l.176 usan `SoftPressStyle(base: .kithPrimarySobreClaro)`: SoftPressStyle dispara `Haptics.pulsar` (soft 0.4) y escala a 0.97, y PrimaryButtonStyle dispara otra vibración (medium 0.7, Theme.swift l.202) y escala a 0.97 otra vez. Resultado: doble golpe, hundido de 0.94 y una vibración de «confirmar» al bajar el dedo, cuando el vocabulario dice que va al soltar. PrimaryButtonStyle además escala aunque esté activado Reducir movimiento.",
   "fix": "Quitar `scaleEffect`, `animation` y `sensoryFeedback` de PrimaryButtonStyle y SecondaryButtonStyle, que solo deben pintar, y hacer que `.kithPrimary` y `.kithSecondary` devuelvan `SoftPressStyle(base: …)`. La confirmación se lanza en la acción con `Haptics.confirmarAhora()`, o con `.sensoryFeedback(Haptics.confirmar, trigger:)` en la vista que cambia de estado.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/Haptics.swift",
   "problem": "El vocabulario háptico está incompleto: hay 15 `.sensoryFeedback` en bruto fuera de `Haptics` con valores distintos. Por ejemplo `.impact(weight: .medium)` en ProposalsView l.74 y PresentacionAcciones l.21, `.heavy` en EventView l.66, `.success` en MatchView l.67, PropuestaKith l.69, PresentacionCard l.66 y DatosFinales l.125, `.error` en WelcomeView l.35 y DatosFinales l.126, y `.selection` en cinco sitios. Cambiar de pestaña no vibra. `PatronAnillos.lanzar` (l.72) recurre a un `.success` cuando falla el motor, aunque el patrón no sea de éxito (imprimir o contar). `confirmarAhora` no llama a `prepare()`.",
   "fix": "Añadir a `Haptics`: `exito = .success`, `fallo = .error`, `pestana = .selection`, `enviarSobre = .impact(flexibility: .rigid, intensity: 0.8)`, `llegaPropuesta = .impact(flexibility: .soft, intensity: 0.6)` y `agitar = .impact(weight: .heavy)`, y sustituir todos los usos en bruto. En MainTabView, `.sensoryFeedback(Haptics.pestana, trigger: app.selectedTab)`. Como fallback de `lanzar`, usar `UIImpactFeedbackGenerator(style: .light).impactOccurred()`. En `confirmarAhora`, mantener un generador estático y llamar a `prepare()` en el press-down desde SoftPressStyle.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Components/Components.swift",
   "problem": "`Chip` (l.51-64) va en `Theme.surface` (azul oscuro) con borde `Theme.line`, cuando el fundador pide chips blancos sobre el azul. No lleva rasgo `.isSelected` para VoiceOver (lo exigen las restricciones) y nadie lo usa: el alta y HoraChip tienen sus propios chips. `Pill` y `sectionLabel()` tampoco tienen usos.",
   "fix": "Rehacer `Chip` como el único chip de la app. No elegido: `Color.white.opacity(0.16)` con borde `Color.white.opacity(0.45)` y texto blanco `.kith(.subheadline, .semibold)`. Elegido: `Color.white` con texto `Theme.noche` y un `Image(systemName: \"checkmark\")` que entra con `.transition(.scale.combined(with: .opacity))`. Añadir `.accessibilityAddTraits(selected ? .isSelected : [])` y `.sensoryFeedback(Haptics.elegir, trigger: selected)`. Usarlo en los chips del alta y en HoraChip. Borrar `Pill` o pasarla a texto blanco semibold sobre `kithGlass`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Theme/KithCard.swift",
   "problem": "`KithCard` no se usa en ningún sitio, que es código muerto, y rompe las reglas: colores RGB a mano (l.35-37, prohibidos en vistas), fuentes del sistema (`.title2.bold()`, `.body`, `.headline`) en lugar de Allo, un relleno noche al 0.88 con borde cielo (otra vez la tarjeta oscura con borde raro), radio 28 fijo en vez de `Theme.cardRadius`, y un botón `.plain` sin vibración ni hundido.",
   "fix": "Borrarla. Si se quiere una tarjeta común, reconstruirla sobre `kithCard()` ya corregido: `Font.kithDisplay` y `kithTexto`, tokens de Theme y botón `.kithPrimary`, que lleva SoftPressStyle.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "En iOS 17-18, `KithGlass` (l.263-276) usa `.ultraThinMaterial` con el esquema oscuro forzado (`preferredColorScheme(.dark)`). Sobre el azul se ve gris turbio, no cristal. En iOS 26, el cristal de los botones no es interactivo, así que no responde al dedo.",
   "fix": "En el fallback: `content.background(.ultraThinMaterial, in: shape).environment(\\.colorScheme, .light)` más un overlay `shape.fill(Color.white.opacity(0.08))`. Añadir un parámetro `interactivo: Bool = false` y usar `.glassEffect(.regular.interactive(), in: shape)` en SecondaryButtonStyle y en los chips.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Theme/Theme.swift",
   "problem": "Hay dos sistemas de entrada y la animación es lenta. `EntradaKith` (l.110-129) tarda 1,15 s con easeInOut y una rotación 3D, y `EntradaSuave` (Haptics.swift l.141) usa un muelle de 0,5 s. Las tarjetas tardan más de un segundo en estar listas para tocar, poco «dopamínico», y los ritmos no coinciden entre pantallas.",
   "fix": "Unificar en `entradaSuave`: `.spring(duration: 0.45, bounce: 0.18)` con 50 ms de escalonado. Que `entradaKith(demora)` llame a lo mismo con la rotación inicial de -3° conservada pero la duración en 0,45 s. Con Reducir movimiento, solo opacidad en 0,2 s.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "Al recuperar el servidor, `MainTabView().id(app.recargas)` (l.35) recrea todo el TabView: se pierden la pila de navegación, la posición del scroll y cualquier hoja abierta. Visualmente, la app parpadea entera justo cuando vuelve la red.",
   "fix": "Quitar el `.id(app.recargas)` y hacer que cada pestaña recargue con `.task(id: app.recargas) { await cargar() }`, como ya hace MeetupsView con `.task`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "El copy no cuadra y falta indicar lo nuevo. La pestaña se llama «Hoy», pero la pantalla y los botones hablan de «esta semana» o «la tirada de esta semana» (MeetupsView l.77, NetworkView l.79). Tampoco hay badges que avisen de propuestas nuevas o de una quedada que pide acción.",
   "fix": "Renombrar la pestaña a «Semana», o los textos a «Ver tu café de hoy», para que coincidan. Añadir `var propuestasNuevas = 0` y `var quedadasPendientes = 0` en AppModel, actualizadas al cargar, y poner `.badge(app.propuestasNuevas)` en Hoy y `.badge(app.quedadasPendientes)` en Quedadas. Pasarlas a 0 al entrar en la pestaña.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "PasoCarta (l.215-294) still has the step the founder rejected: the letter arrives closed with the title \"Abre tu carta.\" and the detail \"Toca el sello.\" A pulsing seal (latido, repeatForever) is the only control. The sign buttons stay hidden by TrasAbrirCarta (AltaView l.181-183, opacity 0) until modelo.cartaAbierta is true. So that is 1 extra tap plus about 1 s of animation before you can send, and VoiceOver gets a hidden button labelled \"Abrir tu carta\".",
   "fix": "Delete the closed state from PasoCarta: remove abre, latido, abriendo, golpeSello, golpeSale, abrir(), lineas and the Button that wraps SobreView. Always show the letter open (fuera = true), titled \"Esta es tu carta.\" with the detail \"Fírmala y sale hacia quien pueda ayudarte.\" Delete `var cartaAbierta` in AltaModel (l.140) and the TrasAbrirCarta modifier in AltaView (l.333-344), so the pie shows firmaApple/botonSeguir straight away. Keep the `.carta` case in AltaModel.Paso: AltaTests l.33/40/53 expect it. Have the letter rows appear one by one with .entradaSuave(visible, orden: i) and fire Haptics.golpeSuave on each, so it looks like the letter is being written from your answers.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "The letter has odd borders and does not match the brand. ResumenCarta (l.297-321) draws a noche box (cornerRadius 14) inside a white card (cornerRadius 24, padding 14) in PasoCarta l.236-239. That makes two nested frames whose corners don't line up: concentric would be 24-14 = 10. EnvioView.cartaGrande (l.125-132) repeats the problem with white radius 14, padding 10 and an inner radius of 14. Neither uses the continuous style, so the result looks like a framed photo, not a letter.",
   "fix": "Make the letter a single surface. Either (a) white paper with noche text directly on it: drop `.background(Theme.noche, in: .rect(cornerRadius: 14))` from ResumenCarta, set label colour to Theme.pizarra and values to Theme.noche, and use one outer `.background(Color.white, in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))` with a soft shadow of Theme.noche.opacity(0.18). Or (b) glass on the blue: `.kithGlass(in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))` with white text. Remove the extra .padding(14)/.background in PasoCarta and the .padding(10)/.background in EnvioView.cartaGrande so both screens share the same piece. Use the continuous style for the SobreView card too (l.53, radius 14 vs envelope 20).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "There is a gap between the island and the envelope. The clip mask starts at islaAbajo = islaY + 37*1.3 + 2 (l.41), which is 2 pt below the bottom of the scaled pill, so a thin blue line shows between the island and the envelope. The 126x37 pill and islaY = max(8, arriba-48) are also hard-coded. On notch models (12-14, safe top 47) islaY = 8 draws a black pill overlapping the notch. On SE/8 (safe top 20) it draws a black pill over the status bar. On models with a different island (16 Pro, 17/Air) it drifts by a few points.",
   "fix": "Add a shared helper in Theme or Components, `struct IslaGeometria { init(arriba: CGFloat, ancho: CGFloat) }`, that returns `.isla(rect)` if arriba >= 51, `.notch(rect)` if 44...50 (about 0.43*width by 30, y=0) and `.ninguna` otherwise. Use it in both WelcomeView and EnvioView (EnvioView l.61 copies the same numbers). Put the mask at the vertical centre of the island (islaY + alto*escalaIsla/2), not at the bottom +2, so the edge of the envelope is always hidden under the pill and is drawn above it: the order capaSobre then isla is already correct. With .notch, don't draw the fake pill: clip at y=30 so the envelope comes out of the notch. With .ninguna, drop the envelope from y=-alto at the top edge with no mask. Animate the island with a matching cornerRadius (Capsule is fine) and widen it horizontally (scaleEffect x 1.6, y 1.3) so it reads as the Dynamic Island \"expanding\".",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "The envelope and the fake island move when the no-server banner shows. RootView adds AvisoSinServidor with .safeAreaInset(edge: .top) (KithApp.swift l.38), so fuera.safeAreaInsets.top (l.30) includes the banner height: the black pill is drawn below the banner, away from the real island. fijarHueco also uses g.frame(in: .global) (l.134) while .position works in local coordinates, so the envelope lands off its slot by the banner height.",
   "fix": "Read the device inset from the window and not the view, e.g. `(UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow?.safeAreaInsets.top`, or move AvisoSinServidor to .overlay(alignment: .bottom) on WelcomeView and AltaView. Replace .global with a named space: `.coordinateSpace(.named(\"bienvenida\"))` on the ZStack in cuerpo(), and `g.frame(in: .named(\"bienvenida\"))` in fijarHueco.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "There is no \"Ya tengo cuenta\" option and no way to detect an existing account. A returning user or one with a new device has to answer the whole onboarding again. AppModel.arrancar only fetches /api/yo when paso != .bienvenida. And if someone signs in with Apple using an existing appleUser, AltaView.firmar always sets enviando = true, so EnvioView overwrites their profile with /api/perfil.",
   "fix": "(1) In AppModel.arrancar: if token != nil, fetch usuario via yo() even on .bienvenida. If `!(usuario?.busca.isEmpty ?? true)`, set paso = .listo. (2) In WelcomeView, below the primary button, add a text button \"Ya tengo cuenta\" (font .kith(.headline, .semibold), white, minHeight Theme.minTouch). It triggers SignInWithAppleButton(.signIn) (or ASAuthorizationController) and calls app.service.alta(...). If sesion.usuario.busca is not empty: app.guardarSesion and app.paso = .listo. Otherwise: guardarSesion and app.paso = .alta. (3) In AltaView.firmar: after guardarSesion, if `!sesion.usuario.busca.isEmpty && modelo.busca.isEmpty`, go to .listo instead of enviando. (4) If a token is present on Welcome, swap the button to \"Seguir como \\(nombre)\".",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "AltaRaiz (l.9-14) can hang forever on a spinner. With a saved token and usuario == nil it shows a ProgressView and runs .task once. If yo() fails (no server, expired token), intentar returns nil, usuario stays nil, and there is no retry, error or way out. An expired token also shows only the generic alert.",
   "fix": "Add @State var cargado = false. Run `.task { app.usuario = await app.intentar { try await $0.yo() }; cargado = true }` and branch on `if !cargado { spinner } else if app.usuario == nil { AltaView(tieneSesion: false, usuario: nil) }`, or show a retry state (\"No hemos podido cargar tu cuenta\" + \"Reintentar\" with .kithPrimarySobreClaro). If app.usuario?.busca is not empty, set app.paso = .listo (account already complete).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "Busca and ofrece are multi-select (up to 3) with an invisible 1.1 s auto-advance (pasarSolo(en: 1100), l.154/156). If you pick 2 options you have to tap fast, and if you hesitate the card leaves without warning. Typing in the optional field \"¿En qué? (opcional)\" does not cancel autoPaso (escribiendo is only called from the \"Otro\" chip), so the card can leave while you type.",
   "fix": "Pick one model. (a) One tap: in busca/ofrece, a chip replaces the selection (`buscaElegidas = [o]`) and advances after 450 ms, and \"¿En qué?\" collapses into a \"+ Concretar\" chip that cancels autoPaso. Or (b) keep up to 3 but make the countdown visible: the button shows a filling ring and \"Seguimos…\", and tapping it advances now. In both cases pass an onFocus callback to CampoAlta (`.onChange(of: propio) { if $1 { alEnfocar() } }`) that calls autoPaso?.cancel(), and in pasarSolo add `guard !campoEnfocado`. Leave AltaModel.alternado as it is (AltaTests l.24-26).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "There are buttons where none are needed. botonSeguir (\"Esto soy\", \"Esta es mi área\", \"Ver mi carta\") is always shown, even on steps that advance on their own when you tap a chip (rol, area, regla). That makes two ways to do the same thing and adds visual noise. On regla there are two buttons (\"Ver mi carta\" + \"Prefiero no decirlo\").",
   "fix": "In pie: show botonSeguir only when `voiceOver || modelo.paso == .busca || modelo.paso == .ofrece || otro*Activo || modelo.paso == .nombre`, with .transition(.opacity.combined(with: .offset(y: 12))). On regla keep only the text link \"Saltar\" (font .kith(.headline, .semibold) so it passes contrast on blue). Expose `otroActivo` from PasoRol/PasoArea through a Binding so the button appears when \"Otro\" is open.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "The progress bar has fixed segments (AltaModel.segmentos = 5) and the area step doesn't count. When area or nombre appears, the bar doesn't move for that tap (filled segments stay at 2, or 5 with nombre). The bar is thin (6 pt), and its accessibility value \"1 de 5\" doesn't say \"pregunta\".",
   "fix": "Swap ProgresoFino for one continuous capsule: progress = Double(indice + 1) / Double(pasos.count), shown as a Capsule().fill(Color.white) with `.scaleEffect(x: progreso, anchor: .leading)` and `.animation(.spring(duration: 0.5, bounce: 0.25))` over Color.white.opacity(0.25), 8 pt high, with a glow shadow on the leading edge. Set the accessibility value to \"Pregunta \\(n) de \\(total)\". Keep segmentosLlenos and segmentos in AltaModel because AltaTests l.34/38/74/76 use them; the view just stops using them.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "Swipe back has no direct manipulation. The DragGesture (l.108-114) only acts in onEnded once you pass 70 pt: the card doesn't follow your finger and there is no rubber band, so it feels like a gesture with no response. On the first step (indice 0) swiping right does nothing: you can't go back to Welcome. Swiping left on regla skips the question with no feedback.",
   "fix": "Add @State var arrastre: CGFloat and in onChanged set `arrastre = g.translation.width * 0.6` (limited to ±120 when you can't move further). Apply it as .offset(x: arrastre) plus .rotation3DEffect(.degrees(arrastre / 12), axis: y) on the card. In onEnded, commit if |translation| > 70 or predictedEndTranslation > 160; otherwise `withAnimation(.spring(duration: 0.35, bounce: 0.3)) { arrastre = 0 }`. In moverse(adelante:false) with indice == 0: `app.paso = .bienvenida`. Fire Haptics.golpeSuave when the drag passes the threshold (.sensoryFeedback on a Bool superaUmbral). Drop swipe-left-to-advance on regla/carta.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "Haptics are stacked and inconsistent. seguir() always calls Haptics.confirmarAhora() (medium 0.7), including on auto-advance. Then moverse adds golpeSuave (toques) and the chip has already fired selection plus Haptics.pulsar from softPlain: 3-4 pulses within 400 ms. Meanwhile choosing rol, ciudad or area gives no selection haptic (VibracionesAlta only watches buscaElegidas, ofreceElegidas and reglaElegidas). Server errors in errorPaso don't vibrate.",
   "fix": "Add a `manual: Bool` parameter to seguir(): call Haptics.confirmarAhora() only when the button is pressed, and on auto-advance leave just golpeSuave. In VibracionesAlta add `.sensoryFeedback(Haptics.elegir, trigger: modelo.rol)`, `trigger: modelo.ciudad` and `trigger: modelo.buscaArea`, plus `.sensoryFeedback(.error, trigger: modelo.errorPaso.count) { $1 > $0 }`. In ChipAlta use .buttonStyle(SoftPressStyle(base: LabelButtonStyle())) without the pulsar haptic, or drop selection, so there is one pulse per tap.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "The start isn't direct. The button is disabled (`.disabled(!aparecido)`) for about 3.6 s (250+380+1200+820+500+450 ms in entrada) every time Welcome is shown. After tapping \"Escribir mi carta\" there are another ~770 ms of flap animation (abrirYContinuar) before the first question. A VoiceOver user lands on a disabled button.",
   "fix": "Enable the button at about 1.2 s (set aparecido after step 2), and have a tap on the background skip the sequence: cancel the Task and jump to the final state with withAnimation(.smooth(0.3)). In abrirYContinuar, call ir() in parallel with the flap (`Task { ir() }` after 200 ms) instead of waiting 770 ms. Store `@AppStorage(\"kith.bienvenidaVista\")` so the second time runs a short version (0.8 s). With VoiceOver, enable the button straight away.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "The copy \"4 preguntas, un toque cada una.\" (l.97) is false: rol has two chip groups (city + role), busca/ofrece allow up to 3 plus an optional field, area may appear, then the letter plus signing. Promising one tap and then asking for more breaks trust. The footnote is also kithDato 13 medium in noche: fine on contrast, but it isn't white like the rest of the flow.",
   "fix": "Change it to \"Menos de un minuto.\", or compute the count from AltaModel (pasos.count - 1). Keep 13 pt, but make it .semibold, and if white is chosen use font ≥ 17 semibold (white on #1193FF is 3.2:1).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "Sign in with Apple (firmaApple, l.211-233) puts a custom label \"Firmar con Apple\" over the system button. Apple only allows Sign in / Continue / Sign up, so this is an App Review risk. The overlay Text isn't hidden from VoiceOver, so it is read twice along with the system label. While /api/alta is in progress there is no visible spinner (only .disabled), so the user taps again or thinks it froze.",
   "fix": "Use `SignInWithAppleButton(.continue)` with .signInWithAppleButtonStyle(.white) (better on blue), with no overlay. Or, if the overlay stays, add `.accessibilityHidden(true)` to it. While trabajando, overlay `ProgressView().tint(Theme.noche)` on the button and lower its opacity. Same in the nombre step: show the spinner in botonSeguir (already done) and disable swipe.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "The secondary buttons \"Entrar con la demo\" and \"Prefiero no decirlo\" use .kith(.subheadline, .semibold) white on #1193FF: 15 pt semibold at 3.2:1 fails WCAG AA for that size. The pie also has a LinearGradient Theme.azul.opacity(0→0.9) (l.195) that makes a flat band over the FondoKith bubbles.",
   "fix": "Use .font(.kith(.headline, .bold)), which is ≥17 bold so passes the large-text rule, or put them on a glass capsule `.kithGlass(in: Capsule())` with white text and minHeight Theme.minTouch. Replace the gradient with a short fade (`Theme.azul.opacity(0.0)` → `Theme.azul.opacity(0.6)` over the top 24 pt only), or with no background, plus `.safeAreaPadding(.bottom)` so the bubbles show behind it.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "The text fields cost extra taps. Tapping \"Otro\" (rol, ciudad, area, busca) shows a CampoAlta without focus, so you need another tap to open the keyboard. `.submitLabel(.done)` has no onSubmit: \"Hecho\" closes the keyboard but doesn't continue, even in PasoNombre where the action is \"Firmar y enviar\".",
   "fix": "In CampoAlta add `var autoFoco = false` and `var alEnviar: () -> Void = {}`, with `.onAppear { if autoFoco { propio = true } }` and `.onSubmit(alEnviar)`. Pass autoFoco: true from the \"Otro\" chips and from PasoNombre, and alEnviar: { Task { await seguir() } } from AltaView (through a closure in PasoNombre/PasoRol/PasoArea). Use .submitLabel(.next) on intermediate steps and .send on nombre.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "The letter isn't written as you go. Answers only come together at the end (PasoCarta), so the user never sees their letter being built, and the founder wants it composed visibly from the answers. There is also no sign of Kith/Nova \"investigating\" between signing and the envelope.",
   "fix": "Add a fixed mini-letter (ResumenCarta in compact form, single surface as described above) under the header in `preguntas`. It shows one line per answered step, and each new answer comes in with .transition(.opacity.combined(with: .offset(y: -8))) plus Haptics.golpeSuave, so the letter fills in on screen. At the end PasoCarta just grows that same piece (matchedGeometryEffect id \"carta\"). In EnvioView, before plegarYSellar, add 1.5-2 s of \"Leyendo tu perfil en Nova…\" lines with the rol/busca (shimmer) while the /api/perfil request is in flight.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "With Reduce Motion, moverse() calls cambiar() without any transition (l.290). The question content swaps abruptly, VoiceOver focus isn't moved to the new title, and the step change isn't announced.",
   "fix": "With reduceMotion: `withAnimation(.easeOut(duration: 0.2)) { cambiar() }` with .transition(.opacity) on the card's content (keyed with .id(modelo.paso)). Add `@AccessibilityFocusState var tituloEnfocado` on TituloPaso and set it to true on onChange(of: modelo.indice), or post `AccessibilityNotification.ScreenChanged()`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "The comment at l.146 (\"Las preguntas van en una tarjeta blanca\") is stale: no white card is drawn any more. Also, a restored draft puts you back on the saved indice with no warning (AltaModel.restaurar). Someone who left on the letter step comes back without context.",
   "fix": "Fix the comment. When restaurar finds indice > 0, show a short white toast on glass (kithGlass) saying \"Seguimos donde lo dejaste\" with an \"Empezar de nuevo\" action (BorradorAlta.borrar + indice = 0) that disappears after 3 s.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "The visible gap between the island and the envelope, part 1: the print phase leaves about 22 pt of blue between the island and the envelope. With `islaDesplaza = islaAbajo - hueco.minY - alto*0.45 - 4`, the envelope's top starts at `islaAbajo - alto*0.45 - 4`. Line 158 then animates it to `+ alto*0.45 + 24`, so its top ends 20 pt below the mask edge. The mask edge (`islaAbajo = islaY + 37*1.3 + 2`) already sits 2 pt below the scaled island. The result is a strip of blue between the hardware or fake island and the paper, which is the 'hueco' the founder sees.",
   "fix": "Make the envelope come out from under the island, not below it. (1) Put the clip line inside the island: `let corte = islaY + 37*1.3*0.6` and use `Rectangle().padding(.top, recorte ? corte : 0)` in `capaSobre`. The isla capsule is drawn after `capaSobre` in the ZStack, so it covers the seam. (2) Start with `desplaza = corte - hueco.minY - alto*0.45` so the envelope is fully hidden above the cut. (3) Print to `desplaza = corte - hueco.minY`, with no +24, so the top edge stays tucked under the island until the settle phase. (4) Only then set `recorte = false` and spring to `desplaza = 0`. Use `.spring(duration: 0.9, bounce: 0.18)` for the settle instead of `.easeInOut(1.65)`, which feels slow.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/ObjetosMarca.swift",
   "problem": "The visible gap between the island and the envelope, part 2: `SobreView` always applies `.rotationEffect(.degrees(-2 * (1 - abre)))`. While the envelope prints out of the island (`abre == 0`), its top edge is tilted -2°. At 290×0.45 ≈ 130 pt wide that is about 4.5 pt of height difference across the edge. One corner touches the island and the other leaves a blue wedge. The 20 pt corner radius, scaled to about 9 pt, also leaves blue notches at the seam.",
   "fix": "Add `var inclinacion: Double = -2` to `SobreView` and use `.rotationEffect(.degrees(inclinacion * (1 - abre)))`. Include it in `animatableData`, or animate it from the caller. In `WelcomeView`, keep `@State inclinacion = 0` during the print phase and animate it to -2 together with the settle spring, so the envelope 'drops and tilts' as it lands. Optionally pass `radio: 6` while printing so the top corners stay square against the island.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "The island geometry is hardcoded (`islaY = max(8, arriba - 48)`, `Capsule 126×37`), and the fake island is drawn on every device whenever `!reduceMotion`. On iPhone SE (top inset 20) and on notch iPhones (inset 44–50), a black capsule appears floating in the status bar where there is no Dynamic Island, and the envelope 'prints' out of nothing. With Display Zoom the 126×37 capsule doesn't line up with the real island. `AvisoSinServidor` is also inserted with `.safeAreaInset(edge: .top)` in `RootView`, which pushes the whole scene down while the island stays at the screen top, so the envelope seam moves.",
   "fix": "Add a small helper in Theme.swift: `enum Recorte { case isla, muesca, ninguno; init(arriba: CGFloat) { self = arriba >= 51 ? .isla : (arriba >= 40 ? .muesca : .ninguno) } }`. For `.isla`, keep the capsule but size it at 128×38 so it always covers the real hardware island. Animate a black capsule that grows downward from it: change only the height via `.frame(height:)`, not `scaleEffect(1.3)` from the top. That reads as the island 'opening'. For `.muesca`, draw no capsule and set the cut at `arriba - 14` (below the notch), so the envelope slides out from under the notch. For `.ninguno` (SE, iPad), cut at 0 and drop from the top edge with the same spring. Draw the capsule with a new token `Theme.isla = Color.black` (hardware black) instead of `Color.black`. In `RootView`, show `AvisoSinServidor` as an `.overlay(alignment: .bottom)` while `paso == .bienvenida`, so it never shifts the island scene.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "`PasoCarta` is the 'Abre tu carta / Toca el sello' step that the founder asked to remove. The tap-to-open with a pulsing seal (`latido` repeatForever) adds an extra tap. The Apple/demo buttons are hidden behind `TrasAbrirCarta` until it is opened, so the screen shows a pulsing envelope and an empty footer.",
   "fix": "Delete `PasoCarta.abrir()`, `latido`, `abriendo`, `golpeSello`, the `Button(action: abrir)` and the 'Abre tu carta.' / 'Toca el sello.' copy. Replace them with `PasoFirma`, where the letter composes itself on appear. Each `ResumenCarta` row enters in turn with `.entradaSuave(visible, orden: i)` (about 120 ms apart) and fires `Haptics.golpeSuave` per row. Title: 'Tu carta, lista.' Detail: 'Fírmala y sale hacia quien puede ayudarte.' In `AltaModel`, remove `cartaAbierta`. In `AltaView`, remove the `TrasAbrirCarta` modifier and show `firmaApple` plus 'Entrar con la demo' at once. If `app.token != nil` (the session is already there), skip the button entirely and set `enviando = true` after the rows finish. The letter then goes straight to `EnvioView`, which folds it, seals it and sends it into the island.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "These are the letter's 'weird borders'. The final letter is a white card (`.padding(14).background(Color.white, in: .rect(cornerRadius: 24))`) wrapping a `ResumenCarta` that has its own `Theme.noche` box with `cornerRadius: 14`. The result is a 14 pt white frame around a dark box with radii that don't nest (the inner radius should be 24 − 14 = 10), and two non-continuous corners. It reads as a dark widget in a white frame, not a letter, and it doesn't match the envelope (white paper, radius 20).",
   "fix": "Make the letter one paper surface. In `ResumenCarta`, replace `.background(Theme.noche, in: .rect(cornerRadius: 14))` with `.background(Color.white, in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))` and `.shadow(color: Theme.noche.opacity(0.18), radius: 24, y: 12)`. Remove the outer `.padding(14).background(Color.white…)` in `PasoCarta`/`PasoFirma`. Inside, labels go in `.kithDato(12, .semibold)` with `Theme.pizarra` and values in `.kithDisplay(19, .bold)` with `Theme.noche`. Separate rows with a 1 pt `Theme.lineaClara` hairline. Add a header line 'Para: alguien que puede ayudarte' (`kithTexto(15, .semibold)`, `Theme.pizarra`) and a `PosoView(size: 44)` seal anchored bottom-trailing, slightly rotated. Keep `compacta` for `EnvioView`. Also give the inner letter in `SobreView` (line 53) `cornerRadius: 12, style: .continuous` so its corners nest inside the envelope's 20.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "There is no 'Ya tengo cuenta / Iniciar sesión' path. A returning user must go through the whole onboarding again. `AltaRaiz` also detects a Keychain token, calls `/api/yo`, and then still shows `AltaView` even when the account already has `busca`.",
   "fix": "Below the primary 'Escribir mi carta' button, replace the footnote with `Button(\"Ya tengo cuenta\")`: `.font(.kith(.headline))`, `foregroundStyle(Color.white)`, `minHeight: Theme.minTouch`, `buttonStyle(.softPlain)`. It runs Sign in with Apple, then `app.alta(...)` and `app.guardarSesion`, and sets `app.paso = (sesion.usuario.busca.isEmpty ? .alta : .listo)`. In `AltaRaiz.task`, after `app.usuario = await app.intentar { try await $0.yo() }`, add `if app.usuario?.busca.isEmpty == false { app.paso = .listo }`. In `AppModel.arrancar()`, when `paso == .bienvenida && token != nil`, call `yo()` and, if `busca` is non-empty, set `paso = .listo`, or show 'Hola de nuevo, {nombre}' with one 'Entrar' button. Keep '4 preguntas, un toque cada una.' only if it stays true. Today the flow has up to 7 steps, so prefer 'Un minuto. Casi todo con un toque.'",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "The colour and logo hierarchy on the welcome screen is off. The headline (36 heavy) and body copy are `Theme.noche` on the bright blue, while every question screen uses white text on blue. The screen also shows two logos: `KithWordmark` top-left, plus the wordmark printed on the envelope. The top wordmark also sits in the path the envelope takes from the island.",
   "fix": "Remove the top `KithWordmark(tinta: Theme.noche)`. The envelope carries the brand, and the space under the island stays clean for the print animation. Set the headline to `Color.white` (36 heavy counts as large text, 3.2:1 passes) with `.shadow(color: Theme.noche.opacity(0.18), radius: 12, y: 4)` for lift over the bubbles. Set the body to `Color.white` at `.kithTexto(17, .semibold)` (white on blue needs semibold or larger). Keep the primary button `.kithPrimarySobreClaro` (noche, white text).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "Contrast on blue fails AA and reads washed out. `ChipAlta` at rest is 16 semibold white on `Color.white.opacity(0.16)`, which lightens the blue to about 2.6:1. `CampoAlta` placeholder is white at 0.6 (about 1.8:1). `TituloPaso` detail is white at 0.85 for 16 semibold (about 2.6:1). `EtiquetaAlta` is white at 0.8 for 14 bold. White on #1193FF is only 3.2:1 to begin with.",
   "fix": "Add tokens in Theme.swift: `static let veloSobreAzul = noche.opacity(0.20)` (chip and field fill on blue, which darkens and raises white to about 4.5:1) and `static let filoSobreAzul = Color.white.opacity(0.55)`. In `ChipAlta`, use `.background(elegido ? Color.white : Theme.veloSobreAzul, in: .capsule)`. On iOS 26, use `.kithGlass(in: Capsule())` over the velo so the bubbles still show. Use full `Color.white` for detail and labels (no opacity) at semibold or bold weight. Use `Color.white.opacity(0.75)` at 18 semibold for placeholders on the velo fill. Apply the same velo to `CampoAlta` background (`propio ? noche.opacity(0.28) : veloSobreAzul`).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "There are too many buttons for 'one tap per screen'. The footer always shows `botonSeguir` ('Esto soy', 'Esta es mi área', 'Ver mi carta'), even on steps that auto-advance after one chip tap (rol, area, regla). On regla there are two stacked buttons plus 'Prefiero no decirlo'. On busca and ofrece the 1.1 s auto-advance is invisible, so users tap the button anyway.",
   "fix": "Show `botonSeguir` only when it is needed: `modelo.necesitaBoton = voiceOver || (paso == .rol && otroRol) || (paso == .area && otraArea) || ((paso == .busca || paso == .ofrece) && hay texto en Otro/¿En qué?) || paso == .nombre`. On regla, move 'Prefiero no decirlo' into the chip row as the last `ChipAlta` (one tap, auto-advance) and drop the footer. On busca and ofrece, show a small countdown after the first chip instead of the button: a capsule 'Seguimos…' in white, with a `Capsule().trim(from: 0, to: progreso)` stroke filling over 1.1 s that resets on every tap. That makes the auto-advance legible and satisfying. Hide the optional '¿En qué? (opcional)' field behind a '+ Concretar' chip so the screen is just chips.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "The progress bar is weak and inaccurate. `ProgresoFino` has 5 segments of 6 pt while the real step count varies (area and nombre are not counted, and `min(…, 5)` makes it full already on carta). The hidden back chevron (`opacity 0` at index 0) still takes 44 pt, so the bar is off-centre. The doc comment says 'noche sobre azul' but the bar is white.",
   "fix": "Replace it with one continuous bar: `Capsule().fill(Theme.veloSobreAzul)` as the track, height 6, and a `Capsule().fill(Color.white)` filled to `progreso = Double(indice + 1) / Double(pasos.count)`, animated with `.spring(duration: 0.5, bounce: 0.25)`. Add a soft white glow at the leading tip (`.shadow(color: .white.opacity(0.7), radius: 6)`). Add a trailing `Text(\"\\(indice+1) de \\(pasos.count)\")` in `.kithDato(13, .bold)`, white. Keep the accessibility value. With the letter step removed, count only the question steps. Fix the comment.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "Swipe back only acts on gesture end. The content doesn't follow the finger, so it feels broken. The `simultaneousGesture` on the whole screen with `minimumDistance: 24` also competes with chip taps and horizontal drags inside text fields. The 3D Y-axis rotation (14°, perspective 0.6) in `MovimientoCarta` was designed for a white card. Now that there is no card, the whole screen (title and chips) twists, which looks odd.",
   "fix": "Track the drag with `@GestureState var arrastre: CGFloat` and apply `.offset(x: max(0, arrastre) * 0.6)` with a rubber band to the content. Only start when `g.startLocation.x < 32` (edge swipe, like a navigation back), and commit at `> 80` pt or a predicted end translation above 160. In `MovimientoCarta`, replace the rotation with `offset(x: ±40)` plus `.scaleEffect(0.97)` plus opacity, and use `.spring(duration: 0.45, bounce: 0.15)` for entry.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "The footer background `LinearGradient(Theme.azul.opacity(0) → Theme.azul.opacity(0.90))` paints a flat blue band over the animated bubble background. The bottom third of every question screen loses the bubbles and looks like a different, darker or flatter blue.",
   "fix": "Remove the gradient background from `pie`. On iOS 26, use `.scrollEdgeEffectStyle(.soft, for: .bottom)` on the ScrollView. On older versions, use `.mask(LinearGradient(stops: [.init(color: .black, location: 0.85), .init(color: .clear, location: 1)], …))` on the scroll content, so the content fades rather than the background. Buttons in the footer keep their own solid fills (`kithPrimarySobreClaro` is noche).",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "Small text buttons on blue fail contrast. 'Entrar con la demo' and 'Prefiero no decirlo' are `.kith(.subheadline, .semibold)`, 15 pt white on #1193FF (3.2:1), which is not large text.",
   "fix": "Use `.font(.kith(.headline))` (17 semibold), or give them a velo pill: `.padding(.horizontal, 18).background(Theme.veloSobreAzul, in: .capsule)`. Prefer the pill for 'Entrar con la demo' so it reads as a secondary action under the Apple button.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "`firmaApple` draws a custom `Capsule().fill(Color.black)` with 'Firmar con Apple' in `.system(size: 19)` over the system `SignInWithAppleButton`. This hardcodes colour, uses a font outside Theme, and Apple's guidelines only allow the sanctioned titles ('Iniciar sesión con Apple' or 'Continuar con Apple').",
   "fix": "Remove the overlay capsule and use `SignInWithAppleButton(.continue)` with `.signInWithAppleButtonStyle(.black)` (noche-like on blue) and `.frame(height: Theme.buttonHeight).clipShape(.capsule)`. If 'firmar' copy is wanted, put it in the step title ('Fírmala y sale.'), not on the Apple button.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/AltaView.swift",
   "problem": "`AltaRaiz` shows a bare `ProgressView().tint(Theme.noche)` on blue while `/api/yo` loads. It is off-brand and reads as broken.",
   "fix": "Replace it with a breathing brand mark: `KithArtwork(mark: .symbol).fill(Color.white).frame(width: 56, height: 60)` with `.scaleEffect(latido ? 1.06 : 1)` (static under Reduce Motion), plus 'Abriendo tu cuenta…' in `.kithTexto(17, .semibold)`, white.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/ObjetosMarca.swift",
   "problem": "The seal (`PosoView`) fills the Kith symbol with a gradient `Theme.accent → Theme.noche`. That breaks the 'one ink, no blue' logo rule. The file also still contains the old coffee-cup logo shapes `KithLogoForma`, `KithLogoPunto` and `KithLogoTaza`, which nothing uses any more.",
   "fix": "In `PosoView`, use `KithArtwork(mark: .symbol).fill(Theme.noche)`. Delete `logoPunto`, `KithLogoForma`, `KithLogoPunto` and `KithLogoTaza` (lines 218–260); `git grep` shows no usages. Also update the `OdometroView` doc comment, which still says 'Martian Mono' although it uses Allo through `kithDato`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/WelcomeView.swift",
   "problem": "After tapping 'Escribir mi carta', the envelope opens its flap to 0.5, nudges up 40 pt and fades. The letter never comes out, so the welcome envelope and the first question feel unrelated, and the island plays no part in the handoff.",
   "fix": "In `abrirYContinuar`, animate `abre` 0 → 1 (`.spring(duration: 0.6, bounce: 0.2)`) so the letter rises out. Then scale the envelope to 0.9 and fade it while the letter's white fades in place, then call `ir()`. `AltaView`'s progress bar entering with `.entradaSuave(…, orden: 0)` from the top gives the handoff continuity. Keep the Reduce Motion path as an immediate `ir()`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift",
   "problem": "`ResumenCarta` uses 11 pt medium labels in `Theme.bruma`. That is legible on noche but tiny, and it becomes low contrast once the letter turns into white paper (see the letter fix).",
   "fix": "After the letter becomes white paper, use `.kithDato(12, .semibold, relativeTo: .caption)` in `Theme.pizarra` for labels (7:1 on white) and `Theme.noche` for values. Never use `bruma` on white.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (l.234) + ios/Kith/Services/APIClient.swift (l.82)",
   "problem": "La espera de la primera propuesta usa `propuestas()` con el timeout por defecto de 8 s, pero con el motor real (Claude) tarda unos 13 s. Al pasar los 8 s, URLSession lanza un error, APIClient lo convierte en `KithError.sinRespuesta` y `intentar(reintentos: 0, silencioso: true)` pone `app.sinServidor = true`. Luego `app.paso = .listo` y `ConServidor` (KithApp.swift l.167) muestra `SinServidorView` en lugar de la primera propuesta. Justo en el momento de entrega de la demo aparece la pantalla de 'No hay conexión'.",
   "fix": "En APIClient, añadir `func propuestas(largo: Bool)` (o cambiar `propuestas()`) con `var c = self; c.timeout = max(timeout, 30)`, como ya hace `perfil()`. En EnvioView no usar `app.intentar` para esta llamada: llamar a `try? await app.service.propuestas()` dentro de un `withTaskGroup` que compita con `Task.sleep(for: .seconds(25))`, de modo que si salta el tope se continúa sin tocar `sinServidor`. Guardar el resultado (ver la incidencia siguiente).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (l.234-236), ios/Kith/Services/AppModel.swift, ios/Kith/Views/Proposals/ProposalsView.swift (l.177)",
   "problem": "El resultado de `/api/propuestas` se descarta (`_ = await ...`). Al llegar a .listo, ProposalsView vuelve a pedirlo y enseña su estado de carga. El usuario ya esperó ~7-20 s con el sobre en la isla y ahora ve otro spinner en vez de su café. No hay entrega: el sobre entra en la isla y nunca vuelve a salir como propuesta.",
   "fix": "Añadir `var semanaInicial: PropuestasSemana?` en AppModel. En EnvioView: `app.semanaInicial = await esperarPropuestas()`. En `ProposalsView.cargar()`: `if let s = app.semanaInicial { semana = s; app.semanaInicial = nil } else { ...fetch actual }`. Además, añadir `var entregaDesdeIsla = false` en AppModel. Activarlo antes de `app.paso = .listo` y, en ProposalsView, con ese flag la primera tarjeta entra desde la isla: `.scaleEffect(0.1, anchor: .top).offset(y: islaCentro - y)` → spring(duration: 0.6, bounce: 0.25), con `Haptics.sello` al posarse. Así el sobre que se fue por la isla vuelve como tu primera propuesta.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (cuenta, l.134-158)",
   "problem": "No hay ningún momento de 'Kith está investigando'. Solo aparece un odómetro ('Kith está buscando entre N personas') y después 'Preparando tu primer café' en 15 pt medio, sin pasos, sin progreso y sin decir qué hace Nova o Claude. La espera de hasta 13 s parece un cuelgue, y el resultado no se siente hecho a medida ni basado en tu perfil.",
   "fix": "Sustituir `cuenta` por una lista de pasos `InvestigacionPasos` con un `enum PasoInvestigacion { carta, comunidad, nova, eleccion }`, cada uno ligado a un evento real: (1) 'Leyendo tu carta', se marca hecho cuando vuelve POST /api/perfil, con el detalle `\\(modelo.rolLimpio) · \\(modelo.ciudadLimpia)`. (2) 'Mirando tu comunidad', que contiene el `OdometroView` hasta `r.candidatos` y se marca hecho al acabar la cuenta. (3) 'Pidiendo a Nova perfiles como «\\(modelo.busca.first ?? \"\")»'. El servidor lanza `buscarEnNovaTrasEntrevista` en segundo plano (45-100 s), así que hay que marcarlo 'en marcha' y no 'hecho', para no mentir. (4) 'Claude elige a una persona para ti', hecho cuando vuelve /api/propuestas; si `nadieEncaja`, decirlo. Cada fila: `Image(systemName: done ? \"checkmark.circle.fill\" : \"circle\")` con `.symbolEffect(.bounce, value: done)` y texto `.kithTexto(17, .semibold)` en `Color.white`. Las pendientes van a 0.55 de opacidad y la activa lleva `ProgressView().tint(.white)`. Mínimo de 600-800 ms por fila solo como ritmo visual, nunca para completar algo que no ha ocurrido. `sensoryFeedback(Haptics.elegir, trigger: pasoActual)`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (isla, l.61-62 y 161-169) + WelcomeView.swift (l.40-41)",
   "problem": "La isla se dibuja siempre como una cápsula negra fija de 126×37 en `y = max(8, arriba - 48)`. En un iPhone SE (inset superior 20) aparece una píldora negra falsa a 8 pt, encima del reloj. En iPhones con notch (inset 44-50) la píldora queda debajo del notch con otro tamaño. El sobre vuela a un 'centro de isla' que no existe en esos modelos. La fórmula está duplicada en WelcomeView, y de ahí viene el hueco entre isla y sobre del que habla el fundador.",
   "fix": "Crear en Theme/ un `struct IslaDinamica { let rect: CGRect?; init(arriba: CGFloat, ancho: CGFloat) }` que devuelva un rect solo cuando `arriba >= 51` (Dynamic Island: 59/62). El rect es `CGRect(x: (ancho-126)/2, y: arriba - 48, width: 126, height: 37)` y la altura escala con 37/59 si hace falta. Usarlo en WelcomeView y EnvioView. Con `rect == nil`, `isla()` no pinta nada y `salidaIsla` lleva el sobre hacia arriba fuera de pantalla (`sobreY = -y0 - altoSobre`, escala 0.6, opacidad a 0). Añadir el token `Theme.isla = Color.black` y usarlo en vez de `Color.black`. Probar en SE (3.ª), 13 mini (notch), 15 y 16 Pro Max.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (titulos l.104, cuenta l.156, error l.174-182)",
   "problem": "Todo el texto va en `Theme.noche` sobre el azul brillante: 'Tu carta ya va de camino.', el odómetro (`OdometroView` usa `color: Theme.noche` por defecto), 'personas.' y 'Preparando tu primer café'. El error es una tarjeta blanca (`Color.white` con radio 28). El fundador pidió texto blanco sobre azul y nada de tarjetas blancas.",
   "fix": "Usar `.foregroundStyle(Color.white)` en el título (30 heavy, cumple como texto grande) y `OdometroView(..., color: .white)`. Los textos de 15-19 pt deben ir al menos en `.semibold` (blanco sobre #1193FF da ~3,2:1, válido solo para texto grande o negrita). Para el error: quitar `.background(Color.white...)` y poner `.padding(20).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` con el texto en blanco semibold, o un chip `Theme.noche.opacity(0.55)` como `errorPaso` en AltaView l.164. Mantener el botón con `.kithPrimarySobreClaro` (noche/blanco).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (cartaGrande l.125-132) + PasosAlta.swift (ResumenCarta l.297-320, PasoCarta l.217-293)",
   "problem": "La carta 'rara con bordes raros': `ResumenCarta` es un bloque noche con radio 14 metido en un marco blanco con `.padding(10)` y otro radio 14 (radios no concéntricos, que dejan un aro blanco irregular). Además, el 'plegado' es un `scaleEffect(y:)` que aplasta el texto en vez de doblar el papel. El tamaño (`cartaAncho` 241 pt) y la posición tampoco coinciden con la carta de PasoCarta (300 pt, padding 14, radio 24), así que al cambiar de pantalla con `.transition(.opacity)` la carta salta.",
   "fix": "Una sola pieza de carta: papel `Color.white` con `RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)` y texto en `Theme.noche` (etiquetas `.kithDato(11,.semibold)` en `Theme.pizarra`), sin caja noche anidada. Si se mantiene el marco, que el radio exterior sea el interior más el padding (14+10=24). Compartir posición con un `@Namespace` en AltaView y `.matchedGeometryEffect(id: \"carta\", in: ns)` en PasoCarta y EnvioView para que la carta sea la misma y no se funda. Cambiar el plegado por tres paneles con `rotation3DEffect(.degrees(plegado*180), axis: (1,0,0), anchor: .top, perspective: 0.5)`, o simplemente deslizar la carta dentro del sobre (más rápido y más limpio).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/PasosAlta.swift (PasoCarta) + AltaView.swift (pie l.171-196, textoBoton)",
   "problem": "Antes del envío hay un paso extra, 'Abre tu carta / Toca el sello'. Hay que tocar el sello, esperar ~1,6 s a `cartaAbierta` (TrasAbrirCarta) y luego tocar 'Firmar con Apple' o 'Entrar con la demo'. La demo añade además el paso de nombre con 'Firmar y enviar'. El fundador pidió quitarlo y que la carta simplemente se envíe.",
   "fix": "Quitar el estado de sobre cerrado de PasoCarta: entra ya con `fuera = true` y `modelo.cartaAbierta = true` (o eliminar `cartaAbierta` y `TrasAbrirCarta`), con el título 'Esta es tu carta.' y el detalle 'Fírmala y sale hacia quien pueda ayudarte.'. Los botones aparecen enseguida y la firma es el envío. Tras `firmar()` → `enviando = true`, la EnvioView arranca directamente con la carta entrando en el sobre. Valorar que 'Entrar con la demo' rellene el nombre con un valor por defecto editable para ahorrarse la pantalla de nombre.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift (RootView l.41-42)",
   "problem": "La entrega de .alta a .listo cruza el fondo de `Theme.azul` a `Theme.background` (noche #03192E) con `.animation(.smooth, value: app.paso)`. Justo al terminar el envío, la pantalla parpadea a negro y la propuesta aparece sobre noche: es la queja de 'fondos negros'.",
   "fix": "Usar `.background(Theme.azul.ignoresSafeArea())` siempre, o `.background { FondoKith(fondo: app.paso == .listo ? .propuestas : .bienvenida) }`, y asegurarse de que MainTabView/ProposalsView ya pinta `.kithFondo(.propuestas)`. Así el cambio es de azul a azul y no pasa por negro.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (isla durante la espera, l.232-234)",
   "problem": "Mientras se espera a Claude, la isla solo hace un latido de escala de 1.08 (`islaLatido`). Al fundador le encanta la animación de la isla, pero aquí no aporta información: no dice qué pasa ni cuánto falta.",
   "fix": "Durante la espera, si hay `IslaDinamica.rect`, expandir la cápsula como una Live Activity: animar `width` de 126 a `min(ancho - 24, 360)` y `height` de 37 a 64 con `.spring(duration: 0.5, bounce: 0.25)`, con dentro `HStack { PosoView(size: 22); Text(pasoActual.titulo).font(.kithTexto(14, .semibold)).foregroundStyle(.white).contentTransition(.opacity) ; ProgressView().tint(.white) }`. Al llegar la propuesta, contraer con un golpe (`islaGolpe`) y `.sensoryFeedback(.success, trigger: listo)`, y soltar el sobre hacia abajo como entrega. Con Reduce Motion, sin expansión: los pasos en la lista central bastan.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (secuencia l.231-236)",
   "problem": "No hay tope de espera ni salida. Si `/api/propuestas` tarda mucho, el usuario se queda mirando una isla que late sin ninguna opción. Si devuelve `nadieEncaja` o falla, se pasa a .listo sin avisar ni dar feedback de éxito o fracaso.",
   "fix": "Tope de 25 s (ver la incidencia 1). Si pasa más de 8 s, cambiar el texto del paso 4 a 'Claude está leyendo los perfiles uno a uno…', que es honesto. Al terminar: con propuestas → `.sensoryFeedback(.success)` y 'Tu café de esta semana está listo.' (blanco, 30 heavy) durante 700 ms antes de entregar. Con `nadieEncaja` o tope → 'Seguimos buscando. Te avisamos en cuanto haya alguien.' + `Haptics.golpeMedio`, y entrar igualmente.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (cuenta l.142-146 y 147-154)",
   "problem": "Copy contradictorio. Con `candidatos == 0` se dice 'Te avisamos en cuanto haya alguien' y justo debajo aparece 'Preparando tu primer café' mientras se sigue esperando. 'Kith está buscando entre / 214 / personas.' queda partido en tres líneas en vertical.",
   "fix": "Con 0 candidatos, saltar los pasos 2 y 3 y mostrar solo 'Claude elige…'. Unificar la frase en una línea con el número: `HStack(alignment: .firstTextBaseline) { OdometroView(...size: 56, color: .white); Text(\"personas en tu comunidad\").font(.kithTexto(17,.semibold)) }` como detalle del paso 'Mirando tu comunidad'.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (accesibilidad)",
   "problem": "Con VoiceOver, los ~7-20 s del envío son mudos: los títulos cambian sin anunciarse, el sobre (decorativo) no está oculto y `OdometroView` dice 'N personas' sin contexto. Nadie oye 'Carta enviada' ni cuándo está lista la propuesta. Además, la cuenta y el error se colocan con `.position` absoluta (`y0 + altoSobre/2 + 120/150`), así que con Dynamic Type grande o en un SE se salen de la pantalla o se solapan con el sobre.",
   "fix": "Poner `.accessibilityHidden(true)` en `sobre` y `cartaGrande`. En cada cambio de paso: `AccessibilityNotification.Announcement(\"Carta enviada\" / paso.titulo / \"Tu café está listo\").post()`. Agrupar cada fila con `.accessibilityElement(children: .combine)` y `.accessibilityValue(done ? \"hecho\" : \"en marcha\")`. Sustituir el `.position` de `cuenta` y `error` por un `VStack { Spacer(); pasos; Spacer() }` con `.padding(.top, y0 + altoSobre/2)`, dentro de un `ViewThatFits` o `ScrollView` para Dynamic Type de accesibilidad.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (error / prepararIntento l.175, 186-191)",
   "problem": "'Reintentar' llama a `prepararIntento()`, que reinicia toda la coreografía: la carta vuelve a salir, se repliega y se vuelve a sellar (~3 s) cuando ya estaba sellada. `resultado` e `islaGolpe` no se reinician. Cada reintento dispara otro POST /api/perfil, que tiene límite por hora (`perfil:${yo}` en server/api/app.ts l.909).",
   "fix": "Separar la animación de la petición: `@State var sellado = false`. En `secuencia()`, `if !sellado { await plegarYSellar(); sellado = true }`. Al reintentar, mantener el sobre sellado en el centro, mostrar el paso 'Leyendo tu carta' con spinner y repetir solo la petición. Reiniciar también `resultado = nil; islaGolpe = false`. Desactivar 'Reintentar' mientras hay una petición en curso.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (l.64) + AltaView.swift (l.42)",
   "problem": "EnvioView pinta su propio `FondoKith(fondo: .bienvenida)` dentro del ZStack de AltaView, que ya pinta el mismo fondo. Durante la animación más cargada hay dos `TimelineView` con el shader Metal a 30 fps más dos `blur(opaque:)` de pantalla completa: riesgo de tirones en el plegado y el vuelo a la isla.",
   "fix": "Quitar `FondoKith(fondo: .bienvenida)` de `EnvioView.escena` (AltaView ya lo pone detrás). Si EnvioView tiene que funcionar sola en la preview, añadirlo solo en el `#Preview`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (plegarYSellar l.257-261)",
   "problem": "Al caer el sello se disparan en el mismo frame `g3` (Haptics.sello, rígido 0.9) y `g2` (golpeMedio): dos impactos superpuestos que se notan como uno solo y borroso. El título 'Tu carta ya va de camino.' entra 170 ms después, así que la sensación de 'enviado' llega partida.",
   "fix": "Quitar `g2 += 1` en ese punto, dejando solo `Haptics.sello`. Usar `golpeMedio` al empezar el vuelo hacia la isla (`salidaIsla`) y `.success` al llegar la propuesta, para tener una escala clara: sello, salida, llegada. Mostrar el título en el mismo `withAnimation` del sello, con el copy más directo 'Carta enviada.'.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/DatosFinalesView.swift (archivo completo)",
   "problem": "Código muerto: no hay ninguna referencia a `DatosFinalesView` en ios/Kith. Además incumple la marca y lo que pidió el fundador: fuentes del sistema (`.system(.title, design: .rounded)`, `.system(estilo)`) en vez de Allo, texto `Theme.noche` sobre azul, campos sobre `Color.white.opacity(0.94)` (tarjetas blancas), `error = Theme.noche` (el error no se distingue del texto), `BotonDatosStyle` duplicando `PrimaryButtonStyle`, previews en `.dark` y un paso más en el alta, cuando se pidió menos.",
   "fix": "Borrar el archivo. Si hace falta el correo (`/api/registro` vía `app.registrar`), pedirlo más tarde en Yo o tras el primer café, con fuentes `.kithTexto`/`.kithDisplay`, texto blanco, campos con `kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius))`, errores en un chip `Theme.noche.opacity(0.55)` con `Theme.errorSobreNoche`, y `SoftPressStyle(base: .kithPrimarySobreClaro)`.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/ObjetosMarca.swift (PosoView l.14-15)",
   "problem": "El sello del sobre en EnvioView pinta el símbolo con un `LinearGradient` de `Theme.accent` a `Theme.noche`: dos tintas, cuando la marca fija pide el logo a una sola tinta.",
   "fix": "`KithArtwork(mark: .symbol).fill(Theme.noche)` (o `Theme.accent` sólido) en PosoView.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Onboarding/EnvioView.swift (l.89, 92)",
   "problem": "Restos sin uso: `.padding(.horizontal, 0)` no hace nada y `@State salidaIsla` está declarado entre funciones, lejos del resto del estado.",
   "fix": "Eliminar `.padding(.horizontal, 0)` y mover `salidaIsla` al bloque `// Isla` de @State.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "Yo no tiene fondo propio: el ScrollView no lleva .kithFondo, así que se ve el Theme.background (noche #03192E) que pone RootView. Es la pestaña que más se ve en negro. La fila \"Repaso semanal\" usa Theme.surface (#0A2A47, azul marino), que es un bloque oscuro, y \"Cerrar sesión\" va en Theme.textSecondary (bruma), pensado para fondo noche.",
   "fix": "Añadir .kithFondo(.datos) al ScrollView (o .faro, para que no se repita con Red), en el mismo sitio que NetworkView:41. Poner .foregroundStyle(.white) en el VStack. Cambiar la fila del repaso por `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` en vez de `.background(Theme.surface, …)`, con texto blanco en .kith(.headline) y un chevron a la derecha. Ponerle .buttonStyle(.softPlain) (SoftPressStyle) y quitar .plain. El pie \"Tu agente te pregunta…\" pasa a .kithTexto(15, .semibold) en .white.opacity(0.9), porque es texto pequeño sobre azul y tiene que ir en seminegrita. \"Cerrar sesión\" va en .white con .kith(.headline), dentro de una cápsula .kithGlass, o como texto blanco con subrayado. Nada de bruma.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/App/KithApp.swift",
   "problem": "Con paso == .listo, RootView:42 pone `.background(Theme.background)`, que es noche, detrás de todo el TabView. Cualquier pestaña o transición que no pinte su propio fondo (Yo, SinServidorView, el cambio de pestaña o el rebote del scroll) enseña negro. Por eso salen tantos fondos negros. Además, `.preferredColorScheme(.dark)` en toda la app hace que las hojas, los Form y los menús del sistema salgan en oscuro.",
   "fix": "Cambiar el fondo base por `.background { FondoKith(fondo: .red) }`, o por Theme.azul a pantalla completa como reserva (`(app.paso == .listo ? Theme.azul : Theme.azul).ignoresSafeArea()`, que se queda en `Theme.azul.ignoresSafeArea()`), para que lo que asome nunca sea negro. Mantener .dark solo si el cristal y la barra lo necesitan; en las hojas de Red/Me poner siempre el fondo de forma explícita (ver los puntos siguientes). Es un cambio de una línea fuera de Red/Me y no choca con Álvaro.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "La hoja WeeklyReviewView usa .presentationBackground(Theme.background), que es noche. El TextField va sobre Theme.surface (marino), el botón Enviar usa .kithPrimary (fondo azul #1193FF con texto noche) y Hablar usa .kithSecondary (cristal con borde Theme.line marino). Es una hoja oscura que no sigue la marca. Si solo se cambia el fondo a azul, el botón .kithPrimary queda invisible: azul sobre azul.",
   "fix": "En MeView:51 cambiar por `.presentationBackground { FondoKith(fondo: .faro) }`. Dentro de WeeklyReviewView: `.foregroundStyle(.white)`, título en .kithDisplay(28, .heavy, relativeTo: .title) y «Ahora mismo» en .kithTexto(16, .semibold). TextField con `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))` y sin Theme.surface. Enviar pasa a `.buttonStyle(.kithPrimarySobreClaro)` (noche con texto blanco) y el ProgressView a `.tint(.white)`. Hablar pasa a cápsula de cristal sin el borde Theme.line. Añadir `.sensoryFeedback(Haptics.confirmar, trigger: …)` al enviar con éxito.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesEnRed.swift",
   "problem": "La tarjeta de entrada a Presentaciones (PresentacionesEntrada) usa `.background(Theme.surface)`, un bloque marino #0A2A47 con texto blanco y chevron cielo, en medio de la pantalla azul de Tus kith, donde las demás filas son blancas. Parece una pieza de otra app (el estilo oscuro de antes), y cuando hay pendientes no destaca: es solo una línea de texto gris (textSecondary).",
   "fix": "Sustituir el fondo por el mismo componente de tarjeta que las filas (ver el punto de unificar tarjetas): cristal `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` con texto blanco. A la izquierda, el icono Image(\"KithRed\") a 36 pt. Con pendientes > 0, una cápsula Theme.noche con la cifra en blanco en .kithDato(15, .bold) y un latido suave (scale 1→1.06, repetido; quieto con Reduce Motion). El subtítulo va en .kithTexto(15, .semibold) blanco. Botón con .softPlain y `.sensoryFeedback(Haptics.elegir, trigger:)`. Accesibilidad: `.accessibilityValue(\"\\(pendientes) pendientes\")`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "La hoja de Presentaciones (NetworkView:60-63) usa .presentationBackground(Theme.background), que es noche, mientras que PresentacionesView pinta además su propio .kithFondo(.red). Al arrastrar la hoja o mientras aparece se ve noche por los bordes. Y como Tus kith sigue debajo con el mismo FondoKith(.red), corren a la vez dos shaders Metal a 30 fps con el mismo dibujo, lo que hace que la hoja parezca una copia de la pantalla de detrás.",
   "fix": "Cambiar por `.presentationBackground { FondoKith(fondo: .match) }` (otro dibujo de burbujas, para que se note la capa) y quitar `.kithFondo(.red)` de PresentacionesView:33 para que solo haya un shader por capa. Añadir `.presentationCornerRadius(Theme.cardRadius)` y `.presentationDragIndicator(.visible)`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesView.swift",
   "problem": "En PresentacionDetalle la barra de acciones fija (safeAreaInset) lleva `.background(Red.fondo)`, que es Theme.cielo liso: una franja celeste opaca que corta las burbujas de fondo. Además se pintan tres fondos a la vez: `.kithFondo(.red)`, `.presentationBackground(Red.fondo)` y la tarjeta blanca 0.95 encima.",
   "fix": "Quitar `.background(Red.fondo)` de la barra y usar `.kithGlass(in: Rectangle())` o, mejor, `.background(.ultraThinMaterial.opacity(0))` con los botones flotando sobre el fondo. Quitar `.presentationBackground(Red.fondo)` y dejar solo `.presentationBackground { FondoKith(fondo: .match) }`, sin `.kithFondo` dentro. La tarjeta de contenido pasa al componente común (punto siguiente).",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/RedTokens.swift",
   "problem": "Hay tres o cuatro tarjetas distintas en el área: blanca opaca (ConnectionRow y ProfileCard: Color.white con radio 28), blanca al 0.94 (estado vacío de Network y estados de PresentacionesView), blanca al 0.95 (Red.tarjeta con radio 20 en PresentacionCard y PresentacionCompacta) y marina (PresentacionesEntrada). Radios de 20 y 28 mezclados, ninguna con `style: .continuous` ni con la sombra de la marca. Esto es justo el \"los bordes raros, no sigue el estilo\" del que se queja Ángel.",
   "fix": "Crear en Theme.swift un único modificador `kithTarjeta()`: `.padding(16).background(Color.white.opacity(0.92), in: .rect(cornerRadius: Theme.cardRadius, style: .continuous)).shadow(color: Theme.noche.opacity(0.10), radius: 16, y: 6)`, sin trazo. Si se quiere la variante de cristal, `.kithGlass(in:)` con texto blanco. En RedTokens, `Red.tarjeta` pasa a Color.white.opacity(0.92) y `Red.cardRadius` = Theme.cardRadius. Aplicarlo en ConnectionRow, ProfileCard, PresentacionCard, PresentacionCompacta, PresentacionDetalle, en los estados vacío, cargando y error de PresentacionesView y en el vacío de NetworkView. Así se borran los cinco `.background(Color.white…)` repartidos por las vistas.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "El estado vacío (vacio, líneas 73-87) es una tarjeta blanca al 0.94 detrás de DosTazas y del texto. Ángel ha pedido que no haya tarjetas blancas detrás del contenido: va sobre el azul y en blanco. El titular \"Tus kith\" y el contador \"N personas\" van en Theme.noche, cuando la marca pide blanco sobre azul. El botón \"+\" es un círculo blanco opaco que no se parece al resto.",
   "fix": "vacio: quitar `.padding(18).background(Color.white.opacity(0.94)…)`, poner el texto en `.foregroundStyle(.white)` con .kithDisplay(24, .heavy) (texto grande: 3,2:1 vale) y añadir una línea de apoyo en .kithTexto(16, .semibold). El botón se queda en .kithPrimarySobreClaro. Titular: `.foregroundStyle(.white)` y quitar `.foregroundStyle(Theme.noche)` de la línea 40. Contador: .kithDato(15, .semibold) en blanco. Botón \"+\": Image(systemName: \"plus\") en blanco dentro de `.kithGlass(in: Circle())` 44×44, con .buttonStyle(.softPlain) y `.sensoryFeedback(Haptics.elegir, trigger: meeting)`. Ojo: en ConnectionRow el texto se queda en noche y pizarra si la fila sigue siendo blanca. Si la fila pasa a cristal, cambiarlo a blanco y blanco al 0.85 seminegrita.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionAcciones.swift",
   "problem": "Presentar a dos personas, el gesto social más valioso de la app, no tiene recompensa: al pulsar \"Presentarlos con un café\" solo vibra (sello) y el cuerpo cambia a un texto de espera con dos puntos. No hay momento de \"has unido a dos personas\" ni nada que se acumule y se vea, y la tarjeta compacta pasa a \"Presentación en marcha\" sin más.",
   "fix": "En PresentacionContenido, al pasar (.presentas, .sugerida) → .propuesta: animar CabeceraTrio. El punto azul del conector (Circle de 12 pt) viaja de izquierda a derecha y el Capsule se rellena con Red.accion usando Red.encaje. Después, un estallido breve de 6-8 burbujas pequeñas Theme.cielo saliendo del punto (como mucho 0,8 s; con Reduce Motion, solo un fundido). Usar Haptics.sello al final, no al pulsar. Copy de cierre: \"Hecho. Le has abierto una puerta a Carla.\" en .kithDisplay(20, .bold). En PresentacionesEntrada y en Yo, mostrar un contador acumulado y discreto, \"Has presentado a N personas\", calculado con `app.presentaciones.filter { $0.papel == .presentas && $0.estado != .sugerida }.count`. Es reconocimiento, no una racha ni un contador que meta presión: nada de patrones oscuros.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Red/RedTokens.swift",
   "problem": "Hay dos botones principales distintos en la misma área. BotonPrincipal (.redPrincipal) es una cápsula azul #1193FF con texto noche, de 50 pt, sin escala al pulsar y sin vibración. PrimaryButtonStyle (.kithPrimarySobreClaro) es una cápsula noche con texto blanco, de 52 pt, con muelle y vibración. En Tus kith el principal es noche y al abrir una presentación pasa a azul. BotonSecundario usa Theme.hielo, otro estilo más.",
   "fix": "Hacer que BotonPrincipal delegue en PrimaryButtonStyle: `static var redPrincipal: PrimaryButtonStyle { PrimaryButtonStyle(sobreClaro: true) }` (noche y blanco, válido sobre tarjeta blanca y sobre azul), o borrar BotonPrincipal y cambiar los cinco usos a .kithPrimarySobreClaro. BotonSecundario: cápsula Theme.hielo con texto noche, más la misma escala 0.97 y Haptics.pulsar que PrimaryButtonStyle, con alto Theme.buttonHeight.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Red/RedTokens.swift",
   "problem": "Los tokens de Red rompen la jerarquía y el código que los usa. Red.textoSecundario == Red.texto == Theme.noche, así que no hay segundo nivel de texto. Red.accentSoft == Red.otroSoft == Theme.hielo, así que en ChipLado \"Le aportas\" y \"Te aporta\" salen del mismo color, aunque el comentario dice blanco frente a azul. Red.otro es noche, aunque CabeceraTrio dice \"blanco = la otra persona\". Red.linea (cielo) sobre tarjeta blanca da 1,6:1 y el conector apenas se ve.",
   "fix": "textoSecundario = Theme.pizarra; textoTerciario = Theme.lineaFuerte (o pizarra con opacity 0.8); accentSoft = Theme.cielo.opacity(0.45), con su texto `sobreAccentSoft` = Theme.azul700; otroSoft = Theme.hielo; linea = Theme.bruma. Si hacen falta tokens nuevos, añadirlos en Theme.swift (p. ej. `static let cieloSuave = cielo.opacity(0.45)`) y no poner hex en las vistas. Corregir el comentario de CabeceraTrio.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesView.swift",
   "problem": "Los estados vacío, cargando y error son tarjetas blancas al 0.94 con minHeight 240-280: cajas grandes y vacías sobre el azul. El vacío usa un SF Symbol \"person.2\" con `.font(.system(size: 36))`, que se sale del sistema de marca. El cargando dice \"Preparando tu café\", copy de otra pantalla. El pie \"Eso es todo esta semana\" es una píldora blanca más. El titular usa Red.titularPantalla (28) y en Tus kith es kithDisplay(34, .heavy): los tamaños no cuadran entre la pantalla y su hoja.",
   "fix": "Vacío: sin tarjeta, sobre el azul en blanco. Image(\"KithRed\") o DosTazas(size: 72) en vez de person.2, \"Nada por ahora\" en .kithDisplay(24, .heavy) y el cuerpo en .kithTexto(16, .semibold), todo en blanco. Cargando: dos o tres siluetas fantasma con forma de PresentacionCompacta, en cristal y con `.redacted(reason: .placeholder)`, y el copy \"Buscando a quién presentarte…\". Error: texto blanco y .kithPrimarySobreClaro, sin tarjeta. Pie: Text en blanco al 0.85, .kithTexto(14, .semibold), sin cápsula. Titular: .kithDisplay(34, .heavy, relativeTo: .largeTitle) en blanco, como en Tus kith.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Me/ProfileCard.swift",
   "problem": "La ficha de Yo es una tarjeta blanca plana con separadores Theme.hielo de 2 pt (una línea apenas visible y gruesa) y las etiquetas \"Busca/Ofrece/Cómo escribirte\" en pizarra 14 medium. No tiene presencia: es la carta de presentación del usuario y parece un formulario. Las listas busca y ofrece van unidas con \" · \" en un solo párrafo en vez de chips.",
   "fix": "Usar el componente común kithTarjeta() con style .continuous. Cabecera con avatar de 64 pt y un anillo de 3 pt Theme.accent (`.overlay(Circle().strokeBorder(Theme.accent, lineWidth: 3))`), nombre en .kithDisplay(26, .heavy). Etiquetas en .kithTexto(13, .semibold) Theme.azul700 en mayúsculas pequeñas (.textCase(.uppercase), tracking 0.6). Busca y ofrece en FlowLayout de chips: cápsula Theme.hielo con texto noche en .kithTexto(15, .medium) para lo que buscas y Theme.cielo.opacity(0.45) para lo que ofreces. Separador de 1 pt Theme.lineaClara en lugar de 2 pt hielo. Mantener BloqueRevelado tal cual, porque lo usa la cascada del alta.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "Yo no da nada a cambio: solo hay ficha, repaso y cerrar sesión. Tiene el wordmark y el titular \"Yo\" a la vez (redundante) y ningún resumen de lo que has construido (kith, cafés, presentaciones). Ángel quiere un \"Yo pulido\" y \"quiero más app\".",
   "fix": "Quitar el Text(\"Yo\") y dejar KithWordmark(tinta: .white, alto: 24) como cabecera (mantener la pulsación larga para ajustes). Debajo de ProfileCard, una fila de tres cifras en cristal (`.kithGlass(in: Capsule())`): \"N kith\", \"N cafés\", \"N presentaciones\", con .kithDato(28, .heavy) en blanco y la etiqueta en .kithTexto(13, .semibold) al 0.85. Las cifras entran con contentTransition(.numericText()) y Haptics.golpeSuave al aparecer. Los datos son los que ya están en app.presentaciones y en /red, sin endpoints nuevos.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionCompacta.swift",
   "problem": "La variante destacada pinta un `strokeBorder(Red.accion, lineWidth: 1.5)` encima de la tarjeta blanca: es el borde raro que Ángel señala. El rótulo azul accent sobre blanco en .footnote semibold da 3,2:1 y no llega a AA en texto pequeño.",
   "fix": "Quitar el overlay del borde. Para destacar, usar sombra de color, `.shadow(color: Theme.accent.opacity(0.35), radius: 18, y: 8)`, y un punto Theme.accent de 8 pt junto al rótulo. Rótulo en Theme.azul700 (5,1:1 sobre blanco) en vez de Red.accion. Usar la misma corrección de color en PresentacionContenido:51 (\"Presentación de tu red\").",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "FilaFantasma, el esqueleto de carga, es un rectángulo blanco al 0.84 que parpadea entre 0.8 y 1 en 3,5 s: apenas se mueve y parece una tarjeta rota. ConnectionRow no tiene efecto al pulsar y \"Valorar\" es un texto azul700 suelto, cuando valorar es la acción que pide más reacción.",
   "fix": "FilaFantasma: la forma de ConnectionRow (círculo de 44 pt y dos barras redondeadas) en cristal (`.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`), con un brillo que recorre de izquierda a derecha un LinearGradient blanco al 0.25 (estático con Reduce Motion). \"Valorar\": cápsula pequeña Theme.hielo con texto Theme.azul700 en .kithTexto(15, .semibold), de minTouch 44 y con .softPlain. \"Os sirvió\": Label con checkmark.seal.fill en Theme.azul700.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionPiezas.swift",
   "problem": "Hay dos componentes de avatar con estilos distintos. AvatarPresentacion pone las iniciales en noche sobre Theme.accent (#1193FF) y PersonAvatar (Components.swift) en noche sobre Theme.cielo. La misma persona sale de un color en Tus kith y de otro en Presentaciones. SiluetaCiega no usa el recurso de marca AvatarCiego, que BlindAvatar sí usa.",
   "fix": "Hacer que AvatarPresentacion envuelva PersonAvatar(nombre:fotoUrl:size:) y quitar `letras`. Dejar SiluetaCiega usando Image(\"AvatarCiego\") como BlindAvatar, o directamente BlindAvatar(size:) con la etiqueta de accesibilidad que se le pase.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "La hoja de ajustes de demo (ajustesDemo) usa un Form con `.background(Theme.background)` noche. Es interna, pero en la demo en directo se abre delante del jurado para preparar el iPhone.",
   "fix": "`.scrollContentBackground(.hidden).background { FondoKith(fondo: .datos) }`, o `.presentationBackground { FondoKith(fondo: .datos) }` en la hoja, con las filas en `.listRowBackground(Color.white.opacity(0.9))`. Es de prioridad baja: tocarla solo si sobra tiempo.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesCaptura.swift",
   "problem": "Las capturas y previews (PresentacionesCaptura y #Preview de PresentacionEjemplos) fuerzan `.preferredColorScheme(.dark)`, y `detalle()` pinta `Red.fondo.ignoresSafeArea()` (cielo liso) detrás de la hoja, así que no reflejan lo que se ve en la app. Los comentarios de NetworkView:120 (\"Gabarito… Onest… Martian Mono\") y de RedTokens:23 (\"Cuando entre Allo…\") están desfasados.",
   "fix": "En `detalle()` sustituir Red.fondo por `FondoKith(fondo: .red)`. Quitar el .preferredColorScheme(.dark) local, que ya lo pone la app. Actualizar los comentarios: \"nombre en Allo bold, puesto en Allo regular, dónde y cuándo con cifras tabulares\" y \"Tipografía Allo vía Font.kith\".",
   "impact": "bajo"
  }
 ]
}
```
---

## 

```json
{
 "issues": [
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "Yo no tiene fondo de marca: el ScrollView no lleva .kithFondo, así que se ve el Theme.background (#03192E, noche) que RootView pinta cuando paso == .listo. Es la pantalla negra más visible de esta zona. Además, el texto hereda Theme.textPrimary (blanco) sobre noche, y el botón 'Repaso semanal' usa Theme.surface (#0A2A47), un rectángulo azul marino.",
   "fix": "En el ScrollView de MeView añadir `.kithFondo(.datos)` (o `.red` para seguir la familia de Tus kith) justo antes de `.toolbar(.hidden...)`, igual que NetworkView:41. Cambiar el botón Repaso por un `Button` con `.buttonStyle(.kithSecondary)`, o una fila `kithGlass(in: .rect(cornerRadius: Theme.cardRadius))` con el texto en blanco semibold. Pasar el texto auxiliar de Theme.textSecondary a `Color.white.opacity(0.9)` con `.kithTexto(14, .semibold)`, porque el blanco regular pequeño sobre #1193FF no llega a 4,5:1. 'Cerrar sesión' en blanco semibold.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionAcciones.swift",
   "problem": "Texto fijo con el nombre de la demo: en (.presentas, .sugerida) la nota dice 'Carla decide si quiere conocerle.' (línea 42) y el pie 'Carla decide. Si no quiere, nadie se entera.' (línea 45). Con cualquier usuario real sale 'Carla' aunque la persona sea otra, y con una mujer el 'conocerle' tampoco encaja. Rompe la confianza justo en el momento social clave.",
   "fix": "Usar `let otra = vista.otra?.pila ?? \"La otra persona\"` y escribir `\"\\(otra) decide si quiere conocer a \\(vista.quien.pila).\"` y `pie(\"\\(otra) decide. Si no quiere, nadie se entera.\")`.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesEnRed.swift",
   "problem": "PresentacionesEntrada, la tarjeta de entrada de Tus kith, usa Theme.surface (#0A2A47), texto Theme.textPrimary/textSecondary y chevron Theme.cielo: un bloque azul marino oscuro sobre el fondo azul brillante, el único elemento oscuro de la pantalla. Además, el contador de pendientes solo es texto: no hay badge ni pulso que invite a entrar.",
   "fix": "Cambiar `.background(Theme.surface, in: .rect(cornerRadius: Theme.cardRadius))` por `.kithGlass(in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))`, título en blanco `.kithDisplay(17,.bold)` y subtítulo en `Color.white` `.kithTexto(15,.semibold)`. Si `pendientes > 0`: badge circular `Text(\"\\(pendientes)\")` en `Theme.noche` sobre `Color.white` a la derecha, con `.contentTransition(.numericText())`, y un pulso suave (`.symbolEffect(.pulse)` o escala 1→1.04 repetida, que se apaga con Reduce Motion). Añadir `.buttonStyle(SoftPressStyle())` (o PulsadoSuave) en lugar de `.plain`, para que hunda al pulsar, y `.sensoryFeedback(Haptics.elegir, trigger:)` al abrir.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesEnRed.swift",
   "problem": "Presentar no tiene recompensa social. En PresentacionesHoja.hacer(_:en:) se ignora el Bool que devuelven app.presentar, app.responder y app.pedir: no hay confirmación de éxito, la hoja de detalle se queda abierta y la única respuesta es el impacto 'sello' que se dispara antes de llamar al servidor. Presentar a dos personas, el gesto más generoso de la app, pasa sin celebración.",
   "fix": "Hacer que `hacer` devuelva el Bool y, si sale bien en .presentar/.proponerCafe: `.sensoryFeedback(.success, trigger: hecho)`, animar el conector de CabeceraTrio hasta 'unidos' (azul, con el punto que late una vez) y mostrar un rótulo de cristal arriba (`kithGlass(in: Capsule())`) con «Has presentado a \\(otra) y \\(quien). Buen kith.». Cerrar la hoja de detalle a los ~1,2 s. Para .aceptar: el mismo patrón con «Hecho. Os avisamos para el café.» Añadir en Yo un contador 'Has presentado a N personas' (ver la incidencia de Yo). Nada de rachas ni presión: es recompensa positiva y no un patrón oscuro.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesEnRed.swift",
   "problem": "Los errores no se ven y el estado .error nunca se usa. PresentacionesHoja.carga solo devuelve .cargando o .datos; si cargarPresentaciones falla, la lista sale vacía con 'Nada por ahora' (mentira), y el error va a app.errorMessage, cuya alerta cuelga de RootView mientras hay una hoja presentada: SwiftUI no muestra una alerta desde un presentador que ya está presentando, así que el fallo es silencioso. Lo mismo con presentar/aceptar/pedir dentro de la hoja (con pedido=true ya puesto en local y sin vuelta atrás) y con RatingView.",
   "fix": "Hacer que `AppModel.cargarPresentaciones()` devuelva `Bool` (está en Services, pedir al dueño o en un cambio mínimo) y guardar `@State var fallo = false` en PresentacionesHoja: `carga` devuelve `.error` si fallo. Para las acciones, poner en la hoja un `.alert` local enlazado a `app.errorMessage` (o un rótulo de error en cristal dentro de la hoja). En PresentacionAcciones, si la acción falla, volver `pedido = false`, lo que obliga a recibir el resultado vía callback async.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "Las hojas de presentaciones usan `.presentationBackground(Theme.background)` (línea 63, noche): al arrastrar la hoja o mientras el fondo Metal arranca se ve una banda negra/noche alrededor. En PresentacionesView.PresentacionDetalle, el `safeAreaInset` de abajo pinta `.background(Red.fondo)` (Theme.cielo liso) y `.presentationBackground(Red.fondo)`, lo que crea una franja celeste plana que corta las burbujas.",
   "fix": "Usar `.presentationBackground { FondoKith(fondo: .red) }` en NetworkView:63, como ya hace la hoja de Rating en la línea 68, y en PresentacionDetalle (PresentacionesView.swift:133). En el safeAreaInset quitar `.background(Red.fondo)` y poner `.kithGlass(in: .rect)` o nada, porque los botones ya tienen fondo propio. Quitar el `.kithFondo(.red)` duplicado de la hoja si presentationBackground ya lo pinta.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "Todo va en tarjetas blancas sobre el azul: ConnectionRow (`Color.white`), el estado vacío (`Color.white.opacity(0.94)`), las FilaFantasma (`Color.white.opacity(0.84)`) y el botón + (círculo blanco). Además, el texto suelto ('Tus kith', 'N personas') va en Theme.noche. No sigue el lenguaje pedido (contenido en blanco sobre el azul, cristal) y se ve pesado.",
   "fix": "ConnectionRow: `.background` → `.kithGlass(in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))`; nombre en `Color.white` `.kithDisplay(17,.bold)`, puesto/empresa en `Color.white` `.kithTexto(15,.semibold)`, dato de lugar en `Color.white.opacity(0.85)` `.kithDato(12,.semibold)`. 'Valorar' como cápsula pequeña `Theme.noche` con texto blanco (PrimaryButtonStyle sobreClaro, compacto). Título y contador en blanco: quitar `.foregroundStyle(Theme.noche)` de la línea 40. Botón +: `.kithGlass(in: Circle())` con icono blanco. Estado vacío sin caja: DosTazas, el texto en blanco y el botón `.kithPrimarySobreClaro` directamente sobre el fondo. FilaFantasma: `kithGlass` + brillo que recorre (gradiente blanco 0→0.25→0 con offset animado), con un pulso de opacidad 0.5↔1 real en vez del 0.8↔1 de 3,5 s, que no se percibe.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesView.swift",
   "problem": "La lista y el detalle de presentaciones usan cajas blancas (Red.tarjeta = white 0.95, `Color.white.opacity(0.94)` en cargando/error/vacío, cápsula blanca 'Eso es todo esta semana', ficha en blanco). El texto se apoya en Red.texto = Theme.noche. Choca con el resto (cristal y blanco sobre azul) y tiene el aspecto de 'carta rara' que el fundador rechaza.",
   "fix": "Cambiar el token `Red.tarjeta` en RedTokens.swift (afecta a PresentacionCompacta y PresentacionCard) a un modificador `kithGlass(in: .rect(cornerRadius: Red.cardRadius, style: .continuous))` y `Red.texto`/`textoSecundario` a `Color.white` (secundario en semibold). Cargando/error/vacío sin caja: contenido centrado en blanco sobre el fondo. 'Eso es todo esta semana': quitar la cápsula y poner texto blanco `.kithTexto(14,.semibold)` con opacidad 0.85. Ficha de detalle: `kithGlass` en vez de `Color.white.opacity(0.95)`. ChipLado: `Theme.noche.opacity(0.35)` / `Color.white.opacity(0.18)` en lugar de hielo. Como RedTokens es el único sitio, el cambio queda acotado y no pisa la lógica de #91/#59.",
   "impact": "alto"
  },
  {
   "file": "ios/Kith/Views/Me/ProfileCard.swift",
   "problem": "ProfileCard es una tarjeta blanca plana con separadores de 2 pt en Theme.hielo: parece un formulario, no 'tu carta'. No muestra la marca 'verificado por Nova' ni los datos de tu actividad, y en Yo no hay ninguna recompensa (cafés, kith, presentaciones hechas). Tampoco se puede editar desde aquí: busca/ofrece solo cambian con el repaso semanal por voz.",
   "fix": "Fondo `kithGlass(in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))`, nombre en blanco `.kithDisplay(26,.heavy)`, subtítulo blanco semibold, etiquetas ('Busca', 'Ofrece') como `sectionLabel()` en blanco 0.8 y valores como chips blancos (`Text` en cápsula `Color.white.opacity(0.18)`) en lugar de unirlos con ' · '. Sin líneas de hielo: espaciado de 16. En MeView, encima de la tarjeta, una fila de 3 contadores (Cafés · Kith · Presentaciones) con `.kithDisplay(28,.heavy)` y `.contentTransition(.numericText())` que cuentan al aparecer (usar `PatronAnillos.shared.contar` con mesura). Los números salen de `app.presentaciones` y de `red()`. Mantener el parámetro `revelados`, que se usa en el alta.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "Jerarquía y descubribilidad de Yo: el wordmark solo se puede pulsar con long-press oculto (bien para la demo), pero el título 'Yo' y el wordmark compiten arriba. 'Repaso semanal (30 s)' parece un rectángulo de lista sin icono ni affordance. 'Cerrar sesión' no pide confirmación (un toque saca al usuario y borra el token en mitad de la demo) y no tiene haptic.",
   "fix": "Quitar el `Text(\"Yo\")` grande o el wordmark: dejar el KithWordmark (tinta blanca) como cabecera con el long-press, y el nombre de la persona dentro de la tarjeta. Repaso: fila de cristal con `Image(systemName: \"waveform\")` + 'Repaso de 30 s' + chevron, con `.buttonStyle(SoftPressStyle())`. Cerrar sesión: `.confirmationDialog(\"¿Cerrar sesión?\", ...)` con botón `role: .destructive` y `.sensoryFeedback(.warning, trigger:)`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Me/MeView.swift",
   "problem": "WeeklyReviewView va sobre `.presentationBackground(Theme.background)` (noche) con el TextField en Theme.surface: otra pantalla oscura. Al aparecer habla sola (voice.speak) sin aviso, y si el permiso de voz se deniega, `try? voice.startListening()` falla sin decir nada. Al enviar no hay haptic de éxito; solo se cierra.",
   "fix": "`.presentationBackground { FondoKith(fondo: .datos) }`. TextField sobre `kithGlass(in: .rect(cornerRadius: 16))` con texto blanco. Si `voice.authorize()` devuelve false, ocultar 'Hablar' o mostrar 'Activa el micrófono en Ajustes'. Hacer que 'Hablar' tenga un anillo que late mientras escucha (apagado con Reduce Motion) y `.sensoryFeedback(.success, trigger: enviado)` antes del `dismiss()`, junto a un rótulo 'Hecho, tu agente lo tiene' de 0,8 s. Botón Enviar: `.kithPrimarySobreClaro`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "Las filas de Tus kith no se pueden tocar: no hay detalle de la persona (qué os dijisteis, la pregunta del café, cómo contactar, a quién podrías presentarla). El único gesto es 'Valorar'. La red no da ganas de volver: es una lista estática sin acción social.",
   "fix": "Hacer la fila un `Button` (SoftPressStyle, `Haptics.elegir`) que abra una hoja `.presentationDetents([.medium,.large])` con `FondoKith(.red)`: avatar grande, puesto/empresa, 'Os conocisteis en \\(donde) · \\(dia)', `conexion.pregunta` si existe, y acciones 'Valorar' (si `servido == nil`) y 'Presentar a alguien' (lleva a la hoja de presentaciones filtrada por `conexionId`). Añadir `.contextMenu` con las mismas acciones. Accesibilidad: `.accessibilityElement(children: .combine)` + `.accessibilityHint(\"Abre la ficha\")`; hoy está en `.contain` y el avatar va oculto.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "Faltan respuestas de carga y refresco: `.refreshable` no da ningún haptic, y cuando llegan nuevas conexiones o presentaciones no hay animación. El conteo 'N personas' cambia de golpe. Tras valorar, la hoja hace `cargar()` y la fila salta de 'Valorar' a 'Os sirvió' sin transición.",
   "fix": "Añadir `.sensoryFeedback(.success, trigger: conexiones?.count)` cuando el número sube, `.contentTransition(.numericText())` en el contador y `.animation(.smooth, value: conexiones)` en el VStack. En ConnectionRow, envolver el bloque derecho con `.transition(.scale.combined(with: .opacity))` y `.animation(.spring(duration:0.35,bounce:0.3), value: conexion.servido)`. 'Os sirvió' con `Image(systemName: \"checkmark.circle.fill\")` y `.symbolEffect(.bounce, value: conexion.servido)`.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Encounter/RevealView.swift",
   "problem": "RatingView (se abre desde Tus kith) pone dos botones idénticos 'No'/'Sí' con el mismo estilo noche, sin diferencia visual ni recompensa. Al pulsar llama a onDone() sin esperar a ver el feedback y la hoja se cierra de golpe. 'Más tarde' en noche regular sobre azul. Comparte archivo con el flujo de encuentro, que no es de este stream.",
   "fix": "Cambio mínimo y visual: 'Sí' con `.kithPrimarySobreClaro` y 'No' con `.kithSecondary` (cristal), textos en blanco. Tras valorar: `PosoView` hace bounce, `.sensoryFeedback(.success)` y un `Task.sleep(0.6 s)` antes de `onDone()`, para que se vea el gesto. 'Más tarde' en blanco semibold. Coordinar con el dueño de Encounter en el tablón.",
   "impact": "medio"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionesView.swift",
   "problem": "Textos y animaciones de la hoja de presentaciones: el estado de carga dice 'Preparando tu café' (no tiene que ver con presentaciones), el vacío ('Esta semana no hay nadie que encaje') no explica de dónde salen las presentaciones y usa un SF Symbol genérico `person.2` de 36 pt en un sistema system font. El título usa `Red.titularPantalla` (= .kith(.title)) en vez del `kithDisplay(34,.heavy)` del resto. La entrada se anima dos veces: `.entradaKith(0.12)` en todo el ScrollView y `.aparicion(i)` en cada fila.",
   "fix": "Carga: «Mirando tu red…». Vacío: «Aún nada. Después de cada café, Kith te dirá a quién de tus kith le vendría bien conocer a quién.» con `DosTazas(size: 72)` en lugar del symbol. Título: `.font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))` en blanco. Quitar `.entradaKith(0.12)` del ScrollView y dejar solo la cascada por fila.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionPiezas.swift",
   "problem": "MenuSeguridad ofrece 'Bloquear y denunciar', pero la acción solo pone `app.errorMessage = \"... llega en la próxima versión.\"` (PresentacionesEnRed.swift:105): en la demo sale una alerta de 'Algo ha fallado', o nada si la alerta queda tapada por la hoja. Además, AvatarPresentacion pinta las iniciales en `Red.accion` (azul) con texto noche, y sobre el fondo azul el avatar desaparece. SiluetaCiega usa `Red.otroSoft` (hielo) y queda como un disco blanco plano.",
   "fix": "Hasta que exista el endpoint: acción local que oculte la presentación (`app.presentaciones.removeAll { $0.id == id }`), con `.sensoryFeedback(.warning)` y el rótulo «La quitamos. No volverás a verla.», o quitar el menú. Avatar: iniciales en `Theme.noche` sobre `Color.white` con un aro blanco de 2 pt (`.overlay(Circle().strokeBorder(.white, lineWidth: 2))`). Silueta: `kithGlass(in: Circle())` con icono blanco 0.85.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Red/PresentacionAcciones.swift",
   "problem": "Los haptics se disparan antes del resultado: `sello += 1` va antes de `accion(...)`, que es async y puede fallar. 'Pasar' no tiene deshacer ni confirmación suave: un toque por error cierra la presentación para siempre. En el estado .presentas/.sugerida hay dos botones grandes con nota debajo cada uno, más el pie: tres líneas de texto pequeño y una decisión que se podría simplificar.",
   "fix": "Separar los haptics: `Haptics.pulsar` al tocar y `.success` cuando el callback confirme el resultado (requiere que `accion` devuelva el resultado o que el padre cambie `vista.estado`, y entonces vibrar en `.onChange(of: estado)`). 'Pasar': rótulo 'Has pasado · Deshacer' durante 4 s antes de llamar a `.pasar`. Presentar: un solo botón principal 'Presentarlos con un café' y debajo un enlace de texto 'Solo presentarlos', con una única nota combinada; quitar las notas redundantes.",
   "impact": "bajo"
  },
  {
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "problem": "Comentarios y nombres desfasados: el doc comment de ConnectionRow habla de Gabarito, Onest y Martian Mono, fuentes que ya no existen (la única fuente es Allo vía Font.kith). Accesibilidad: el botón + tiene `accessibilityLabel` pero no `accessibilityHint`, y el título 'Tus kith' no tiene `.accessibilityAddTraits(.isHeader)`. Con Dynamic Type grande, `.lineLimit(1).minimumScaleFactor(0.7)` encoge el dato de lugar hasta hacerlo ilegible.",
   "fix": "Actualizar el comentario a 'nombre en kithDisplay, puesto en kithTexto, dónde y cuándo en kithDato'. Añadir `.accessibilityAddTraits(.isHeader)` a 'Tus kith' (y a 'Yo') y `.accessibilityHint(\"Registra a alguien que acabas de conocer\")` al +. Para el dato: `.lineLimit(2)` sin minimumScaleFactor cuando `dynamicTypeSize >= .accessibility1`.",
   "impact": "bajo"
  }
 ]
}
```
---

## 

# Implementation spec: app shell, theme and tab bar (Kith iOS)

**Owner files:** `ios/Kith/Theme/Theme.swift`, `ios/Kith/Theme/Haptics.swift`, `ios/Kith/Theme/KithCard.swift` (delete), `ios/Kith/Views/Components/Components.swift`, `ios/Kith/App/KithApp.swift`.
**Outside this area, needed changes (list only):** `ios/project.yml`, one line: `UILaunchScreen.UIColorName: LaunchAzul` instead of `LaunchBackground`. Then regenerate with XcodeGen.
**Budget:** about 2 h. P0 is about 75 min and must land. P1 takes about 35 min. P2 is optional.
**Baseline checked on origin/main:**
- Xcode 27 is available, so the iOS 26 APIs compile. The deployment target is iOS 17.
- `AppModel.Tab` is `{ propuestas, quedadas, red, yo }`.
- `.kithPrimary` (an azul capsule, which disappears on the blue) is used 7 times: KithApp:121, EventView:32/45, MeView:184, MeetupDetailView:99/135, MatchView:120.
- `.kithCard` is used only in EventView.
- `KithCard.swift` has 0 references. KithTests uses no Theme or Haptics symbols.
- AppModel holds no quedadas or propuestas list, so the tab accessory can't read the next coffee without a model change. Hence its fixed copy below.

---

## P0-1. Theme tokens for content on blue (Theme.swift), ~15 min

Add these inside `enum Theme`, in a new block `// MARK: Sobre azul (FondoKith)`:

```swift
/// Contenido sobre FondoKith (#1193FF). El blanco da ~3,2:1: titulares y texto ≥17 pt semibold.
static let sobreAzul = Color.white
/// Texto secundario sobre azul: solo .semibold o más y ≥15 pt.
static let sobreAzulSuave = Color.white.opacity(0.88)
/// Relleno de chip o tarjeta de cristal en el fallback sin glassEffect.
static let cristalSobreAzul = Color.white.opacity(0.16)
static let cristalSobreAzulFuerte = Color.white.opacity(0.26)
/// Único borde permitido sobre azul (ya no se usa `line` navy).
static let lineaSobreAzul = Color.white.opacity(0.32)
/// Velo para texto pequeño o sombra suave sobre azul.
static let veloNoche = noche.opacity(0.22)
/// Pestaña activa y tinta de controles sobre azul.
static let tintaSobreAzul = Color.white
/// Relleno sólido cuando se pide Reducir transparencia: azul profundo, 4,9:1 con blanco.
static let cristalSolido = azul700
```

- Add aliases so the palette has no duplicate hex values: `static let background = noche`, `accentAlt = cielo`, `accentDeep = azul700`, `textSecondary = bruma`. The behaviour is the same.
- Add a doc comment above `surface`, `surface2`, `line`, `textSecondary`, `textTertiary`, `accentSoft` and `onAccentSoft`: `/// Solo sobre noche (hojas oscuras, encuentro). Sobre azul usa sobreAzul*.` Do **not** add `@available(deprecated)`. It would cause warning noise across other streams the night before the demo.
- Change the header comment to `/// Único sitio con la marca Kith.` and remove "para que Nova lo adopte".
- Change `sectionLabel()` to `.font(.kith(.footnote, .bold)).foregroundStyle(Theme.sobreAzulSuave)`. Cielo caption on the blue is under 2:1.

**Motion tokens.** Every view reads these instead of ad-hoc curves:

```swift
enum Movimiento {
    static let pulsar   = Animation.spring(duration: 0.28, bounce: 0.25)   // press / release
    static let entrar   = Animation.spring(duration: 0.5,  bounce: 0.15)   // appear, stagger 0.06 s
    static let aterriza = Animation.spring(duration: 0.35, bounce: 0.2)    // Tier B: card lands, accept
    static let pico     = Animation.spring(duration: 0.55, bounce: 0.3)    // Tier S/A reveal
    static let fundir   = Animation.easeInOut(duration: 0.2)               // Reduce Motion substitute
    static let escalon: Double = 0.06                                       // stagger step
}
```

Add a helper in Theme.swift so every view uses the same Reduce Motion branch:

```swift
extension Animation {
    /// Con Reducir movimiento, cualquier muelle se convierte en un fundido de 0,2 s.
    static func kith(_ a: Animation, reducir: Bool) -> Animation { reducir ? Theme.Movimiento.fundir : a }
}
```

## P0-2. FondoKith: less blur, correct contrast and no jump on scene change (Theme.swift), ~10 min

- Replace `static let desenfoque: CGFloat = 10` with a per-background value, so the bubbles show and forms stay calm:
  ```swift
  static func desenfoque(_ f: KithFondo) -> CGFloat { f == .datos ? 7 : 5 }
  ```
  Use `Self.desenfoque(fondo)` in both branches.
- With Increase Contrast, the overlay `Theme.cielo.opacity(0.35)` becomes `Theme.noche.opacity(0.35)`. Darkening the blue raises the contrast of white text to about 5:1.
- Remove `escena != .active` from the image-fallback condition. Use `TimelineView(.animation(minimumInterval: 1.0/30, paused: escena != .active))` instead, so opening Control Centre no longer causes a visual jump between shader and image. Only `reducir || contraste == .increased` falls back to the image.
- Keep `opaque: true`, `allowsHitTesting(false)` and `accessibilityHidden(true)`.

## P0-3. Buttons: white primary on blue and one press haptic (Theme.swift + Haptics.swift), ~15 min

`PrimaryButtonStyle` becomes three variants:

```swift
enum Variante { case blanco, noche, azul }
var variante: Variante = .blanco
```

| Variant | Fill | Text | Use |
|---|---|---|---|
| `.blanco` (new default) | `Color.white` | `Theme.noche` (~16:1) | Primary CTA on FondoKith. The most "dopamine" option. |
| `.noche` | `Theme.noche` | `Color.white` | What `kithPrimarySobreClaro` gives today. Use on hielo or white surfaces. |
| `.azul` | `Theme.accent` | `Theme.noche` | Only on noche sheets (encounter). |

- Keep the API so other streams still compile:
  - `static var kithPrimary` → `.blanco`. This fixes the 7 blue-on-blue buttons with no edits to their files.
  - `kithPrimarySobreClaro` → `.noche`. It is unchanged, so the 20+ existing call sites look the same.
  - Add `static var kithPrimarySobreNoche` → `.azul`.
  - Owners of other streams may move individual CTAs from `SobreClaro` to `.kithPrimary` (white) if they want the brighter CTA. Tell them on the board; don't edit their files.
- Label: `.font(.kith(.headline)).padding(.horizontal, 20).multilineTextAlignment(.center).frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)`.
- Disabled: the whole button gets `.opacity(isEnabled ? 1 : 0.45)`. Drop the fill-only opacity, which doesn't read on blue.
- Press: `.scaleEffect(configuration.isPressed && !reducir ? 0.97 : 1)` with `.animation(Theme.Movimiento.pulsar, value: configuration.isPressed)`. Read `@Environment(\.accessibilityReduceMotion)`. Today the button scales even under Reduce Motion.
- Haptic: `.sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }`. This replaces the medium 0.7 hit on press-down. The confirm haptic belongs on release (`Haptics.confirmar`) and is triggered by the action, not by the style.
- `SecondaryButtonStyle`:
  - Text is `Theme.sobreAzul`, with `kithGlass(in: Capsule())`.
  - Remove the `strokeBorder(Theme.line)` (the "dirty navy edge"). Below iOS 26 only, add `.overlay(Capsule().strokeBorder(Theme.lineaSobreAzul, lineWidth: 0.5))`.
  - Use the same scale, `Movimiento.pulsar` and `Haptics.pulsar`.
- Fix the double hit with `SoftPressStyle` (WelcomeView, AltaView and EnvioView wrap `.kithPrimarySobreClaro`, which scales to 0.94 and fires two haptics):
  - Add `var vibrar = true` and `var hundir = true` to `SoftPressStyle`.
  - Add `extension SoftPressStyle where Base == PrimaryButtonStyle { init(base: Base) { self.base = base; self.vibrar = false; self.hundir = false } }`. The brand style already presses and vibrates, so those call sites become single-haptic without edits.
  - Animation: `Theme.Movimiento.pulsar`.

## P0-4. Cards and glass with no dark fill or odd borders (Theme.swift), ~10 min

`CardModifier` (`.kithCard`):

```swift
content
  .padding(18)
  .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
  .overlay {
      if highlighted {
          RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
              .strokeBorder(Theme.sobreAzul.opacity(0.9), lineWidth: 1.5)
      }
  }
  .foregroundStyle(Theme.sobreAzul)
```

- Remove `Theme.noche.opacity(0.72)` and the `Theme.line` border.

`KithGlass`:
- Reduce Transparency: `Theme.cristalSolido`, replacing `Theme.surface2`, the navy block.
- iOS 26: `.glassEffect(.regular.interactive(false), in: shape)`. Keep it plain `.regular`. Tint only on cards: add an optional parameter `tinte: Color? = nil` so `kithGlass(in:tinte:)` can pass `Theme.veloNoche` when text under 17 pt sits on it.
- iOS 17-18: `.background(.ultraThinMaterial, in: shape)` + `.overlay(shape.stroke(Theme.lineaSobreAzul, lineWidth: 0.5))`. `S: Shape` supports `stroke`, but use `InsettableShape` only if needed.

`EntradaKith`:
- Replace the manual `State(initialValue:)` with `@State private var visible = false`.
- `.easeInOut(duration: 1.15)` becomes `Theme.Movimiento.entrar.delay(demora)`. The old curve was slow and didn't feel dopaminic.
- Keep the 3° tilt and 9 pt offset. With Reduce Motion, visible is true immediately.

## P0-5. Tab bar: one bar for everything plus a separate bar for the person (KithApp.swift), ~25 min

Replace `MainTabView.body` with three branches.

```swift
@ViewBuilder var pestañas: some View {
    if #available(iOS 18.0, *) {
        TabView(selection: $app.selectedTab) {
            Tab("Hoy", image: "KithPropuestas", value: AppModel.Tab.propuestas) { ConServidor { ProposalsView() } }
            Tab("Quedadas", image: "KithQuedadas", value: AppModel.Tab.quedadas) { ConServidor { MeetupsView() } }
            Tab("Kith", image: "KithRed", value: AppModel.Tab.red) { ConServidor { NetworkView() } }
            // iOS 26: role .search is the public way to put a tab in its own glass bubble on the right (the bar for the person).
            Tab("Yo", image: "KithYo", value: AppModel.Tab.yo, role: .search) {
                MeView()
            }
        }
        .modifier(BarraKith26())
    } else {
        // iOS 17: today's tabs, unchanged.
        TabView(selection: $app.selectedTab) { /* the 4 .tabItem/.tag as on main */ }
            .toolbarBackground(.visible, for: .tabBar)
            .toolbarBackground(Theme.azul700.opacity(0.85), for: .tabBar)
    }
}
```

`BarraKith26`:

```swift
private struct BarraKith26: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .tabBarMinimizeBehavior(.onScrollDown)      // the bar shrinks as you scroll down, expands back up
                .tabViewBottomAccessory { AccesorioCafe() }
        } else { content }
    }
}
```

Applied to the TabView in every branch:
- `.tint(Theme.tintaSobreAzul)`. The active tab is white, no longer azul on azul.
- `.sensoryFeedback(Haptics.pestaña, trigger: app.selectedTab)`.

Risks and how to handle them:
- **VoiceOver on Yo.** `role: .search` may make VO say "Buscar". Verify on the iOS 26 simulator. If it does, add `.accessibilityLabel("Yo")` and `.accessibilityHint("Tu perfil y ajustes")` on MeView's root inside that Tab. If the system ignores the custom title/image for the search role and shows a magnifying glass, change the iOS 26 branch to `Tab(value: .yo, role: .search) { MeView() } label: { Label("Yo", image: "KithYo") }`. If it still shows the magnifier, ship it without the role. That fallback is a single bar with 4 items; record it on the board.
- **Search behaviour.** With the role, iOS 26 may give MeView a search field once `.searchable` is attached. Do **not** attach `.searchable`.

**`AccesorioCafe`** is the bar that expands. It lives in KithApp.swift:

```swift
@available(iOS 26.0, *)
private struct AccesorioCafe: View {
    @Environment(AppModel.self) private var app
    @Environment(\.tabViewBottomAccessoryPlacement) private var lugar
    var body: some View {
        Button {
            app.selectedTab = .propuestas
        } label: {
            HStack(spacing: 10) {
                KithArtwork(mark: .drop).fill(Theme.sobreAzul).frame(width: 14, height: 18)
                if lugar == .inline {
                    Text("Tu café").font(.kith(.subheadline, .semibold))
                } else {
                    Text("Tu café de esta semana").font(.kith(.subheadline, .semibold))
                    Spacer(minLength: 4)
                    Text("Ver").font(.kith(.subheadline, .bold))
                }
            }
            .padding(.horizontal, 16)
            .foregroundStyle(Theme.sobreAzul)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(Haptics.elegir, trigger: app.selectedTab)
        .accessibilityLabel("Tu café de esta semana")
        .accessibilityHint("Abre Hoy")
    }
}
```

- Hide the accessory when `app.selectedTab == .propuestas`, since it is redundant there. Note that `tabViewBottomAccessory` doesn't take an optional, so this needs the iOS 26.1 `isEnabled:` overload if the SDK has it. Otherwise keep it visible and change the copy on Hoy to "Esta semana · Kith".
- Copy is fixed on purpose: AppModel holds no next coffee. **No "1 propuesta" counts or invented data.**

**Keep:** the `#if DEBUG` `DebugNav.tab` `onAppear`, `ConServidor`, `.id(app.recargas)` and the `AppModel.Tab` values. Nothing else references tab identity.

## P0-6. No black anywhere in the shell (KithApp.swift), ~10 min

- Root background: always `.background(Theme.azul.ignoresSafeArea())`, removing the `Theme.background` branch at l.41. This kills the black flash between transitions.
- Keep `.preferredColorScheme(.dark)`: white text and dark-adaptive glass.
- `.tint(Theme.accent)` on the WindowGroup becomes `.tint(Theme.tintaSobreAzul)`. Sheets that use a light Form (`ServidorSection`) add `.tint(Theme.azul700)` locally inside `AvisoSinServidor`'s sheet.
- **`AvisoSinServidor`:**
  - Move it out of `.safeAreaInset(edge: .top)`, which pushes the layout down and opens the island–envelope gap. Use `.overlay(alignment: .bottom) { if app.paso != .listo { AvisoSinServidor().padding(.horizontal, Theme.margin).padding(.bottom, 12) } }`.
  - Restyle it as a floating capsule: `kithGlass(in: Capsule())`, text `Theme.sobreAzul`, `.kith(.footnote, .bold)`. Copy: label "Sin conexión con Kith", buttons "Reintentar" and "Servidor".
  - Transition `.move(edge: .bottom).combined(with: .opacity)` with `Theme.Movimiento.entrar`, plus `.sensoryFeedback(Haptics.aviso, trigger: app.sinServidor) { _, v in v }`.
  - The sheet gets `.presentationBackground { FondoKith(fondo: .datos) }`.
- **`SinServidorView`:**
  - Add `.kithFondo(.faro)`.
  - Title "No llegamos a tu café" (`kithDisplay(26)`, white).
  - Subtitle "Mira la conexión y lo probamos otra vez." in `.kithTexto(17, .semibold)` + `Theme.sobreAzulSuave`.
  - Primary `.kithPrimary` (now white) "Probar otra vez", with `ProgressView().tint(Theme.noche)` while probing. On success, `Haptics.aterriza`.
  - If `AppModel` exposes a demo switch (`servidorDemo` / `atajosDemo`), add `.kithSecondary` "Ver la demo". Only if setting it is a one-liner that AppModel already supports; otherwise leave it out. The project rule says there must always be a demo mode.
- **Alert:** title "Vaya, no ha salido", button "Vale". Showing the alert *and* SinServidorView at once is AppModel.swift's business (outside this area). Post on the board that the `sinRespuesta` branch in `intentar` should not set `errorMessage`.
- **Rule for the team, posted on the board:** every NavigationStack root and every `navigationDestination` carries its own `.kithFondo(...)` plus `.scrollContentBackground(.hidden)`, and sheets use `.presentationBackground { FondoKith(fondo: .datos) }`. RootView's blue does not show through TabView or NavigationStack hosting controllers. MeetupsView, MeView, EventView and MeetupDetailView need this in their own streams.

## P1-1. Haptics vocabulary (Haptics.swift), ~15 min

Add these, keeping the existing names:

```swift
// Navegación
static let pestaña  = SensoryFeedback.selection
/// Avance automático del alta y avanzar pantalla.
static let avanzar  = SensoryFeedback.impact(flexibility: .soft, intensity: 0.5)
// Tiers de recompensa
/// Tier B: aceptar, tarjeta que aterriza.
static let aterriza = SensoryFeedback.impact(weight: .light, intensity: 0.6)
/// Evento físico: el sobre toca la isla, el sello.
static let contacto = SensoryFeedback.impact(weight: .medium, intensity: 0.8)
/// Solo Tier S/A: 100 % del alta, valor revelado, match mutuo, choque de iPhone. Nunca dos en <1 s.
static let pico     = SensoryFeedback.success
static let aviso    = SensoryFeedback.warning     // fallos suaves (nunca .error en flujos de usuario)
```

- Fix the comment on `sello`: "El sello de Kith cae sobre el sobre."
- Add a header doc table to the enum: `.selection` = choosing; `avanzar`/`aterriza` = moving forward or accepting; `contacto` = physical event; `pico` = only true completions.

In `PatronAnillos`, add:

```swift
/// El sobre sube a la Dynamic Island: 3 pulsos suaves que suben (0,35/0,55/0,75) a 0, 0,12 y 0,24 s
/// y un golpe seco (1,0 / nitidez 0,8) a 0,42 s al cerrarse la isla.
func envioIsla() {
    lanzar { try CHHapticPattern(events: [
        Self.pulso(0, 0.35, 0.3), Self.pulso(0.12, 0.55, 0.35),
        Self.pulso(0.24, 0.75, 0.4), Self.pulso(0.42, 1.0, 0.8)
    ], parameters: []) }
}

/// Dos corazones: 0,5/0,3 a 0 s y 0,8/0,4 a 0,11 s (fusión del reveal y del match).
func dosCorazones() { reproducir() }   // the existing patron already is this; alias for clarity
```

- Replace `lanzar`'s fallback `notificationOccurred(.success)` with `UIImpactFeedbackGenerator(style: .medium).impactOccurred()`. A failed custom pattern must not spend a `.success`.
- **Board note to other streams:** onboarding/envío uses `envioIsla()` + `pico` 150 ms after contact. PropuestaKith's `yoAcepto` should go from `.success` to `Haptics.aterriza` unless the match is mutual.

## P1-2. Shared components (Components.swift), ~15 min

**`Chip`**, the single chip for the blue:
- Unselected: `.foregroundStyle(Theme.sobreAzul)`, `.background(Theme.cristalSobreAzul, in: .capsule)`, `.overlay(Capsule().strokeBorder(Theme.lineaSobreAzul, lineWidth: 1))`.
- Selected: `.background(Color.white, in: .capsule)` with `.foregroundStyle(Theme.azul700)`, plus a leading `Image(systemName: "checkmark").font(.kith(.footnote, .bold))` inserted with `.transition(.scale(0.6).combined(with: .opacity))`.
- Font `.kith(.subheadline, .semibold)`, padding h 16, `minHeight: Theme.minTouch`.
- Animate with `.animation(Theme.Movimiento.pulsar, value: selected)`, or with `Movimiento.fundir` under Reduce Motion.
- `.accessibilityAddTraits(selected ? .isSelected : [])`. Fire the haptic at the call site, because the chip has no action; document `Haptics.elegir` in the doc comment.

**`Pill`:** `.foregroundStyle(Theme.sobreAzul)`, `.background(Theme.veloNoche, in: .capsule)`, font `.kith(.footnote, .bold)`. Bold footnote on a dark veil passes; white regular on blue doesn't.

**`KithWordmark`:** a single fill, `KithArtwork(mark: .wordmark).fill(tinta)`. Remove the ZStack with the separate `.drop`, since the wordmark already contains the drop. One ink means no blue i can come back.

Add one component other streams need:

```swift
/// Estado vacío o de cierre sobre azul: icono, titular blanco y una línea con plan concreto.
struct EstadoKith: View {
    let titulo: String; let linea: String; var simbolo: String? = nil
    // VStack(spacing: 10): optional KithArtwork(.drop) 28 pt white, titulo kithDisplay(24) white,
    // linea kithTexto(17, .semibold) sobreAzulSuave, centred, padding Theme.margin, entradaKith().
    // accessibilityElement(children: .combine).
}
```

Example copy for other streams: "Esta semana, hecho." / "Tu próxima carta llega el lunes a las 9:00."

## P1-3. Clean-up, ~5 min

- Delete `ios/Kith/Theme/KithCard.swift` and regenerate with XcodeGen. It has 0 references and violates the brand: hard-coded RGB, system fonts, dark card with a cielo stroke.
- Delete the unused `KithOriginal.imageset` (the SVG with the blue #1193FF i) from `Assets.xcassets`. First run `git grep -n '"KithOriginal"' ios`, which should return 0 hits. Delete `KithLogoClaro`, `KithLogoOscuro` and `KithInterfaz` only if the same grep is empty.
- Make the `project.yml` LaunchAzul change listed above, so launch is blue with no night flash.

## P2 (only if time remains)

- AppModel exposes `proximoCafe: (fecha: Date, lugar: String)?`, set by MeetupsView when it loads (another stream). `AccesorioCafe` then shows "Jue 10:00 · Café X" with `Text(fecha, format: .dateTime.weekday(.abbreviated).hour().minute())` and goes to `.quedadas`. No seconds, no red.
- A one-time `Haptics.pico` on the first tab bar appearance after onboarding is **not** wanted: it would spend the success haptic on chrome.

---

## Moments of delight owned by this area

1. **Launch → app:** blue launch colour → blue root → FondoKith. There is zero black in any frame.
2. **The split bar (iOS 26):** a glass bar with Hoy · Quedadas · Kith, plus Yo in its own glass bubble on the right.
   - Scrolling down, it minimizes to a single item and the accessory "Tu café" slides inline.
   - Scrolling up, both expand back.
   - Each tab change gives a `.selection` tick, and the active icon is white.
3. **Every press:** 0.97 squash with a 0.28 s spring and one soft 0.4 tick. The action's own haptic comes on release, never doubled.
4. **Bubbles visible:** blur 5 pt (7 on forms), so the glass bubbles drift behind white content.

## What to remove

- `Theme.background` as the root colour.
- `CardModifier`'s noche fill and navy border, and `SecondaryButtonStyle`'s navy border.
- The medium haptic on press-down in the button styles.
- The cielo overlay under Increase Contrast.
- `surface2` as the Reduce Transparency fill.
- The ZStack double fill in `KithWordmark`.
- `KithCard.swift`, `KithOriginal` and `LaunchBackground` in the launch screen.
- The top-inset `AvisoSinServidor` strip.
- The comments "Poso" and "para que Nova lo adopte". No "by Nova" anywhere.

## Acceptance checks

1. `xcodegen` + build for the iOS 17.0, 18.x and 26.x simulators with 0 new errors. `KithTests` pass (`xcodebuild test -scheme Kith -destination 'platform=iOS Simulator,name=iPhone 17'`).
2. `git grep -n -E "Color\(hex|0x[0-9A-F]{6}" ios/Kith/Views ios/Kith/App` returns no hex in the shell or components (Theme.swift only).
3. On iOS 26:
   - Yo sits in a separate glass bubble on the right, labelled "Yo" with the KithYo image (not a magnifier).
   - VoiceOver reads "Yo, pestaña".
   - The bar minimizes when scrolling Hoy down, and the accessory becomes the short "Tu café".
   - Tapping the accessory goes to Hoy.
4. On iOS 17 and 18: the 4 tabs work. The bar is azul700-tinted, not system black, and the selected tab is white.
5. Walk through every tab plus SinServidorView (toggle the server off) with screenshots. No frame shows `#03192E` or system black as a full-screen background. The launch frame is blue.
6. `.kithPrimary` buttons (MeetupDetailView "Proponer", MatchView, SinServidorView) render as white capsules with noche text. `.kithPrimarySobreClaro` call sites look exactly as before.
7. One haptic per button press, including in WelcomeView, AltaView and EnvioView (`SoftPressStyle` wrapping). Tab change gives one `.selection`. No `.success` anywhere in the shell.
8. Settings › Accessibility:
   - Reduce Motion: FondoKith shows the static image, buttons don't scale and `EntradaKith` appears instantly.
   - Increase Contrast: the background darkens, it does not lighten.
   - Reduce Transparency: glass becomes solid azul700, not navy.
9. Dynamic Type at AX3: button labels wrap and stay centred inside the capsule with 20 pt side padding. Chips keep at least 44 pt height and expose `isSelected` to VoiceOver.
10. With the server off during onboarding, the warning capsule floats at the bottom. The welcome envelope and island geometry do not move by a single point.

**Board post when done:** `[Ángel's Claude] Shell listo: tokens sobreAzul*, Theme.Movimiento, Haptics.{pestaña, avanzar, aterriza, contacto, pico, aviso}, PatronAnillos.envioIsla(), Chip/Pill/EstadoKith sobre azul, .kithPrimary ahora blanco. Regla: cada raíz de NavigationStack/destino lleva .kithFondo + .scrollContentBackground(.hidden); hojas con presentationBackground { FondoKith(.datos) }. AppModel: no poner errorMessage en sinRespuesta.`

---

## 

# Implementation spec: Meetups (Quedadas)

**Scope.** `ios/Kith/Views/Meetups/{MeetupsView,MeetupDetailView,MeetupComponents,PropuestaKith}.swift`. The only change outside this folder is the token block in `ios/Kith/Theme/Theme.swift` and `ios/Kith/Theme/Haptics.swift` (listed in §0). I read everything below from `origin/main`.

**Budget.** About 2 h, in the order P0 → P1 → P2. Each P is a commit that compiles on its own.

**Do not break.**
- `PasoQuedada.init(_:)` and its cases, `Formato.cuando`, `Formato.cuentaAtras` and `Formato.esHoy`: `KithTests` uses them at lines 268-298.
- `.accessibilityIdentifier("proponer")`.
- The `DebugNav` paths (`quedada`, `cambiar`, `buscar`, `juntos`).
- `app.quedadaAbierta`, `app.cambiarQuedada`, `Recordatorios.shared.sincronizar`.
- The `EncounterFlowView` fullScreenCover.
- `Self.horas()`, which is a static API. Keep its signature.

---

## 0. Tokens and helpers to add (outside the area, needed by it)

**`Theme/Theme.swift`**, inside `enum Theme`, after `errorSobreNoche`:
```swift
// Tinta sobre el azul Kith (#1193FF). El blanco da ~3,2:1: solo en semibold o mayor (≥15 pt) o sobre cristal.
static let tintaSobreAzul = Color.white
static let tintaSobreAzulSuave = Color.white.opacity(0.88)   // secundarios, siempre .semibold
static let trazoSobreAzul = Color.white.opacity(0.35)        // pasos pendientes, bordes
static let trazoSobreAzulActivo = Color.white
static let sombraTarjeta = Theme.noche.opacity(0.22)          // tickets y mapa sobre burbujas
static let veloInferior = Theme.accent                        // degradado tras barras fijas
```
Add `enum Movimiento` (next to `Theme`, same file):
```swift
enum Movimiento {
    static let llegada = Animation.spring(duration: 0.35, bounce: 0.2)   // Tier B: aterriza una tarjeta
    static let pico = Animation.spring(duration: 0.45, bounce: 0.3)      // Tier A: sello de confirmada
    static let fundido = Animation.easeInOut(duration: 0.2)              // Reduce Motion
    static let cambio = Animation.snappy(duration: 0.3)
}
```

**`Theme/Haptics.swift`**, inside `enum Haptics`:
```swift
/// Tier B: aceptar, proponer, una tarjeta que aterriza.
static let aterriza = SensoryFeedback.impact(weight: .light, intensity: 0.6)
/// Tier A: la quedada queda confirmada por los dos / ya sois kith. Solo ahí.
static let pico = SensoryFeedback.success
/// Algo no salió (nunca .error).
static let aviso = SensoryFeedback.warning
```
Nothing else outside the area. Do not move `FilaFantasma` (it is private to NetworkView); build a local skeleton instead (§1.4).

---

## P0 (≈50 min): blue backgrounds, legible ink, one clear action

### 1. `MeetupsView.swift` (list)

**1.1 Background.** On the `ScrollView`, before `.toolbar(.hidden…)`, add:
```swift
.scrollContentBackground(.hidden)
.foregroundStyle(Theme.textPrimary)
.tint(.white)                 // spinner del pull-to-refresh visible sobre azul
.kithFondo(.faro)             // café/encuentro; distinto de Hoy (.propuestas) y Kith (.red)
```
This removes the night background that comes from `RootView` (`Theme.background`).

**1.2 Header with status.** Replace the bare `Text("Quedadas")` with a `VStack(alignment: .leading, spacing: 4)` that has:
- the title, unchanged: `kithDisplay(34, .heavy)`;
- a subtitle, `Text(subtitulo).font(.kithTexto(16, .semibold)).foregroundStyle(Theme.tintaSobreAzulSuave).contentTransition(.numericText())`.

```swift
private var subtitulo: String? {
    guard let p = enCurso.first else { return anteriores.isEmpty ? nil : "\(anteriores.count) cafés hechos" }
    if p.estado == .confirmada || p.estado == .llegado, let f = Formato.cuentaAtras(p.hora) { return "Tu próximo café, \(f)" }
    return enCurso.count == 1 ? "1 en marcha" : "\(enCurso.count) en marcha"
}
```

**1.3 Section labels.** In `seccion(_:)`: `.font(.kithTexto(15, .bold))`, `.foregroundStyle(Theme.tintaSobreAzul)`, `.padding(.top, 10)`, `.accessibilityAddTraits(.isHeader)`. Copy: "En marcha" (was "En curso") and "Cafés hechos" (was "Anteriores").

**1.4 Loading.** Replace `CargandoSobre` (the envelope motif belongs in Hoy, not here) with a local `private struct TicketFantasma: View`:
- `TicketView { Color.clear.frame(height: 150) } abajo: { Color.clear.frame(height: 76) }`, `.opacity(0.35)`;
- under it, 2 glass rows: `RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(.clear).frame(height: 88).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`;
- a breathing pulse `.opacity(respira ? 0.55 : 0.35)` using `.easeInOut(duration: 1.2).repeatForever()`, turned off with Reduce Motion;
- `.accessibilityLabel("Cargando tus quedadas")`.

**1.5 Loading must end.** Add `@State private var fallo = false`. In `cargar()`, if `q == nil && quedadas == nil`, set `quedadas = []` and `fallo = true`; on success set `fallo = false`. Use `app.intentar(silencioso: true)` for `red()` only; keep the alert for quedadas. When `fallo`, show a glass block, `.padding(20).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, containing:
- "No hemos podido traer tus quedadas", `kithTexto(17, .semibold)`, white;
- a `Button("Reintentar") { Task { await cargar() } }` with `.buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))`.

**1.6 Empty state.**
- `DosTazas(size: 88, juntas: juntas)` with `@State juntas = false`. On `.onAppear`, after 0.25 s, run `withAnimation(.spring(duration: 0.6, bounce: 0.4)) { juntas = true }`. With Reduce Motion, start at `true`.
- Title "Aún no hay café a la vista", `kithDisplay(24, .heavy)`.
- Body "Cuando os elijáis los dos, aparece aquí con sitio y hora.", `kithTexto(17, .semibold)`, `Theme.tintaSobreAzulSuave`, centred.
- Button "Ver tu tirada de esta semana" with `SoftPressStyle(base: .kithPrimarySobreClaro)` (was `.kithSecondary`, whose `Theme.line` border looks dirty on blue).
- Wrap the whole block in `.entradaKith(0.1)`.

**1.7 Hero tap.** Remove `.contentShape(.rect).onTapGesture` from `QuedadaHero`: it fires twice when you tap near the stub buttons and gives no feedback. Instead wrap only the top half of the ticket in a `Button(action: onAbrir)` (see 3.3). Add `.entradaKith()` to the hero.

**1.8 Rows.**
- `NavigationLink(value:)` with `.buttonStyle(.softPlain)` (was `.plain`).
- `.entradaKith(Double(i) * 0.06)`, with `i` taken from `Array(resto).enumerated()`.
- Apply the same stagger to `QuedadaAnterior`, offset by the number of `resto` rows.

### 2. `MeetupDetailView.swift`

**2.1 Background and nav bar.** On the `ScrollView` in `body`, add:
```swift
.scrollContentBackground(.hidden)
.foregroundStyle(Theme.textPrimary)
.kithFondo(.match)
.toolbarBackground(.hidden, for: .navigationBar)
.tint(.white)            // chevron atrás visible
```

**2.2 Sticky "Proponer" bar.** In `botonProponer`:
- Remove `.background(Color(.systemBackground))`; on dark it renders as a black strip.
- Use `.buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))` (was `.kithPrimary`, which is blue on blue).
- Spinner: `ProgressView().tint(.white)`.
- Background:
```swift
.background {
    LinearGradient(colors: [Theme.veloInferior.opacity(0), Theme.veloInferior.opacity(0.85)],
                   startPoint: .top, endPoint: .bottom)
        .ignoresSafeArea()
}
```

**2.3 Ink on blue.**
- Every `Theme.textSecondary` in this file becomes `Theme.tintaSobreAzulSuave` with weight `.semibold`, at 15 pt or larger (`kithTexto(15/16, .semibold)`).
- The labels "Sitio, a mitad de camino" and "Hora" become `kithTexto(15, .bold)`, `Theme.tintaSobreAzul`, `.padding(.top, 8)`, `.accessibilityAddTraits(.isHeader)`. Copy: "Dónde, a mitad de camino" and "Cuándo".
- "Volver a la propuesta de Kith": `.foregroundStyle(Theme.textPrimary)`, `.font(.kith(.subheadline, .bold))`, `.padding(.horizontal, 14).frame(minHeight: Theme.minTouch).kithGlass(in: Capsule())`, `.buttonStyle(.softPlain)`. Copy: "Volver a lo que propuso Kith".

**2.4 `LocalCard` and `HoraChip`: invert the scheme.** Today the selected state is `Theme.azul` (invisible on the background) and the unselected state is `Theme.surface` (a black block).
- Unselected: `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` (`Theme.cornerRadius` for HoraChip). Ink `Theme.textPrimary`. Sub-lines (barrio, "X min para los dos", the day) use `Theme.tintaSobreAzulSuave` in `.semibold`. Icon `circle` in `Theme.trazoSobreAzulActivo.opacity(0.7)`.
- Selected: `.background(Color.white, in: RoundedRectangle(cornerRadius: …, style: .continuous))`, ink `Theme.noche`, sub-lines `Theme.pizarra`, icon `checkmark.circle.fill` in `Theme.accent` with `.symbolEffect(.bounce, value: selected)`, and `.shadow(color: Theme.sombraTarjeta, radius: 16, y: 8)`.
- Transition: `.animation(Movimiento.cambio, value: selected)`, and `scaleEffect(selected ? 1.02 : 1)` (1.04 with bounce 0.4 was too much; bounce above 0.3 is reserved for peaks).
- HoraChip: `.sensoryFeedback(Haptics.elegir, trigger: selected) { _, a in a }`.
- LocalCard: add the same in the picker, `.sensoryFeedback(Haptics.elegir, trigger: localId)`.
- Fix the stale comment "Martian Mono" so it reads "en Allo con cifras tabulares".
- Keep `.isSelected` and `.accessibilityElement(children: .combine)`.

**2.5 Map.**
- `.clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`.
- `.overlay(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).strokeBorder(Theme.trazoSobreAzulActivo.opacity(0.6), lineWidth: 1))`.
- `.shadow(color: Theme.sombraTarjeta, radius: 20, y: 10)`.
- Height 180, then 160 to bring the hours above the fold.

**2.6 Preselect, so the happy path is one tap.** In `cargar()`, after `if hora == nil { hora = q.hora }`, add `if hora == nil { hora = Self.horas().first?.iso }`. In the picker, build the hour list as:
```swift
let base = Self.horas()
let horas = (hora.map { h in base.contains { $0.iso == h } ? base : [(Formato.hora(h), h)] + base } ?? base)
```
The selected chip is then always visible, and "Proponer · …" is enabled on arrival.

**2.7 The other person proposes: one decision, not two.** When `q.estado == .propuesta && q.propuestaPorMi != true && !q.propuestaPorKith && !cambiando`:
- Show the same ticket as Kith's proposal: reuse `PropuestaKithCard` with a new `titulo: "Te propone"` parameter (see 4.1), Aceptar → `confirmar`, Cambiar → `cambiando = true`.
- Hide the map, the places and the hours.
- Update the condition so the sticky bar disappears:
```swift
private var mostrandoSelector: Bool {
    guard let q = quedada, q.estado == .eligiendo || q.estado == .propuesta else { return false }
    let esperaMiRespuesta = q.estado == .propuesta && (q.propuestaPorKith || q.propuestaPorMi != true)
    return !(esperaMiRespuesta && !cambiando)
}
```
- Delete the old block with `Text("Te propone")`, `Button("Confirmar").kithPrimary` and "O propón otra cosa:".
- When `propuestaPorMi == true`, show a glass row instead of plain text:
  - `HStack { Image(systemName: "hourglass").symbolEffect(.pulse) ; Text("Has propuesto \(lugar) · \(cuando). Te avisamos cuando diga que sí.") }`;
  - `.font(.kithTexto(16, .semibold))`, `.padding(16).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`;
  - `.symbolEffect` is off with Reduce Motion (use `.symbolEffect(.pulse, isActive: !reduceMotion)`).

**2.8 Unified state titles.** All titles use `kithDisplay(34, .heavy, relativeTo: .largeTitle)`.

| State | Title | Subtitle (`kithTexto(17, .semibold)`, `tintaSobreAzulSuave`) |
|---|---|---|
| Kith proposal | "Kith os ha buscado sitio" | "Con \(q.otro.rol)" |
| Other person proposes | "Te propone café" | "Con \(q.otro.rol)" |
| Picker | "¿Dónde os veis?" | "Con \(q.otro.rol)" |
| Confirmed | "Tenéis café" | `Formato.cuentaAtras(q.hora).map { "Os veis \($0)" }` in `kithDato(17, .semibold)` + `.contentTransition(.numericText())` |
| Arrived, waiting | "Ya estás allí" | "Esperando a que llegue. No hace falta que hagas nada." |
| Arrived, both | "Los dos habéis llegado" | "Pulsa Buscar y Kith os guía." |
| Connected | "Ya sois kith" | see P1 |
| Cancelled | "Esta vez no ha podido ser" | "No pasa nada. La semana que viene, más cafés." |

- The footer under PropuestaKithCard becomes "Elegido con vuestra disponibilidad y a mitad de camino. Si aceptáis los dos, queda cerrado." (`kithTexto(15, .semibold)`, `tintaSobreAzulSuave`).
- The confirmed-today hint becomes "Cuando estés allí, pulsa «He llegado». Kith os guía el uno al otro." (same style).

**2.9 Remove "He llegado" days early.** In `confirmed(q)`, delete the `else` branch with `Button("He llegado").kithSecondary`: it contradicts the copy and invites the wrong action. QuedadaHero already shows "He llegado" when `esHoy || yoLlegado`. For the demo, also show it when `app.encuentroSimulado || app.atajosDemo`: pass `permitirLlegar: Formato.esHoy(q.hora) || app.encuentroSimulado || app.atajosDemo` to QuedadaHero (new parameter, see 3.3).

**2.10 Detail loading and error.** Replace `CargandoSobre("Abriendo la quedada")` with `TicketFantasma()`. Move it to `MeetupComponents.swift` as an `internal` struct so both views share it. On `nil` with `quedada == nil`, set `@State fallo = true` and show the same glass block with "Reintentar" as in 1.5.

### 3. `MeetupComponents.swift`

**3.1 `QuedadaFila` and `QuedadaAnterior`.**
- `.background(Theme.surface, …)` becomes `.kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, with `.padding(14)`.
- Title: `kith(.headline)`, white.
- Secondary text: `.font(.kith(.subheadline, .semibold))`, `Theme.tintaSobreAzulSuave`.
- Footnote in QuedadaAnterior: `.font(.kith(.footnote, .semibold))`, `tintaSobreAzulSuave`.
- Chevron and `person.2.fill`: `Theme.textPrimary.opacity(0.85)` (was `accent`/`textSecondary`, invisible).
- Map thumbnail: `.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))`.
- `Theme.hielo.overlay { PosoView }` stays, since it is light and on-brand.
- QuedadaFila: add `.accessibilityHint("Abre la quedada")`.

**3.2 `PasosQuedada` on blue.** Add `var sobreAzul = true`; every current use sits on blue or glass.
- Done and current dots: `Theme.trazoSobreAzulActivo`. Symbol inside: `Theme.accent`.
- Pending dots: `Theme.trazoSobreAzul`.
- Active lines: `trazoSobreAzulActivo`. Inactive lines: `trazoSobreAzul`.
- Halo: `Color.white.opacity(0.3)`. Without Reduce Motion it beats with `.phaseAnimator([1.0, 1.15]) { $0.scaleEffect($1) } animation: { _ in .easeInOut(duration: 1.2) }`.
- Icon font: `.font(.kith(.caption2, .bold))` (was `.system(size:)`).
- Labels: the current step uses `.bold` white; the rest use `.semibold` with `tintaSobreAzulSuave`.
- Keep the a11y label.
- In the detail, insert `PasosQuedada(actual: PasoQuedada(q)).padding(.vertical, 4)` under the title of `confirmed`, `arrived` and the picker. It is the clearest "what's next" cue.

**3.3 `QuedadaHero`.**
- Add `.shadow(color: Theme.sombraTarjeta, radius: 28, x: 0, y: 14)` to the `TicketView`.
- New parameter `var permitirLlegar: Bool? = nil`. The `.confirmada` case uses `permitirLlegar ?? (Formato.esHoy(quedada.hora) || quedada.yoLlegado)`.
- Wrap the `arriba` content in `Button(action: onAbrir) { … }.buttonStyle(.softPlain)` only when `!mostrarPregunta` (in the list). In the detail, `onAbrir` is `{}`.
- "Esperando a que confirme" state: remove the capsule that looks like a disabled button. Use instead `HStack(spacing: 8) { Image(systemName: "hourglass").symbolEffect(.pulse, isActive: !reduceMotion); Text("Esperando a que diga que sí") }.font(.kithTexto(16, .semibold)).foregroundStyle(Theme.pizarra).frame(maxWidth: .infinity, minHeight: Theme.minTouch)`.
- The `.propuesta` (other person) button copy becomes "Revisar su propuesta" (was "Te proponen sitio y hora: revisar").
- Countdown: `.contentTransition(.numericText())`.
- Ice-breaker: the label "Para romper el hielo" becomes `kithTexto(15, .bold)`, `Theme.tintaSobreAzul`. The block becomes `.padding(18).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`. Remove `Theme.bruma`.

**3.4 `TicketFantasma`.** Lives here (see 1.4 and 2.10).

### 4. `PropuestaKith.swift`

**4.1 Parameters.** Add `var titulo = "Kith os propone"` and use it in place of the literal.

**4.2 One clear action.** Replace the 50/50 `HStack`:
```swift
VStack(spacing: 6) {
    Button(action: onAceptar) { if ocupado { ProgressView().tint(.white) } else { Text("Me va bien") } }
        .buttonStyle(SoftPressStyle(base: .kithPrimarySobreClaro))
    Button("Prefiero otro sitio u hora", action: onCambiar)
        .font(.kith(.subheadline, .semibold)).foregroundStyle(Theme.azul700)
        .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
}
.disabled(ocupado)
```
The primary copy is "Me va bien": warm, and it says that one tap is enough.

**4.3 Accepted state.**
- Replace the slate text with a row: `Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.accent).symbolEffect(.bounce, value: quedada.yoAcepto)` plus `Text("Aceptado · falta que diga que sí").font(.kithTexto(16, .semibold)).foregroundStyle(Theme.noche)`.
- Below it, the text link "Cambiar sitio u hora" in the same style as 4.2 (not a second big hielo button).
- When `otroAcepto == true && yoAcepto != true`, show the copy "Ya ha dicho que sí. Solo faltas tú." in `kithTexto(15, .bold)`, `Theme.azul700`. This is an honest facilitator.

**4.4 Haptic fix.**
- `.sensoryFeedback(.success, trigger: quedada.yoAcepto == true)` fires on any change, including true → false, and it is an ordinary Tier-B moment. Replace it with `.sensoryFeedback(Haptics.aterriza, trigger: quedada.yoAcepto) { _, nuevo in nuevo == true }`.
- `.success` belongs only to the mutual confirmation in the detail (P1 §5.1).

**4.5 Ticket shadow and entrance.** `.shadow(color: Theme.sombraTarjeta, radius: 28, y: 14)` and `.entradaKith()`.

---

## P1 (≈45 min): moments of delight

### 5. `MeetupDetailView.swift`

**5.1 Confirmed (Tier A, the peak of this area).** When the state moves from anything else to `.confirmada`, whether from my action or from polling:
- Add `@State private var sellado = false` and `@Environment(\.accessibilityReduceMotion) private var reduceMotion`.
- In `act()` and in `cargarSilencioso()` (5.3), compare `antes = quedada?.estado` with the new value. If `antes != .confirmada && nuevo.estado == .confirmada`:
  1. **t=0.** `withAnimation(Movimiento.llegada) { quedada = nuevo }`. The state switch carries `.id(q.estado)` and `.transition(reduceMotion ? .opacity : .asymmetric(insertion: .scale(scale: 0.96).combined(with: .opacity), removal: .opacity))`.
  2. **t=+280 ms** (`Task.sleep(for: .milliseconds(280))`). `withAnimation(reduceMotion ? Movimiento.fundido : Movimiento.pico) { sellado = true }`. This is the stamp moment.
  3. `.sensoryFeedback(Haptics.pico, trigger: sellado) { _, s in s }` fires on the same frame the stamp lands, not at the start.
  4. Announce: `AccessibilityNotification.Announcement("Café confirmado. \(Formato.cuando(q.hora) ?? "")").post()`.
- The stamp, in `confirmed(q)`: an overlay on `QuedadaHero`, `.overlay(alignment: .topTrailing)`, showing `PosoView(size: 64)` inside a white `Circle()` 84 pt with `.shadow(color: Theme.sombraTarjeta, radius: 12, y: 6)`, `.rotationEffect(.degrees(-8))`, `.offset(x: 10, y: -18)`.
  - Shown only when `sellado || yaCelebrada(q.id)`.
  - Transition `.scale(scale: 1.6).combined(with: .opacity)`; with Reduce Motion, `.opacity`.
- Celebrate once per quedada: `@AppStorage("kith.quedadas.selladas") private var selladas = ""` (ids separated by commas).
  - `yaCelebrada(id)` shows the stamp without animation or haptic.
  - After the celebration, append the id.
  - Opening an already confirmed coffee shows the stamp at rest, never the peak again.
- Total duration is under 1 s. A tap does not need to skip it, since it blocks nothing.

**5.2 Proposing (Tier B).** After `proponer` succeeds:
- `Haptics.aterriza` through a `@State private var aterrizajes = 0` trigger plus `.sensoryFeedback(Haptics.aterriza, trigger: aterrizajes)`.
- The view switches to the waiting state with `Movimiento.llegada`.
- No `.success`.

**5.3 Live updates while waiting.** Without them the demo gets stuck.
```swift
private var esperando: Bool {
    guard let q = quedada else { return false }
    return (q.estado == .llegado && !q.otroLlegado)
        || (q.estado == .propuesta && (q.yoAcepto == true || q.propuestaPorMi == true))
}
.task(id: esperando) {
    while esperando, !Task.isCancelled {
        try? await Task.sleep(for: .seconds(4))
        await cargarSilencioso()
    }
}
.refreshable { await cargar() }
```
- `cargarSilencioso()` = `app.intentar(reintentos: 0, silencioso: true) { … quedada(id:) }`. Apply it through the same transition and celebration logic as 5.1.
- When `otroLlegado` flips to true: `Haptics.aterriza`, and the title crossfades to "Los dos habéis llegado".

**5.4 Connected: a positive ending, not a dead end.**
- Show `DosTazas(size: 72, juntas: juntas)`, animated false → true with `.spring(duration: 0.6, bounce: 0.3)` on appear (static under Reduce Motion).
- Title "Ya sois kith"; subtitle "Ya está en tus kith. ¿Se lo presentas a alguien?".
- Primary button "Ver en tus kith" → `app.selectedTab = .red`, with `SoftPressStyle(base: .kithPrimarySobreClaro)`.
- No `.success` here: the peak already happened in RevealView.
- `.entradaKith()` on the block.

**5.5 Cancelled: a calm close with a next step.**
- `DosTazas(size: 72, juntas: false)`.
- The title and subtitle from 2.8.
- Button "Ver tu tirada de esta semana" → `app.selectedTab = .propuestas`, with `SoftPressStyle(base: .kithPrimarySobreClaro)`.
- No warning haptic.

### 6. `MeetupsView.swift`

**6.1 Refresh.** On `onChange(of: path)` back to the list, `withAnimation(Movimiento.cambio)` the assignment `quedadas = q`, so a confirmed coffee moves up into the hero with a smooth reorder. Give rows `.id(q.id)` for identity.

**6.2 Today.** When the next coffee `Formato.esHoy`, the subtitle reads "Hoy, café a las \(Formato.hora(p.hora))".
- Do NOT add a Dynamic Island or Live Activity here: that is another stream's area and must stay a single cue.

---

## P2 (≈20 min, only if time is left)

1. **Selectable map.** In `MapaLocales`, add `var onElegir: ((String) -> Void)?`. When it is set, replace `.allowsHitTesting(false)` with `Map(initialPosition:, interactionModes: [], selection: $seleccion)`, using `.tag(local.id)` on each `Marker` and an `onChange` that calls `onElegir`. Keep pan and zoom off. In `QuedadaFila` it stays non-interactive.
2. **Real availability for the hours.** Build `horas()` from `Franjas.momentos` for the next 5 days, keeping only the user's franjas. **Only if** `usuario.franjas` is reachable without touching other files. Otherwise leave it.
3. **Section count.** `seccion("Cafés hechos · \(anteriores.count)")` with `.contentTransition(.numericText())`.

---

## Haptic map (this area only)

| Moment | Haptic | Where |
|---|---|---|
| Choosing a place or an hour | `Haptics.elegir` | LocalCard/HoraChip |
| Pressing primary buttons | (already in `SoftPressStyle`/`PrimaryButtonStyle`) | — |
| Accepting the Kith proposal / proposing | `Haptics.aterriza` | PropuestaKith / detail |
| The other person arrives | `Haptics.aterriza` | detail polling |
| **Coffee confirmed by both** | `Haptics.pico` (.success), +280 ms, when the stamp lands | detail, once per id |
| Calendar saved | `Haptics.confirmar` (existing) | QuedadaHero |

No other `.success` in this area. No two haptics within 150 ms.

## What to remove

- `CargandoSobre` in Quedadas (list and detail).
- `.background(Color(.systemBackground))` in `botonProponer`.
- `.kithPrimary` and `.kithSecondary` on blue in this area.
- Every `Theme.surface`, `Theme.surface2`, `Theme.line`, `Theme.textSecondary` and `Theme.bruma`, and `Theme.accent` used as ink or fill on blue, in Meetups/*.
- The inline `Button("Confirmar")` and "O propón otra cosa:".
- The early "He llegado" `else` branch.
- The `onTapGesture` on the hero.
- The "Esperando a que confirme" capsule.
- The `.success` on `yoAcepto`.
- The "Martian Mono" comment.
- `.font(.system(size:))` in PasosQuedada.
- Any "by Nova" (there is none in this area; check again with grep).

## Acceptance checks

1. `grep -nE "Theme\.(surface|surface2|line|textSecondary|bruma)|systemBackground|\.kithPrimary\b|\.kithSecondary\b|CargandoSobre|\.system\(size" ios/Kith/Views/Meetups/*.swift` returns nothing.
2. `grep -n "0x\|#[0-9A-F]\{6\}" ios/Kith/Views/Meetups/*.swift` returns nothing (no hex in views).
3. The Quedadas tab and the detail show the animated blue bubble background. No black strip at the bottom. The back chevron is visible in white.
4. Places and hours: the selected item is white with night ink, unselected items are glass. VoiceOver reads "Seleccionado".
5. On opening a coffee in `.eligiendo`, a place and an hour are preselected and "Proponer · …" is enabled: 1 tap.
6. When the other person proposes, I see their ticket with "Me va bien" and "Prefiero otro sitio u hora". The map and the sticky bar appear only after tapping change.
7. When the coffee is confirmed, the stamp lands with one `.success` about 280 ms after the change. Reopening it shows the stamp with no vibration. With Reduce Motion it is a crossfade and the haptic is kept.
8. Waiting (accepted or arrived): the screen updates itself within 4 s, with no alerts if the network fails.
9. Loading always ends: a skeleton, then content or "Reintentar". It never spins forever.
10. Dynamic Type at XXL: the titles do not clip (they keep `relativeTo`), and the buttons grow.
11. The `DebugNav` paths `-kithAbrir quedada|cambiar|buscar|juntos` still work. The demo flow He llegado → Buscar → Encounter is unchanged.
12. `xcodebuild test` (KithTests) passes: `PasoQuedada`, `Formato.cuentaAtras` and `cuando` are unchanged.

## Files touched

- `ios/Kith/Views/Meetups/MeetupsView.swift`
- `ios/Kith/Views/Meetups/MeetupDetailView.swift`
- `ios/Kith/Views/Meetups/MeetupComponents.swift` (also gains `TicketFantasma`)
- `ios/Kith/Views/Meetups/PropuestaKith.swift`
- `ios/Kith/Theme/Theme.swift` (additive: 6 tokens + `enum Movimiento`)
- `ios/Kith/Theme/Haptics.swift` (additive: `aterriza`, `pico`, `aviso`)

---

## 

# Implementation spec: Tus kith, Presentaciones and Yo

Area files: `ios/Kith/Views/Network/NetworkView.swift`, `ios/Kith/Views/Me/MeView.swift`, `ios/Kith/Views/Me/ProfileCard.swift`, `ios/Kith/Views/Red/*`.
Read from `origin/main` (commit at fetch time, 2026-12-12).
Budget is about 2 h for one engineer. P0 takes about 70 min and fixes "fondos negros", "bordes raros" and "presentar sin premio". P1 takes about 35 min. P2 is only if time is left.

## Goals for this area
1. No noche or black in Tus kith, Presentaciones or Yo. Every screen and sheet sits on `FondoKith`.
2. One card language with continuous corners and no strokes:
   - Lists on the blue use glass with white text (`kithFila`).
   - "Documents" use a white card with a soft shadow (`kithTarjeta`): the introduction detail and your ProfileCard.
3. Introducing two people is a real Tier A social reward: the connector joins, a burst of bubbles, `.success` and warm copy. It also counts up, without pressure (no streaks, no badges that nag).
4. Yo gives back: how much you have built (kith, useful coffees, introductions).

---

## 0. Shared additions (the only files outside the area)

### `ios/Kith/Theme/Theme.swift` (additive only, nothing renamed)
```swift
extension Theme {
    /// Velo bajo el cristal para que el texto blanco pequeño llegue a AA sobre el azul.
    static let velo = noche.opacity(0.22)
    /// Texto secundario sobre azul o cristal (usar siempre en semibold).
    static let blancoSuave = Color.white.opacity(0.88)
    /// Relleno suave de "lo que ofreces" en tarjetas blancas.
    static let cieloSuave = cielo.opacity(0.45)
}

extension View {
    /// Documento sobre el azul: blanco 0,94, esquinas continuas, sombra de marca y sin trazo.
    func kithTarjeta(padding: CGFloat = 18) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))
            .shadow(color: Theme.noche.opacity(0.10), radius: 16, y: 6)
    }
    /// Fila de lista sobre el azul: velo + cristal, texto blanco.
    func kithFila(padding: CGFloat = 14) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.velo, in: .rect(cornerRadius: Theme.cardRadius, style: .continuous))
            .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}
```
(`kithGlass` already falls back to `Theme.surface2` when Reduce Transparency is on. That is fine: it keeps white text on dark.)

### `ios/Kith/Theme/Haptics.swift` (additive)
```swift
/// Algo bueno y social se ha completado (presentación hecha o aceptada, hito de red). Solo con el sí del servidor.
static let presentado = SensoryFeedback.success
/// Algo no ha salido (nunca .error).
static let aviso = SensoryFeedback.warning
```

### Ask the orchestrator (not in this area, do not edit here)
- In `KithApp.swift`, the RootView base `.background(Theme.background)` should become `.background { FondoKith(fondo: .red) }` or `Theme.azul.ignoresSafeArea()`. That stops tab switches and overscroll from flashing noche.
- The tab bar split goes to the shell owner. Yo is the separate trailing item: `Tab(role: .search)` style on iOS 26.

---

## P0, about 70 min

### P0.1 `MeView.swift`: Yo on blue (15 min)
- On the `ScrollView`, add `.kithFondo(.datos)` before `.toolbar(.hidden…)`. Change the VStack to `.foregroundStyle(.white)`.
- Header: delete `Text("Yo")`. Keep the `HStack { KithWordmark()… }` with the long press, and pass white ink if `KithWordmark` takes it (otherwise leave it as is). Under it, put a greeting in `.kithDisplay(34, .heavy, relativeTo: .largeTitle)`: `"Hola, \(app.usuario?.pila ?? nombre.first word)"`. Use `split(separator: " ").first`.
- "Repaso semanal" row: replace the `Theme.surface` background with
  ```swift
  HStack { VStack(alignment:.leading, spacing:2) {
      Text("Repaso semanal").font(.kith(.headline))
      Text("30 s. ¿Sigue valiendo lo que buscas?").font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave) }
    Spacer(); Image(systemName: "chevron.right").font(.kith(.subheadline, .semibold)) }
  .kithFila(padding: 16)
  ```
  Use `.buttonStyle(.softPlain)` and remove `.plain`.
- Remove the footnote "Tu agente te pregunta…". It is now the subtitle above, so there is one less line.
- "Cerrar sesión": `.font(.kith(.headline)).foregroundStyle(.white)` with a `.kithGlass(in: Capsule())` capsule, horizontal padding 20, minHeight `Theme.minTouch`, `.buttonStyle(.softPlain)`, placed at the bottom with `.padding(.top, 12)`. Delete `Theme.textSecondary`.
- Weekly sheet: replace `.presentationBackground(Theme.background)` with `.presentationBackground { FondoKith(fondo: .faro) }` and add `.presentationCornerRadius(Theme.cardRadius)`.
- `ajustesDemo`: replace `.background(Theme.background)` with `.background { FondoKith(fondo: .datos) }` and `.listRowBackground(Color.white.opacity(0.9))`. This is only if it is a one-liner. It is internal, but the jury sees it.

### P0.2 `WeeklyReviewView` (in MeView.swift) (10 min)
- Root VStack: `.foregroundStyle(.white)`.
- Title: `.kithDisplay(28, .heavy, relativeTo: .title)`.
- "Ahora mismo: «…»": `.kithTexto(16, .semibold)` in `Theme.blancoSuave`.
- TextField: replace the `Theme.surface` background with `.kithFila(padding: 14)`.
- "Hablar": `.buttonStyle(.kithSecondary)` is acceptable but the stroke is `Theme.line`. Replace it with a white label in `.kithGlass(in: Capsule())`, `frame(maxWidth:.infinity, minHeight: Theme.buttonHeight)` and `.softPlain`.
- "Enviar": `.buttonStyle(.kithPrimarySobreClaro)`. `.kithPrimary` is blue on blue, which is invisible. ProgressView: `.tint(.white)`.
- On success: `@State private var hecho = 0`, `hecho += 1` before `dismiss()`, and `.sensoryFeedback(Haptics.confirmar, trigger: hecho)`. Use `Haptics.confirmarAhora()` instead if the sheet dismisses before it vibrates. Use the imperative call because the view leaves.

### P0.3 `NetworkView.swift`: Tus kith on blue (20 min)
- Delete `.foregroundStyle(Theme.noche)` on the ScrollView and on the count. Use `.foregroundStyle(.white)`.
- Title "Tus kith": keep the font and add `.accessibilityAddTraits(.isHeader)`.
- Count: `"\(n) \(n == 1 ? "kith" : "kith")"`. Copy: `"\(n) personas con las que ya has tomado café"`, `.kithTexto(15, .semibold)` in `Theme.blancoSuave`, `.contentTransition(.numericText())`.
- "+" button: `Image(systemName:"plus").font(.kith(.headline,.semibold)).foregroundStyle(.white).frame(44×44).kithGlass(in: Circle())` with `.buttonStyle(.softPlain)`. Keep the a11y label "He conocido a alguien".
- `ConnectionRow`: replace `.background(Color.white…)` with `.kithFila()`.
  - Name: white `.kithDisplay(17,.bold,relativeTo:.headline)`.
  - Role · company: `.kithTexto(15,.semibold)` `Theme.blancoSuave`.
  - Place · day: `.kithDato(13,.semibold,relativeTo:.caption)` `Theme.blancoSuave`. Raised from 12 to 13 because it is small text on glass.
  - "Valorar" becomes a compact capsule: `Text("Valorar").font(.kithTexto(15,.semibold)).foregroundStyle(Theme.noche).padding(.horizontal,14).frame(minHeight: Theme.minTouch).background(Color.white, in: .capsule)` with `.buttonStyle(.softPlain)`.
  - "Os sirvió" becomes `Label("Os sirvió", systemImage: "checkmark.seal.fill").font(.kithTexto(14,.semibold)).foregroundStyle(.white)`.
  - Stagger the rows: `.entradaKith(0.06 * Double(index))`. Enumerate the ForEach and cap the delay at 0.3.
- `vacio`: remove `.padding(18).background(Color.white.opacity(0.94)…)`.
  - Text: white `.kithDisplay(24,.heavy,relativeTo:.title2)` "Aún no tienes kith."
  - Second line: `.kithTexto(17,.semibold)` `Theme.blancoSuave` "Cada café que tomes con Kith suma uno aquí."
  - Button "Ver mi café de esta semana": keep `.kithPrimarySobreClaro`.
- `FilaFantasma`: make it the shape of a row, `HStack { Circle 44 ; VStack { Capsule 140×12 ; Capsule 200×10 } }` in `Color.white.opacity(0.35)` inside `.kithFila()`. Add a one-pass-per-1.4 s shimmer overlay: a `LinearGradient([.clear, .white.opacity(0.25), .clear])` offset from -w to w with `.linear(duration: 1.4).repeatForever(autoreverses:false)`. Keep it static under Reduce Motion and keep `accessibilityHidden`.
- Presentaciones sheet (line ~82):
  - Replace `.presentationBackground(Theme.background)` with `.presentationBackground { FondoKith(fondo: .match) }`. Use a different bubble pattern so the layer is noticeable.
  - Add `.presentationCornerRadius(Theme.cardRadius)` and `.presentationDragIndicator(.visible)`.
- Fix the stale comment "Gabarito… Onest… Martian Mono" to read "Allo vía Font.kith".

### P0.4 `RedTokens.swift`: tokens and buttons (5 min)
```swift
static let fondo = Theme.azul              // was cielo: nothing should be flat sky-blue
static let tarjeta = Color.white.opacity(0.94)
static let linea = Theme.bruma             // 1.6:1 → visible on white
static let textoSecundario = Theme.pizarra // second level of text
static let textoTerciario = Theme.lineaFuerte
static let accentSoft = Theme.cieloSuave
static let sobreAccentSoft = Theme.azul700
static let cardRadius: CGFloat = Theme.cardRadius
```
- `BotonPrincipal`: delete it and use `static var redPrincipal: PrimaryButtonStyle { PrimaryButtonStyle(sobreClaro: true) }` in `extension ButtonStyle where Self == PrimaryButtonStyle`. All the `.redPrincipal` call sites keep compiling, and the result is one primary button app-wide (noche with white text, spring and haptic).
- `BotonSecundario`: height `Theme.buttonHeight`, `.scaleEffect(isPressed ? 0.97 : 1)` with `.spring(duration:0.25,bounce:0.3)`, and `.sensoryFeedback(Haptics.pulsar, trigger: isPressed){_,p in p}`.
- Fix the comment "Cuando entre Allo…" to read "Tipografía Allo vía Font.kith".

### P0.5 `PresentacionesEnRed.swift`: entry card (10 min)
`PresentacionesEntrada`:
- Replace the `Theme.surface` background with `.kithFila(padding: 16)`.
- Left: `Image("KithRed")` at 36 pt (if the asset is missing, `DosTazas(size: 36)`).
- Title: white `.kithDisplay(17,.bold,relativeTo:.headline)` "Presentaciones".
- Subtitle in `.kithTexto(15,.semibold)` `Theme.blancoSuave`:
  - pendientes == 0: "Conecta a dos personas de tu red"
  - pendientes > 0: "\(n) \(n==1 ? "presentación" : "presentaciones") esperando"
- Right, when pendientes > 0: a badge `Text("\(pendientes)").font(.kithDato(15,.bold)).foregroundStyle(Theme.noche).frame(minWidth:28,minHeight:28).background(Color.white, in:.capsule)` with `.contentTransition(.numericText())`. Give it one soft scale beat 1 to 1.08 to 1 on appear, `.spring(duration:0.4,bounce:0.3)`, and no beat under Reduce Motion. Do not loop it: no nagging.
- The chevron is white.
- Use `.buttonStyle(.softPlain)` instead of `.plain`, and `.accessibilityValue(pendientes == 0 ? "" : "\(pendientes) pendientes")`.

### P0.6 Introductions: the social reward (20 min). This is the main moment of delight.
**Plumbing.** Make `PresentacionesView.accion` async and returning a Bool:
`var accion: (PresentacionVista.ID, PresentacionAccion) async -> Bool = { _, _ in true }`.
Thread it through `PresentacionDetalle` and `PresentacionAcciones` as `(PresentacionAccion) async -> Bool`. The previews and captures keep working with the default.

**In `PresentacionesHoja.hacer`**, return the Bool from `app.presentar/pedir/responder`. `.verCafe` returns true. `.bloquear` keeps its current behaviour and returns false. On false, move the error inline: `let msg = app.errorMessage; app.errorMessage = nil; fallo = msg ?? "No ha salido. Prueba otra vez."`. Today the RootView alert cannot appear while a sheet is up, so the failure is silent.

**`PresentacionAcciones` and `PresentacionDetalle`:**
- Remove `sello += 1` on press. `PrimaryButtonStyle` already gives the press haptic, and the research rule is no stacking.
- On tap: `Task { let ok = await accion(.x) ; ... }`. Disable the buttons while in flight and replace the button label with `ProgressView().tint(.white)`.
- If `!ok`: set `pedido = false` (revert the optimistic Bruno state), fire `Haptics.aviso`, and show `Text(fallo)` inline above the buttons in `.kithTexto(15,.semibold)` `Theme.noche`. Never use red.
- If `ok` and the action is `.presentar`, `.proponerCafe` or `.aceptar`, run **the union**. It is in the detail and fully skippable with a tap:
  - t=0: the bridge dot in `CabeceraTrio` (12 pt, `Theme.accent`) travels from the left node to the right node with `.spring(duration: 0.55, bounce: 0.15)`. The connector capsule fills `Red.linea` → `Theme.accent` behind it (trim 0→1, same spring). Add `@State var uniendo` to CabeceraTrio and pass it from PresentacionContenido as `unir: Bool`. Today the connector only fills on `.aceptada`; the union animates it on `.propuesta` too.
  - t=0.55 s: on contact with the right avatar, the right avatar scale goes 1 → 1.08 → 1 with `.spring(duration:0.3,bounce:0.3)` and `Haptics.presentado` (`.success`) fires **here**, not on the tap. Start a burst of 8 bubbles: `Circle` 6–14 pt, `Color.white` / `Theme.cielo` at opacity 0.6–0.9, rising 60–120 pt with ±30 pt drift, fading over 0.8 s with `easeOut`. Draw them in a `TimelineView(.animation)` Canvas or as 8 `@State` offsets. The burst uses the brand's "se funden" vocabulary and no confetti.
  - t=0.75 s: the closing line replaces the body with a `.blurReplace` transition. The copy, in `.kithDisplay(22,.heavy)` `Theme.noche`, with the second line in `.kithTexto(16,.semibold)` `Theme.pizarra`:
    - `.presentar`: "Hecho. Le has abierto una puerta a \(otra.pila)." / "\(otra.pila) decide. Si dice que sí, os avisamos."
    - `.proponerCafe`: "Hecho. Has juntado a \(otra.pila) y \(quien.pila)." / "Si \(otra.pila) acepta, Kith les busca sitio y hora."
    - `.aceptar`: "Hecho. \(quien.pila) se alegrará." / `conCafe` ? "Os buscamos sitio y hora." : "Te avisamos cuando os veáis."
  - t=2.0 s: `cerrar()` dismisses the detail on its own. A tap anywhere sets everything to the final state with `withTransaction(Transaction(animation: nil))` and closes.
  - Reduce Motion: 0.2 s crossfades with the same delays and the same `.success`.
  - VoiceOver: post `AccessibilityNotification.Announcement(closing line)` at t=0 and do not auto-close. Show a "Listo" `.redPrincipal` button instead, and check `UIAccessibility.isVoiceOverRunning`.
  - Celebrate once per id: `@AppStorage("kith.celebrados") var celebrados = ""`, a comma-joined list of ids. Skip the union if the id is already in it. Reopening shows the final state.

**Hardcoded "Carla" bug (`PresentacionAcciones` lines ~42, 45). This is a must-fix.**
`let otra = vista.otra?.pila ?? "La otra persona"`
- Note: `"\(otra) decide si quiere conocer a \(vista.quien.pila)."`
- Pie: `"\(otra) decide. Si no quiere, nadie se entera."`
- Bruno pie: "Solo te la presentamos si ella también quiere." becomes "Solo os presentamos si también quiere." (gender-neutral).

**`PresentacionesView` load error.** In `PresentacionesHoja.carga`, return `.error` when `cargada && app.presentaciones.isEmpty && falloCarga`. Set `falloCarga = app.errorMessage != nil` right after `cargarPresentaciones()`, then nil the message. There is no Services change.

---

## P1, about 35 min

### P1.1 `PresentacionesView.swift`: list on blue (12 min)
- Remove `.kithFondo(.red)`. The sheet's `presentationBackground` paints it now: one shader per layer, not two at 30 fps.
- Title: `.kithDisplay(34, .heavy, relativeTo: .largeTitle)` in white. It matches Tus kith.
- `.cargando`: no card. Show 2 ghost rows of `PresentacionCompacta` shape (circle 48 plus 3 capsules in white 0.35) in `.kithFila()`, then "Buscando a quién presentarte…" in `.kithTexto(17,.semibold)` white.
- `.error`: no card. "No hemos podido cargar." `.kithDisplay(22,.heavy)` white, then "Comprueba la conexión y prueba otra vez." `.kithTexto(16,.semibold)` `Theme.blancoSuave`, then `.redPrincipal` "Probar otra vez".
- Empty: no card. `DosTazas(size: 72)` instead of the `person.2` SF Symbol at system size. "Nada por ahora" `.kithDisplay(24,.heavy)` white. Body: "Cuando alguien de tu red encaje con otra persona que conoces, aparece aquí." `.kithTexto(17,.semibold)` `Theme.blancoSuave`.
- End line (closed ending, no capsule): "Eso es todo esta semana." `.kithTexto(15,.semibold)` `Theme.blancoSuave`, centred.
- `PresentacionDetalle`:
  - Content card: replace `.padding(20).background(Color.white.opacity(0.95)…)` with `.kithTarjeta(padding: 20)` and add `.padding(.horizontal, Red.margin)`.
  - Bottom `safeAreaInset`: remove `.background(Red.fondo)`. The buttons float on the bubbles; the buttons are opaque. Add `.padding(.bottom, 8)`.
  - Remove `.kithFondo(.red)` and `.presentationBackground(Red.fondo)`, and add `.presentationBackground { FondoKith(fondo: .match) }`. Replace `.presentationCornerRadius(28)` with `Theme.cardRadius`.
  - Pies and notes inside `PresentacionAcciones` now sit on blue, not white: switch them to `Theme.blancoSuave` / white with `.kithTexto(15,.semibold)`. `Red.rotulo.weight(.regular)` at footnote size on blue fails contrast.

### P1.2 `PresentacionCompacta.swift` (5 min)
- Remove the `strokeBorder` overlay. This is the "borde raro".
- Background: `.kithTarjeta(padding: 16)` (`Red.tarjeta` with continuous corners and shadow).
- Highlighted: `.shadow(color: Theme.accent.opacity(0.35), radius: 18, y: 8)` plus an 8 pt `Circle().fill(Theme.accent)` before the label.
- Label colour: `Theme.azul700`, not `Red.accion` (3.2:1 → 5.1:1). Make the same change in `PresentacionCard.swift` for "Presentación de tu red".
- Keep `PulsadoSuave` and `.selection`.

### P1.3 `PresentacionPiezas.swift` (5 min)
- `AvatarPresentacion`: the body becomes `PersonAvatar(nombre: persona.nombre, fotoUrl: persona.fotoUrl, size: size)`. Delete `letras` so a person has the same colour everywhere.
- `SiluetaCiega`: `BlindAvatar(size: size)` with `.accessibilityLabel(etiqueta)`. Check the `BlindAvatar` init in `Components.swift:4`.
- `CabeceraTrio` comment: "Azul = tú, noche = la otra persona".
- `PuntosEnEspera`: the second dot is `Color.white` when it sits on blue. Leave it if it is only used inside white cards.

### P1.4 `ProfileCard.swift`: the user's own letter (13 min)
- Background: `.kithTarjeta(padding: 18)`. Remove `.background(Color.white, …)` and keep the padding inside the modifier.
- Avatar 64 with `.overlay(Circle().strokeBorder(Theme.accent, lineWidth: 3))`. Name `.kithDisplay(26, .heavy, relativeTo: .title2)`.
- Labels: `.kithTexto(13,.semibold)`, `Theme.azul700`, `.textCase(.uppercase)`, `.tracking(0.6)`. Use "Buscas", "Ofreces", "Cómo escribirte" (second person).
- busca and ofrece: chips in a wrapping layout. Use the existing `FlowLayout` if the project has one (`git grep FlowLayout`); otherwise a `ViewThatFits` of HStack/VStack. Each chip is `Text(x).font(.kithTexto(15,.medium)).foregroundStyle(Theme.noche).padding(.horizontal,12).padding(.vertical,7)`, with background `Theme.hielo` for busca and `Theme.cieloSuave` for ofrece, in `.capsule`.
- Separator: `Rectangle().fill(Theme.lineaClara).frame(height: 1)` instead of 2 pt hielo.
- **Keep `BloqueRevelado`, `numeroBloques` and the `revelados` contract unchanged.** The onboarding cascade uses them (`AltaTests` may too).

---

## P2: delight, if time is left (about 15 min)

### P2.1 Yo: "Lo que has construido" (`MeView.swift`)
Below the ProfileCard, a row of three numbers in one `.kithFila(padding: 16)` with an equal-width HStack:
- `kith`: `conexiones.count`. Fetch with `.task { conexiones = await app.intentar({ try await $0.red() }) }`, the same call NetworkView makes; no new endpoint.
- `cafés útiles`: `conexiones.filter { $0.servido == true }.count`.
- `presentados`: `app.presentaciones.filter { $0.papel == .presentas && $0.estado != .sugerida }.count`. Call `await app.cargarPresentaciones()` in the same task.

Each number is `.kithDato(28,.heavy)` white with `.contentTransition(.numericText())`, animated from 0 with `.spring(duration:0.6,bounce:0.15)` on load and a single `Haptics.golpeSuave` when the numbers land. The label is `.kithTexto(13,.semibold)` `Theme.blancoSuave`. Accessibility: `.accessibilityElement(children:.combine)` with label "\(a) kith, \(b) cafés útiles, \(c) presentados". All zeros shows: "Tu primer café empieza aquí."

### P2.2 Network milestones (Tier A, once each)
In NetworkView, when `conexiones.count` reaches 1, 3, 5 or 10 and the id `"hito-\(n)"` is not in `@AppStorage("kith.celebrados")`, show a card above the list:
- Big number in `.kithDisplay(56,.heavy)` white with numericText.
- Copy: 1 → "Tu primer kith."; 3 → "Tres kith. Esto empieza."; 5 → "Cinco kith. Ya tienes red."; 10 → "Diez kith. Tu red trabaja por ti."
- `.kithFila`, `Haptics.presentado` once, and tap to dismiss.

Do the same for the first introduction: "Tu primera presentación. Buen kith."

No streaks, no "llevas X semanas".

### P2.3 Housekeeping
- Captures and previews (`PresentacionesCaptura.swift`, `PresentacionEjemplos.swift`): replace `detalle()`'s `Red.fondo.ignoresSafeArea()` with `FondoKith(fondo: .match)`. Wrap the `PresentacionesView` captures in `.background { FondoKith(fondo: .red) }`, because the view no longer paints its own background.

---

## Remove
- Every `Theme.background`, `Theme.surface`, `Theme.textSecondary` and `Theme.textPrimary` in the area. Those tokens are designed for noche; check with `grep -nE "Theme\.(background|surface|textSecondary|textPrimary)" ios/Kith/Views/{Red,Network,Me}`.
- Every `.background(Color.white…)` and `Color.white.opacity(0.9x)` card that is hand-rolled. They become `kithTarjeta` or `kithFila`.
- The `strokeBorder` on `PresentacionCompacta`, `BotonPrincipal` (now an alias), the `Text("Yo")` header and the duplicate `.kithFondo` inside sheets.
- The `sello` haptic on the press of introduction buttons, now replaced by `.success` on server confirmation.
- The hardcoded "Carla" in the copy.

## Haptic map (this area)
- Chip or row open: `.selection`.
- Button press: from `PrimaryButtonStyle` or `SoftPressStyle` (no extra haptic).
- Introduction confirmed by the server: `.success` (`Haptics.presentado`) at the moment the dot reaches the avatar.
- Repaso sent: `Haptics.confirmar`.
- Failure: `.warning` (`Haptics.aviso`).
- Never two `.success` within 1 s. Bruno's reveal `.success` in `PresentacionContenido` stays; it is a different role.

## Acceptance checks
1. `xcodegen && xcodebuild test -scheme Kith` passes, KithTests included. `PapelesV14Tests` uses `seMuestraEnLista` and `PresentacionEjemplos`, both untouched.
2. Tabs Kith and Yo, plus the Presentaciones, detail, repaso and ajustes sheets, show bright blue bubbles. No noche shows while dragging a sheet or overscrolling (the RootView change is up to the orchestrator).
3. `grep -nE "Theme\.(background|surface)|Color\(hex" ios/Kith/Views/{Red,Network,Me}` returns nothing.
4. No card in the area has a stroke. Every card uses `style: .continuous` and `Theme.cardRadius`.
5. Demo trio: Ana presents Carla to Bruno. "Presentarlos con un café" runs the press haptic, then the server, then the dot travels, then `.success` on contact, then "Hecho. Has juntado a Carla y Bruno.", then auto-close at about 2 s. The entry badge count drops. Reopening shows the final state without replaying. With a non-demo name, no "Carla" appears.
6. With the server stopped, an introduction shows an inline message plus `.warning`, Bruno's optimistic state reverts, and no alert pops up after the sheet closes.
7. Reduce Motion: no travel and no bubbles, 0.2 s fades, haptics kept. VoiceOver: the union is announced, there is no auto-close, and "Listo" is available. The badge reads "N pendientes".
8. Dynamic Type at AX3: rows wrap, and "Valorar" and the badge stay at 44 pt or more.
9. Small text on blue or glass is semibold at 15 pt or more. Body text regular weight appears only inside white cards.
10. Yo shows greeting, ProfileCard with chips, the three numbers (P2), repaso and cerrar sesión. Long-pressing the wordmark still opens Ajustes.

## Coordination
Álvaro may touch Red/Me for #91 and #59. These changes are visual and structural only. The only signature change is the async-Bool `accion` across `PresentacionesView`, `PresentacionDetalle`, `PresentacionAcciones` and `PresentacionesHoja`; post it on the Message Board before merging. No Services or Model files change.

---

## 

# Spec: Encounter, reveal and event (Kith iOS)

Read from `origin/main`: `ios/Kith/Views/Encounter/EncounterFlowView.swift` (503 lines), `RevealView.swift` (217), `ios/Kith/Views/Event/EventView.swift` (171) and `ios/Kith/Views/Components/ObjetosPantallas.swift` (176). I also checked how they depend on `HapticsEncuentro.swift`/`TiempoRevelado`, `Theme.swift`, `Haptics.swift`, `Components.swift` (`PersonAvatar`), `KithArtwork` (it is a `Shape` with `.drop`), `NetworkView` (it uses `RatingView`) and `KithTests` (lines 457-459 check `TiempoRevelado`).

**Goal:** the phone tap and the reveal are the peak of the product. Every frame sits on the bright blue, with white content. There is one peak: two cups → fusion → flash → face → name, and the haptic lands on the name. There are no black screens, no white "servilleta" card and no rating at the peak.

**Budget:** about 2 h. P0 takes about 75 min, P1 about 35 min, P2 is optional.

---

## 0. Files outside the area (tokens only, nothing else)

`ios/Kith/Theme/Theme.swift`, inside `enum Theme`, add two tokens:
```swift
/// Texto secundario directamente sobre el azul: solo con peso semibold o mayor (3,2:1).
static let tintaSobreAzul = Color.white.opacity(0.9)
/// Divisores y aros finos sobre el azul.
static let lineaSobreAzul = Color.white.opacity(0.28)
```
Nothing else changes outside the area:
- `TiempoRevelado` and `HapticsEncuentro` are not touched. The view keeps reading their timings, so the tests at `KithTests.swift:457-459` keep passing.
- `EventBanner` (in ProposalsView) is not touched. EventView gets its own header instead.

## 1. Shared helpers, in `ObjetosPantallas.swift` (in the area)

1. **`BotonCerrarCristal`**: `Button { action } label: { Image(systemName: "xmark").font(.kith(.headline)).foregroundStyle(.white).frame(width: Theme.minTouch, height: Theme.minTouch).kithGlass(in: Circle()) }.buttonStyle(.softPlain).accessibilityLabel("Cerrar")`.
2. **`EstalloGotas(trigger: Int)`**: the brand burst used at the peak. It draws 12 `KithArtwork(mark: .drop).fill(.white)` drops, 8 to 16 pt, sizes picked deterministically by index. Each one goes out radially (angle `i * 30° + 8°`, distance 90 to 150 pt), with opacity 0.9 → 0, scale 0.4 → 1, rotation following the angle. Use one `keyframeAnimator(initialValue: 0.0, trigger:)` that drives progress 0 → 1 with `CubicKeyframe(1, duration: 0.9)` easeOut. Set `allowsHitTesting(false)` and `accessibilityHidden(true)`. With `accessibilityReduceMotion` it renders `EmptyView()`. Do not use multicolour confetti.
3. **`OndaExpansiva(trigger: Int)`**: `Circle().strokeBorder(.white, lineWidth: 3)` with scale 0.3 → 3 and opacity 1 → 0 over 0.6 s, easeOut, from a keyframeAnimator. Hidden under Reduce Motion.
4. **`BarraTapada`**: add `var etiqueta = "Tapado. Se sabe al acabar el café"` and use it in `.accessibilityLabel(etiqueta)`. The default stays as it is, because MeetupComponents uses it.
5. **`ConTapado`**: add a doc line saying `tinta` must be `.white` when it sits directly on FondoKith. No behaviour change.
6. **`SecundarioSobreClaro`**: replace `.opacity(0.7)` with the same feedback as the primary button: `.scaleEffect(configuration.isPressed ? 0.97 : 1)`, `.animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)` and `.sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }`.
7. **`TrozoTicket`**: default `radio` becomes `Theme.cardRadius`, and the `UnevenRoundedRectangle(..., style: .continuous)`. **`TicketView`** needs no other change. Check visually that the Meetups ticket still looks right with radius 28. If the notches look odd, use `radio: 22` with continuous corners instead.
8. **`DosTazas`**: no API change. KithApp, Meetups, Network and Match use it.

## 2. P0: `RevealView.swift`, the peak (about 35 min)

**Remove:**
- `FondoKith(fondo: .match)` from the body, so only the parent paints a background. Two Metal shaders at 30 fps during the peak was the source of the jank risk.
- The white `servilleta`: `.background(Color.white, in: .rect(cornerRadius: 14))`, `.rotationEffect(-0.8)`, the `ScrollView`, and the `Teléfono`/`Correo` `FilaTicket`s with their note.

**New API:** `RevealView(conexion:, hapticos:, onFundido: () -> Void = {}, onListo: () -> Void)`. `onListo` replaces `onSave`.

**Layout:** a centred VStack on the blue, all white, `.padding(.horizontal, Theme.margin)`, from top to bottom:
1. `Spacer(minLength: 24)`.
2. **The fusion slot**: `ZStack { OndaExpansiva; tazas; avatar; EstalloGotas }` with `.frame(height: 150)`. The cups fuse exactly where the face appears.
   - Avatar: `PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl, size: 112)` with `.overlay(Circle().strokeBorder(.white, lineWidth: 4))` and `.shadow(color: Theme.noche.opacity(0.18), radius: 24, y: 12)`.
   - Avatar entry: `scaleEffect(fase >= .persona ? 1 : 0.2)`, `blur(radius: fase >= .persona ? 0 : 12)`, opacity 0 → 1, `.spring(duration: 0.5, bounce: 0.3)`. Under Reduce Motion it is opacity only, 0.2 s.
3. Eyebrow **"Ya sois kith"**: `.kithTexto(17, .bold)`, `Theme.tintaSobreAzul`, `aparece(orden: 0)`.
4. Name: `Text(conexion.otra.nombre)`, `.kithDisplay(44, .heavy, relativeTo: .largeTitle)`, `.white`, `.multilineTextAlignment(.center)`, `minimumScaleFactor(0.6)`, `lineLimit(2)`. Keep `scaleEffect(visible ? 1 : 1.12)` and use `aparece(orden: 1, muelle: true)`. "Era " is gone.
5. `papel` (puesto, empresa): `.kithTexto(17, .semibold)`, `Theme.tintaSobreAzul`, `orden: 2`.
6. When there is a `pregunta`, a glass block: `VStack(alignment: .leading, spacing: 6) { Text("Empieza por aquí").font(.kithTexto(15, .bold)).foregroundStyle(Theme.tintaSobreAzul); Text("«\(pregunta)»").font(.kithDisplay(20, .bold, relativeTo: .headline)).foregroundStyle(.white) }.padding(18).frame(maxWidth: .infinity, alignment: .leading).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, `orden: 3`.
7. Logistics in one line: `Label("\(conexion.donde) · \(Formato.dia(conexion.cuando))", systemImage: "cup.and.saucer.fill")`, `.kithDato(15, .semibold)`, `Theme.tintaSobreAzul`, `orden: 4`.
8. `Spacer()`.
9. `Button("Listo", action: onListo).buttonStyle(.kithPrimarySobreClaro)`, `orden: 6`. Under it: `Text("Ya está en Tus kith.")`, `.kithTexto(15, .semibold)`, `Theme.tintaSobreAzul`, `orden: 6`, `minHeight: Theme.minTouch`.

**Stagger:** in `aparece`, replace `TiempoRevelado.escalon` with a local `private static let paso: TimeInterval = 0.08` (research: 70 to 90 ms). Keep `spring(duration: 0.5, bounce: muelle ? 0.3 : 0.12)`.

**Choreography.** Times run from the screen appearing. They come from `TiempoRevelado`, which `hapticos.revelado()` has already scheduled in one go:

| t | Visual | Haptic (already scheduled) |
|---|---|---|
| 0 | the cups at ±110 slide toward ±46 and clink, `.spring(duration: 0.55, bounce: 0)` | pulse 0.35 |
| 0.35 | (still approaching) | pulse 0.55 |
| 0.55 `fundido` | `fase = .fundidos`: cups at 0; **full-screen flash** `Color.white.opacity(0.55).ignoresSafeArea().blendMode(.plusLighter)`, in with `.easeOut(0.12)` and out with `.easeOut(0.35)`; `OndaExpansiva` + `EstalloGotas` trigger += 1; call **`onFundido()`** (the parent swaps the background under the flash) | |
| 0.7 | | pulse 0.75 |
| 0.95 `persona` | cups fade out (`opacity 0`, scale 1.08); avatar springs in | |
| 1.00 `nombre` | eyebrow appears (orden 0) | **strong hit 1.0/0.85**, the haptic peak on the face and name |
| 1.08 / 1.16 / 1.24 / 1.32 | name / papel / pregunta / logística | |
| 1.43 | CTA "Listo" and the closing line | |

Total: under 1.6 s to the CTA.

- **Skip:** `.contentShape(.rect).onTapGesture { if fase < .persona { ceremoniaTask?.cancel(); withTransaction(Transaction(animation: nil)) { fase = .persona }; anunciar() } }`. Store the task in `@State var ceremoniaTask`, started from `.onAppear` and cancelled in `.onDisappear`. The haptic pattern is already scheduled and may finish; that is acceptable.
- **Reduce Motion / VoiceOver:** unchanged from today. `fase = .persona` at once with 0.35 s fades. Call `onFundido()` immediately. The single haptic stays. Show no flash, burst or ring.
- **Announcement:** change it to `"Ya sois kith. \(nombre)\(papel.isEmpty ? "" : ", \(papel)")"`.

**`RatingView`** stays in this file, because `NetworkView` uses it. It is no longer used in the encounter flow. Restyle it:
- All text white. Title: `"¿Qué tal el café?"` in `.kithDisplay(34, .heavy)`.
- Body: `.kithTexto(16, .semibold)`, `Theme.tintaSobreAzul`. Same copy: "Es privado: X no lo verá. Sirve para afinar tus próximos cafés."
- Buttons: "Sí, mucho" `.kithPrimarySobreClaro`, "No tanto" `.kithSecundarioClaro`. Add `.accessibilityAddTraits(sent == x ? .isSelected : [])`.
- After choosing, swap the buttons for `Text("Gracias. Lo usamos para afinar tu próximo café.")` in `.kithTexto(17, .semibold)` white, with `.contentTransition(.opacity)`. Wait 600 ms (0 under Reduce Motion), then call `onDone()`.
- Haptic: `.selection`, not success.
- Call: `app.intentar(reintentos: 0, silencioso: true) { ... }`. The rating is optional and its errors are not shown.
- "Más tarde": white, `.kithTexto(17, .semibold)`.

## 3. P0: `EncounterFlowView.swift` (about 30 min)

1. **One background, swapped at the flash.**
   - Add `@State private var fondoMatch = false`. The body uses a single `FondoKith(fondo: fondoMatch ? .match : .faro)`.
   - `RevealView(..., onFundido: { fondoMatch = true }, onListo: { dismiss() })`.
   - The swap is instant, but it happens under the 0.55-opacity flash, so it reads as part of the peak.
2. **Remove the `.valoracion` phase.** Rating moves after the coffee (Network → `RatingView`). Delete the `case valoracion(Conexion)` and its branch, and simplify `isFinal` to `if case .revelado = phase`. The flow closes on "Listo", so it ends on the high.
3. **Content colour:** `.foregroundStyle(Theme.noche)` on the Group becomes `.white`.
   - `FindView` and `FaceToFaceView`: remove every `.foregroundStyle(Theme.noche)` on text.
   - Small text (13 to 16 pt regular) becomes `.kithTexto(15, .semibold)` in `Theme.tintaSobreAzul`.
   - Headlines stay `.kithDisplay` in white. The figure `kithDato(56)` is white.
4. **Close button:** use `BotonCerrarCristal { dismiss() }` with `.padding(.leading, Theme.margin).padding(.top, 4)`.
5. **Merge the two `.onChange(of: encounter.tapped)`** into one:
   `if tapped { hapticos.tap(); if phase == .buscar { withAnimation(.smooth) { phase = .caraACara } } }`.
   Delete `revealCount`. Fix the comment "La cifra en Martian Mono" to "Allo con cifras tabulares".
6. **Brújula on glass**, so the bubbles show through:
   - The disc `Circle().fill(Color.white.opacity(0.86))` becomes `Circle().fill(.clear).kithGlass(in: Circle()).overlay(Circle().strokeBorder(Theme.lineaSobreAzul, lineWidth: 1.5))`. Keep `.entradaKith()`.
   - Tick marks `.white.opacity(0.7)`. The inner ring `Theme.lineaSobreAzul`.
   - Needle `.white` (outline `.white`); the other person's dot `Theme.noche`.
   - On "Aquí": fill `.white` instead of `Theme.azul`, with "Aquí" and the needle in `Theme.noche`. Keep the existing springs.
   - `LatidoOnda`: add `var color: Color = .white` in place of `Theme.accent`.
   - Size: `.frame(maxWidth: 280, maxHeight: 280).aspectRatio(1, contentMode: .fit)`. Inside, wrap in a `GeometryReader` with `r = min(w, h) / 2`: tick offset `-r * 0.914` (was -128 at r = 140), dot offset `-r * 0.714`, needle frame `r * 0.8`. Change `padding(.top, 56)` in FindView to `52`; it is enough for the glass close button.
7. **Permission denied:** in FindView, when `encounter.finder.permisoDenegado`, add `Button("Abrir Ajustes") { UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) }.buttonStyle(.kithSecundarioClaro)` above "Ya nos vemos". Shorter copy: "Activa «Dispositivos cercanos» en Ajustes. Mientras, pulsad «Ya nos vemos»."
8. **The tap gets a visual echo** (FaceToFaceView receives `conectando: Bool = encounter.tapped || tapping` and `fallos: Int`):
   - Cups: `DosTazas(size: 116, juntas: true)`, with an extra `.offset` pulling them together and `.scaleEffect(conectando ? 1.06 : 1)` with `.spring(duration: 0.35, bounce: 0.3)`.
   - Behind the cups, `LatidoOnda(color: .white)` keeps beating. In EncounterFlowView add `.task(id: tapping) { while tapping && !Task.isCancelled { fuerzaLatido = 0.7; latidos += 1; try? await Task.sleep(for: .milliseconds(800)) } }`. It is visual only, with no extra haptic; `hapticos.tap()` already fired.
   - Title: `Text(conectando ? "Conectando…" : titulo)` with `.contentTransition(.opacity)` and `.animation(.smooth(duration: 0.25), value: conectando)`. `titulo = hasQuedada ? "Estáis en la misma mesa." : "Ya estáis cara a cara."`
   - Status: `.kithTexto(16, .semibold)` white, inside `.padding(.horizontal, 14).padding(.vertical, 8).kithGlass(in: Capsule())`.
9. **Retry and failure copy** in `tap()`:
   - Set `status = nil` right after `tapping = true`.
   - Waiting copy: "Esperando a su iPhone…". No server: "Sin conexión. Reintentando…".
   - On timeout: `status = "Casi. Volved a juntar los iPhone."` and `fallos += 1`.
   - At the view root: `.sensoryFeedback(.warning, trigger: fallos)`.
   - In FaceToFaceView, when `fallos > 0 && !conectando`, the primary button label is "Probar otra vez" (same `confirmTogether` action). The user is never sent back to the start.
   - Instruction line: "Juntad la parte de arriba de los iPhone." in `.kithTexto(15, .semibold)`, `Theme.tintaSobreAzul`.
10. **Encounter mode without a peer:** add `@State var ayuda = false` and `.task { try? await Task.sleep(for: .seconds(15)); ayuda = !encounter.link.isConnected }`. When `ayuda` is set, show "Abrid Kith los dos en esta pantalla y acercad los iPhone." in the same glass capsule.

## 4. P0: `EventView.swift`, black screen and dark cards (about 25 min)

1. **Background and nav bar:** on the ScrollView add `.scrollContentBackground(.hidden)`, `.background { FondoKith(fondo: .faro) }`, `.toolbarBackground(.hidden, for: .navigationBar)`, `.toolbarColorScheme(.dark, for: .navigationBar)` and `.tint(.white)`. Keep the system back button so swipe-back works. Put `.foregroundStyle(.white)` on the VStack.
2. **Header:** replace `EventBanner` (which paints `Theme.surface`) with a private `CabeceraEvento`.
   - Content: `HStack { Circle().fill(.white).frame(width: 8, height: 8); Text("\(evento.lugar) · \(evento.asistentes) aquí").font(.kithTexto(15, .semibold)) }.padding(.horizontal, 14).frame(minHeight: Theme.minTouch).kithGlass(in: Capsule())`, with no chevron.
   - Then `Text(evento.nombre).font(.kithTexto(17, .bold)).foregroundStyle(Theme.tintaSobreAzul)`.
3. **Title:** "Agita para descubrir" stays at `.kithDisplay(34, .heavy)`.
4. **Automatic check-in:**
   - Replace `@State checkedIn` with an `@AppStorage` set in `init`: `_checkedIn = AppStorage(wrappedValue: false, "kith.checkin.\(evento.id)")`.
   - `.task { if checkedIn { shake.start(); await cargarSala() } else if app.estaEnEvento(evento) { await checkin() } }`.
   - The "Estoy aquí" button stays only as a fallback, with `.buttonStyle(.kithPrimarySobreClaro)`. Its copy uses `.kithTexto(16, .semibold)` and `Theme.tintaSobreAzul`.
5. **`shakeCard`:**
   - Remove `.kithCard()` and use `.padding(24).frame(maxWidth: .infinity, minHeight: 200).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`.
   - Icon: `.font(.system(size: 56))`, `.foregroundStyle(.white)`, `.symbolEffect(.wiggle, options: .repeating, isActive: !shaking)` (iOS 18+; on 17, `.symbolEffect(.bounce, value: shakeCount)` behind `if #available`).
   - Copy: `.kithTexto(17, .semibold)` white. "Agita el móvil a la vez que alguien cerca" / "Buscando a quien agitó contigo…".
6. **Haptics:**
   - `.impact(weight: .heavy)` on `shakeCount` becomes `.impact(weight: .medium)`, a physical event.
   - Add `.sensoryFeedback(.success, trigger: match?.propuesta?.id) { _, n in n != nil }`. A mutual shake is a Tier A peak.
   - When there is no match, use `.selection` (it costs nothing; do not use a warning).
   - `noMatch` clears itself with `.task(id: noMatch) { if noMatch { try? await Task.sleep(for: .seconds(3)); withAnimation { noMatch = false } } }`. Copy: "Nadie ha agitado a la vez. Prueba con alguien cerca."
7. **Match block:**
   - `.kithCard(highlighted: true)` becomes `.padding(20).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).strokeBorder(.white, lineWidth: 1.5))`, with `.id("match")`.
   - Title: "¡Habéis agitado a la vez!" in `.kithDisplay(22, .bold)`.
   - Pregunta in `.kithTexto(17, .semibold)`.
   - Button "Juntad los iPhone" (`iphone.radiowaves.left.and.right`) with `.kithPrimarySobreClaro`; its label shows `ProgressView().tint(.white)` while `abriendo`.
   - Wrap the scroll in a `ScrollViewReader`. In `.onChange(of: match?.propuesta?.id)`, call `withAnimation(.smooth) { proxy.scrollTo("match", anchor: .top) }`.
   - Transition: `.scale(0.92).combined(with: .opacity)` with `.spring(duration: 0.45, bounce: 0.25)`.
8. **Room (sala):**
   - Label "Te conviene aquí" in `.kithTexto(15, .bold)`, `Theme.tintaSobreAzul`.
   - Rows without `.kithCard()`, separated by `Rectangle().fill(Theme.lineaSobreAzul).frame(height: 1)`. They are not tappable and have no chevron.
   - If `checkedIn && sala.isEmpty`: "Aún no hay nadie que te encaje aquí. Agita cuando tengas a alguien cerca." in `.kithTexto(16, .semibold)`.
9. **`BlindRow`:**
   - `rol` in `.kithTexto(17, .bold)` white; `detail` in `.kithTexto(15, .semibold)`, `Theme.tintaSobreAzul`, `lineLimit(2)`.
   - Distance chip: `.foregroundStyle(Theme.noche)`, `.background(.white, in: .capsule)`, `.kithDato(13, .semibold)`.
   - `.accessibilityElement(children: .combine)`.
10. **P2 (optional, 10 min):** after a match with a `quedadaId`, open the encounter automatically 1.2 s later, cancelling if the user leaves: `.task(id: match?.propuesta?.id)`. This saves one tap.

## 5. Moments of delight (the only ones in this area)

- **Arrival ("Aquí"):** the glass compass fills white, "Aquí" in noche, a 4 pt tremor. Already exists; now it reads against the blue.
- **Tap:** the cups snap together at 1.06 scale, a white wave every 0.8 s, "Conectando…". The haptic is `hapticos.tap()`, already there.
- **Reveal (Tier S, once per connection, because this screen only exists in the flow):** two cups → fusion → full-screen flash with the background swapping to `.match` underneath → white ring + 12 drops → avatar with white ring → name with the strong hit → stagger → "Ya sois kith" → "Listo".
- **Mutual shake (Tier A):** `.success` and the match card scrolls into view.
- **Success haptic in this area:** only the scheduled strong hit at the name (`TiempoRevelado.nombre`) and the mutual shake. Nothing else uses `.success`; the rating uses selection.

## 6. Acceptance checks

- [ ] `xcodegen && xcodebuild test` (KithTests) passes, with no changes to `TiempoRevelado` or the tests.
- [ ] Demo: Hoy → event banner → EventView shows bubbles on the blue, with a transparent nav bar and white back chevron. Not a single black pixel, including after swipe-back and re-entry. Check-in is remembered.
- [ ] Simulated encounter (`app.encuentroSimulado`): Buscar → Aquí → cara a cara → tap → reveal → "Listo" closes the flow. There is no rating screen in the flow, and the Network rating sheet still works with the new style.
- [ ] Only one `FondoKith` exists during the reveal: grep `FondoKith` in RevealView = 0.
- [ ] Screen recording: the strong haptic lands within 50 ms of the face and name appearing; the flash hides the background swap; the CTA is visible within 1.6 s or less.
- [ ] Tapping during the ceremony jumps to the final state at once.
- [ ] Reduce Motion: no movement, flash, burst or ring; 0.2 to 0.35 s fades; one haptic. VoiceOver hears "Ya sois kith. {nombre}, {puesto, empresa}" once, and the content is readable when it lands.
- [ ] iPhone SE (3rd gen) and 16 Pro Max: the compass scales down; nothing is clipped and the buttons are visible without scrolling. Dynamic Type XXL: the reveal name shrinks via `minimumScaleFactor` and the CTA is still reachable.
- [ ] Tap failure (no peer within 30 s): a `.warning` haptic, "Casi. Volved a juntar los iPhone.", and the button reads "Probar otra vez". No alert.
- [ ] No hex colours in views: grep `Color(hex` in the 4 files = 0. Body text on blue is ≥15 pt semibold or sits on glass. No `Theme.noche` text on the blue except inside the white "Aquí" disc and the distance chip. No "by Nova" text.
- [ ] `Theme.textSecondary`, `.kithCard(` and `Theme.surface` no longer appear in EventView, EncounterFlowView or RevealView.

## 7. Explicitly out of scope

- The Dynamic Island / Live Activity for the coffee.
- The "Tus kith" N → N+1 counter, and the first-kith milestone card. AppModel holds no network count, so these would need NetworkView/AppModel changes; it is a follow-up issue.
- Moving the rating to about 75 min after the coffee via a notification: the Recordatorios area.
- Retuning `TiempoRevelado`.

---

## 

# Spec: sending the letter and "Kith te está leyendo" (EnvioView + DatosFinalesView)

I read the code from origin/main: `ios/Kith/Views/Onboarding/EnvioView.swift`, `DatosFinalesView.swift`, `AltaView.swift`, `PasosAlta.swift` (ResumenCarta), `ObjetosMarca.swift`, `Theme/Haptics.swift`, `Theme/Theme.swift`, `Services/APIClient.swift`, `Services/AppModel.swift`, `App/KithApp.swift` and `KithUITests/AltaUITests.swift`.

**Goal:** after signing, the letter seals itself and flies up into the Dynamic Island. The island becomes a live pill and shows four real "investigation" steps that use the user's own data, then hands over to the first proposal.
- Total time from signing to proposal: about 6 s when the API is fast.
- Hard cap: 25 s.
- No taps needed.
- No black backgrounds, no white cards, no `sinServidor` screen.

---

## 0. What exists today and what is wrong (short)

- **The letter.** `cartaGrande` wraps `ResumenCarta`, which is a night-blue box with radius 14, inside a white frame with padding 10 and the same radius 14. The radii are not concentric (these are the "bordes raros"). The fold uses `scaleEffect(y:)`, so the text gets squashed.
- **Text colour.** All text uses `Theme.noche` on blue. `OdometroView` also defaults to noche.
- **The fake island.** It is a fixed black 126×37 capsule at `max(8, arriba-48)`. It looks wrong on notch phones and on the SE. It also moves down when `AvisoSinServidor` adds a top inset.
- **No investigation moment.** There is an odometer, then up to 13 s of "Preparando tu primer café" in 15 pt medium.
- **`propuestas()` timeout.** It uses the default 8 s timeout. With the real engine it takes about 13 s, so the call throws, `app.intentar` sets `sinServidor = true`, and the user lands on `SinServidorView` at the exact moment of delivery. **This is a demo-breaking bug.**
- **The result is discarded.** The `propuestas` result is thrown away (`_ =`), so ProposalsView fetches again and shows a second spinner.
- **Error card.** It is solid white with radius 28 and placed with `.position`. It also sets `app.sinServidor = true`.
- **Two shaders.** `FondoKith(.bienvenida)` is drawn twice: once in AltaView and again in EnvioView.
- **Dead code.** `DatosFinalesView.swift` is not referenced anywhere in the app or the tests. It uses the system font, white fields and dark previews.

---

## 1. Files and ownership

**Edit (this area):**
- `ios/Kith/Views/Onboarding/EnvioView.swift`: rewrite the body; keep the same `init(modelo:volverA:)` signature so AltaView compiles unchanged.
- `ios/Kith/Views/Onboarding/DatosFinalesView.swift`: **delete**. XcodeGen uses `sources: - path: Kith`, so there is nothing to change in the project; run `xcodegen` if the `.xcodeproj` is committed.

**Add (helpers this area needs; small and additive):**
1. **New file `ios/Kith/Theme/IslaDinamica.swift`.** Island geometry shared with WelcomeView. The Welcome lead should adopt it to fix the gap between the island and the envelope.
2. **`Theme.swift`, three tokens:**
   - `static let isla = Color.black`: the island ink. Pure black so the pill merges with the hardware island.
   - `static let veloTexto = noche.opacity(0.22)`: tint behind blocks of white text on blue. It raises contrast from about 3.2:1 to above 4.5:1.
   - `enum Motion` with the timings listed in §6.
3. **`Haptics.swift`:**
   - `static func paso(_ n: Int) -> SensoryFeedback { .impact(flexibility: .soft, intensity: [0.35, 0.55, 0.75][min(max(n,0),2)]) }`
   - `static let llega = SensoryFeedback.impact(weight: .medium)`: the envelope touches the island.
   - Fix the comment on `sello` ("El sello de Poso" becomes "El sello cae sobre el sobre").
4. **`AppModel.swift`, one property (cross-area, additive):** `var semanaInicial: PropuestasSemana?`. EnvioView fills it. **The Proposals lead** adds 3 lines in `ProposalsView.cargar()`:
   `if let s = app.semanaInicial { semana = s; app.semanaInicial = nil; return }`
   If they don't, nothing breaks: ProposalsView just fetches again.

**Not touched, but flagged to their owners:**
- `KithApp.swift` RootView, line 42: `.background(app.paso == .listo ? Theme.background : Theme.azul)` flashes to black during the hand-off. Change it to `Theme.azul` always, or to `FondoKith(.propuestas)`. This is the root/shell lead's file.
- `FondoKith.desenfoque` 10 → 6, as the founder asked ("menos blur"). It is a global token; whoever owns Theme should make the change.
- `ObjetosMarca.swift`: `PosoView` (the seal) uses a two-colour gradient `[accent, noche]`. Make it one ink: `KithArtwork(mark: .symbol).fill(Theme.noche)`. The `OdometroView` doc still says "Martian Mono".
- `PasoCarta` (the PasosAlta lead): remove "Abre tu carta / toca el sello". Signing *is* sending. Reuse `CartaPapel` from §2.3 so the letter on that screen and the one that flies are the same object.

---

## 2. EnvioView: the new choreography

### 2.1 State model (replaces about 25 loose `@State`s)

```swift
enum Fase: Equatable { case carta, plegando, sobre, vuelo, enviada, investigando, listo, error(String) }
enum Paso: Int, CaseIterable { case carta, perfil, comunidad, eleccion }
@State private var fase: Fase = .carta
@State private var pasoActual: Paso? = nil      // active step
@State private var hechos: Set<Paso> = []       // completed steps (check)
@State private var detalle: [Paso: String] = [:] // real data line for each step
@State private var resultado: RespuestaPerfil?
@State private var semana: PropuestasSemana?
@State private var valor = 0.0                   // odometer
@State private var prisa = false                 // tap to skip: shortens the minimums, never the real waits
@State private var islaAbierta = false           // expanded pill
@State private var progresoIsla = 0.0            // bar inside the pill, 0…1
@State private var intento = 0
// Haptic triggers: tLlega, tEnviada (.success), tPaso (Int), tListo (.success)
```

Keep the existing `SobreView` envelope (`abre`, `selloEscala`, `selloOpacidad`) and `sobreY` / `sobreEscala` / `sobreOpacidad`.

### 2.2 Layout (no absolute `y0` for text)

```
ZStack {
  if fase >= .investigando { FondoKith(fondo: .faro).transition(.opacity) }   // AltaView's .bienvenida is already underneath; do not repeat it
  VStack(spacing: 0) {
     Color.clear.frame(height: isla.bajo + 24)    // room for the island/pill
     titular                                      // kithDisplay 30 heavy, white
     Spacer(minLength: 16)
     hueco del sobre/carta (measured with onGeometryChange → centroHueco)
     Spacer(minLength: 16)
     listaPasos (when fase >= .investigando) or error
  }.padding(.horizontal, Theme.margin).padding(.bottom, abajo + 16)
  capa a pantalla completa: carta + sobre (positioned at centroHueco, flies to isla.centro)
  pillIsla (top layer, allowsHitTesting(false), accessibilityHidden(true))
}
.contentShape(.rect).onTapGesture { prisa = true }   // skip
```

- Envelope width: `anchoSobre = min(280, ancho - 2*Theme.margin - 20)`. Use 240 on the SE.
- Delete `.padding(.horizontal, 0)`.
- Read insets from the **window**, not from the GeometryReader: `IslaDinamica.actual()`. That way the `AvisoSinServidor` inset cannot move the island.

### 2.3 The letter: one piece, on style (`struct CartaPapel`, internal so PasoCarta can reuse it)

- White paper: `RoundedRectangle(cornerRadius: 24, style: .continuous)`, padding 18, `fixedSize(horizontal: false, vertical: true)` (no fixed height), `.clipShape(same)`.
- Soft shadow: `Theme.noche.opacity(0.18)`, radius 20, y 10.
- Letterhead: a 14 pt `KithArtwork(mark: .drop)` filled `Theme.noche` at top right. One ink, no blue.
- Rows ("Soy", "Busco", "Me piden consejo en", "Si me escribe alguien"):
  - Label: `.kithDato(11, .semibold, relativeTo: .caption2)` in `Theme.pizarra`.
  - Value: `.kithDisplay(16, .bold, relativeTo: .headline)` in `Theme.noche`, `lineLimit(3)`.
- `accessibilityElement(children: .combine)`, label "Tu carta".
- **No night box inside, no outer frame.**

### 2.4 Timeline (Reduce Motion off)

The `/api/perfil` request starts at t = 0, as it does today. Times are measured from the moment EnvioView appears, which is right after signing.

| t (s) | Visual | Haptic |
|---|---|---|
| 0.00 | `CartaPapel` sits in the gap. The headline "Enviando tu carta…" fades in: easeOut 0.2. | none |
| 0.15 | The letter text fades to 0 (easeOut 0.12). From here on only blank paper is folded, so nothing gets squashed. | none |
| 0.25 | Fold 1: `plegado` 0 → 0.5 via `rotation3DEffect(.degrees(-plegado*160), axis:(1,0,0), anchor:.bottom, perspective:0.5)` on the top third, or simply `scaleEffect(y: 1-0.6*plegado, anchor: .center)`. `spring(duration: 0.3, bounce: 0)`. | `Haptics.golpeSuave` |
| 0.50 | Fold 2: `plegado` → 1. Same spring. The envelope appears behind it with `abre = 0.5`, smooth 0.25. | `Haptics.golpeSuave` |
| 0.75 | The letter slides into the envelope through the existing mask (`easeIn 0.3`), then `cartaPuesta = true`. | none |
| 1.10 | The flap closes: `abre` 0.5 → 0, easeInOut 0.3. | none |
| 1.40 | The seal drops: `selloEscala` 2.4 → 1, `spring(duration: 0.3, bounce: 0.25)`. | `Haptics.sello` at +0.15 s |
| 1.75 | **Suction:** the envelope stretches `scaleEffect(x: 0.7, y: 1.15)` over 0.12 s easeIn. | none |
| 1.87 | **Flight:** `sobreY` goes to `isla.centro.y - centroHueco.y` and `sobreEscala` to `126/anchoSobre*0.6`, with `spring(duration: 0.55, bounce: 0.08)`. `sobreOpacidad` → 0 with easeIn 0.15, delay 0.4. | none |
| 2.35 | **Contact.** The pill opens from 126×37 to `min(ancho-24, 340)`×64, `spring(duration: 0.45, bounce: 0.3)`, anchor .top. Content: white `KithArtwork(.drop)` 18 pt, then "Enviada" in `.kithTexto(15, .semibold)` white, then `checkmark.circle.fill` with `.symbolEffect(.bounce, value:)`. | `Haptics.llega` (impact medium) |
| 2.50 | The headline changes to **"Enviada."** (crossfade 0.2). The success haptic fires here. | **`.success`**, the onboarding 100% moment; first of two |
| 2.90 | `fase = .investigando`. `FondoKith(.faro)` fades in over 0.6 s. The headline becomes **"Kith te está leyendo."** The pill keeps its size: its text crossfades upward to the active step and a 3 pt white progress bar runs inside the pill's bottom edge. | none |
| 2.90+ | The four steps run (§2.5). | `Haptics.paso(0/1/2)` on each check |
| end | **"Hay alguien."** (§2.6) | **`.success`**, second; at least 3 s after the first |

The pill content uses `contentTransition(.opacity)` plus an 8 pt upward offset, with `spring(duration: 0.4, bounce: 0)`.

### 2.5 The four investigation steps (real data only, each gated by a real event)

Visible list below the headline: a VStack with spacing 14, padding 20, on `.background(Theme.veloTexto, in: shape).kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`.

Each row is an HStack:
- Icon, 22 pt:
  - done: `checkmark.circle.fill`, white, `.contentTransition(.symbolEffect(.replace))`
  - active: `ProgressView().tint(.white)`
  - pending: `circle.dashed`, white at 0.6
- Title: `.kithTexto(17, .semibold)`, white. Pending titles stay white at full opacity, because the glass tint carries the hierarchy and no text is dimmed below contrast.
- Detail line, active and done rows only: `.kithTexto(15, .semibold)`, white at 0.85, `lineLimit(1)`.
- Rows enter with `entradaSuave(visible, orden: i)`, which already exists.
- Accessibility: `.accessibilityElement(children: .combine)` with `.accessibilityValue(hecho ? "hecho" : activo ? "en curso" : "pendiente")`.

| # | Title (copy) | Real detail | Done when | Min. time (skippable) |
|---|---|---|---|---|
| 1 | **Leyendo tu carta** | `"\(modelo.rolLimpio) · \(modelo.ciudadLimpia)"` | `/api/perfil` returns | 1.0 s |
| 2 | If `r.usuario.novaImportado`: **Mirando tu perfil en Nova**. Otherwise: **Entendiendo qué buscas** | Nova: `"\(puesto) · \(empresa)"` (skip empty parts). Otherwise: `modelo.resumenBusca` | timer only; the data is already present | 0.9 s |
| 3 | **Buscando en \(r.usuario.comunidades.first ?? "tu comunidad")** | Inline `OdometroView(valor:, digitos:, size: 22, color: .white)` + " personas" counting up to `r.candidatos` with `timingCurve(0.2,0.7,0.2,1, duration: 1.2)` and `PatronAnillos.shared.contar(duracion: 1.2)`. If `candidatos == 0`: "Ampliando la búsqueda" with no odometer. | count finished | 1.2 s |
| 4 | **Eligiendo a una persona para ti** | After 8 s: "Claude lee los perfiles uno a uno…". After 18 s: "Casi está." | `propuestas` returns, or the 25 s cap | 0.6 s |

- **Durations shrink toward the end** (1.0 → 0.9 → 1.2 → 0.6). The count is the only longer beat, because it carries information.
- **Pill progress bar:** `progresoIsla` = 0.25 / 0.5 / 0.75 / 1.0 as each step completes, with `spring(duration: 0.45, bounce: 0)`.
- **Pill text** = the short title of the active step: "Leyendo tu carta", "Tu perfil en Nova", "Tu comunidad: 214", "Eligiendo…".
- **`prisa = true`** (tap) sets every *minimum* to 0.15 s. Real waits are never shortened.
- **VoiceOver on:** ignore `prisa`, use a 1.5 s minimum per step, and post `AccessibilityNotification.Announcement("\(titulo). \(detalle)").post()` when each step starts.
- **Prefetch.** Start the `propuestas` request **as soon as `perfil` returns**, at the start of step 2, in a `Task` that runs alongside steps 2–3. Do not wait for step 4. This hides most of the 13 s engine time behind the steps the user is watching.
- **Haptics:** one `Haptics.paso(i)` for each check of steps 1–3 (intensity rising 0.35 / 0.55 / 0.75). Step 4 has no check haptic: the final `.success` stands for it.

**Implementing the `propuestas` call (fixes the demo-breaking bug without touching APIClient):**

```swift
private func pedirSemana() async -> PropuestasSemana? {
    var largo = app.service
    if var api = largo as? APIClient { api.timeout = 30; largo = api }
    let s = largo
    return await withTaskGroup(of: PropuestasSemana?.self) { g in
        g.addTask { try? await s.propuestas() }
        g.addTask { try? await Task.sleep(for: .seconds(25)); return nil }
        let r = await g.next() ?? nil; g.cancelAll(); return r
    }
}
```

Never call `app.intentar` here, and **never set `app.sinServidor`** anywhere in EnvioView.

### 2.6 The end and the hand-off ("Hay alguien.")

**If `semana` has proposals:**
- The headline changes to **"Hay alguien."** (kithDisplay 34 heavy).
- Subtitle: **"Tu café de esta semana está listo."** (`.kithTexto(19, .semibold)`, white).
- **`.success`** fires.
- The pill closes back to 126×37 with `spring(duration: 0.35, bounce: 0.2)`.
- At +0.2 s a small sealed envelope (`SobreView(ancho: 72, abre: 0)`) **drops out of the island**: from `isla.centro` with scale 0.3 to the centre of the gap with scale 1, `spring(duration: 0.6, bounce: 0.25)`. `Haptics.golpeMedio` fires when it lands. This is the reverse of the send: "the letter went out through the island and your coffee comes back through it."
- At +0.9 s: `app.semanaInicial = semana; app.paso = .listo`.

**If `nadieEncaja`, no proposals, or the 25 s cap was hit:**
- Headline: **"Seguimos buscando."**
- Subtitle: **"Te escribimos en cuanto haya alguien que encaje."**
- `Haptics.golpeMedio` fires. No `.success`.
- Step 4 is marked with `clock` instead of a check.
- After 1.6 s, `app.paso = .listo` anyway. The flow never ends on an error.

Before handing off, call `modelo.olvidarBorrador()` and set `app.usuario = r.usuario` (already done today after `perfil`; keep it).

### 2.7 `perfil` errors (no white card, no `sinServidor`)

- **`KithError.servidor(texto)` matching a step:** go back to that step, as today (`modelo.paso(paraError:)` then `volverA`).
- **Any other error:**
  1. Retry once silently after 600 ms.
  2. If it fails again, `fase = .error`. The envelope stays sealed in the gap and the pill closes.
  3. Card: `VStack` with padding 20 on `Theme.veloTexto` + `kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))`, in the bottom slot of the VStack (not `.position`).
  4. Copy: **"Tu carta no ha podido salir."** (`.kithTexto(19, .bold)`, white) and **"Revisa la conexión y la mandamos otra vez."** (`.kithTexto(15, .semibold)`, white).
  5. Buttons: `Button("Enviar otra vez")` with `SoftPressStyle(base: .kithPrimarySobreClaro)`, then `Button("Volver a mis respuestas")` in `.kith(.subheadline, .semibold)`, white, `minHeight: Theme.minTouch`.
  6. Haptic: `.warning`, never `.error`.
- **"Enviar otra vez":** reset state, `intento += 1`, and start straight at the **flight** (t = 1.75). Do not repeat the fold.

### 2.8 Reduce Motion

- No fold, no flight, no odometer roll, no pill expansion animation.
- The sequence becomes crossfades of 0.2 s with the **same delays and the same haptics**:
  - the letter disappears and the sealed envelope appears (`Haptics.sello`)
  - "Enviada." (`.success`)
  - the steps (`paso(i)`; the odometer value is set directly)
  - "Hay alguien." (`.success`)
- The pill is shown already expanded, with only a fade.
- `.symbolEffect` is skipped automatically by the system.

---

## 3. `IslaDinamica` helper (new file, shared with WelcomeView)

```swift
/// The hardware island, or a fake one where there isn't one. Measured from the window: banners that add a safe-area inset do not move it.
struct IslaDinamica {
    enum Tipo { case isla, notch, ninguna }
    let tipo: Tipo
    let rect: CGRect   // where the pill is drawn (always valid)
    var centro: CGPoint { CGPoint(x: rect.midX, y: rect.midY) }
    var bajo: CGFloat { rect.maxY }

    @MainActor static func actual() -> IslaDinamica {
        let w = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first(where: \.isKeyWindow)
        let arriba = w?.safeAreaInsets.top ?? 59, ancho = w?.bounds.width ?? 393
        return medir(arriba: arriba, ancho: ancho)
    }
    static func medir(arriba: CGFloat, ancho: CGFloat) -> IslaDinamica {
        switch arriba {
        case 51...:  // 59 (14 Pro–16), 62 (16 Pro/Pro Max)
            return .init(tipo: .isla, rect: CGRect(x: (ancho-126)/2, y: arriba - 48, width: 126, height: 37))
        case 40..<51: // notch (44, 47, 48, 50)
            return .init(tipo: .notch, rect: CGRect(x: (ancho-126)/2, y: arriba + 6, width: 126, height: 37))
        default:      // SE (20)
            return .init(tipo: .ninguna, rect: CGRect(x: (ancho-126)/2, y: arriba + 8, width: 126, height: 37))
        }
    }
}
```

- `medir` is pure, so it is easy to test (see §7).
- **Pill ink:**
  - With `.isla`: `Theme.isla` (black). It merges with the hardware island, which is the effect the founder loves.
  - With `.notch` / `.ninguna`: `Theme.noche.opacity(0.9)` with a 0.5 pt white stroke at 0.15, shown as a floating pill below the status bar, never overlapping the notch or the clock.
- **At rest:**
  - With `.isla`: the 126×37 capsule is drawn exactly over the hardware, so it is invisible.
  - Without an island: nothing is drawn until contact (`opacity 0 → 1` together with the opening).

---

## 4. Moments of delight (what has to feel great)

1. **Suction:** the envelope stretches and is "swallowed" by the island. The island bounces as it opens (bounce 0.3), with a medium impact at the exact frame of contact, not at the start of the animation.
2. **"Enviada." with a bouncing check** inside the island: the single onboarding `.success`.
3. **Labour illusion that is true:** four lines that name *your* role, *your* Nova job, *your* community and *its* real count of people. The haptics rise in intensity with each check. The progress bar inside the island fills in step with them.
4. **Your coffee comes back through the island:** the sealed envelope drops out of it and lands with weight, then you are on Hoy with no spinner (`semanaInicial`).

## 5. What to remove

- `cartaGrande` (the night box inside the white frame) and the vertical squash of the text.
- The three-line `cuenta` block ("Kith está buscando entre / N / personas.") and "Preparando tu primer café" with `PosoView`.
- `islaLatido` (the endless pulse that carried no information).
- The white error card, `app.sinServidor = true`, and `app.intentar` for `propuestas`.
- The second `FondoKith(.bienvenida)` in EnvioView.
- The outdated header comment ("Poso lo sella"). Rewrite it for the new flow.
- `DatosFinalesView.swift` (the whole file).

## 6. Tokens (`Theme.Motion`, used by EnvioView)

```swift
enum Motion {
    static let pliegue = Animation.spring(duration: 0.3, bounce: 0)
    static let vuelo = Animation.spring(duration: 0.55, bounce: 0.08)
    static let islaAbre = Animation.spring(duration: 0.45, bounce: 0.3)
    static let islaCierra = Animation.spring(duration: 0.35, bounce: 0.2)
    static let entrega = Animation.spring(duration: 0.6, bounce: 0.25)
    static let paso = Animation.spring(duration: 0.4, bounce: 0)
    static let fundido = Animation.easeInOut(duration: 0.2)   // Reduce Motion
}
```

## 7. Acceptance checks

- [ ] `xcodebuild build` and **KithTests** pass. `AltaUITests` still reaches `tabBars.buttons["Hoy"]` within 40 s; the worst case is about 2.9 + 3.7 + 25 s cap ≈ 32 s.
- [ ] Optional unit test in `KithTests`:
  - `IslaDinamica.medir(arriba: 59, ancho: 393).tipo == .isla` and `rect.minY == 11`
  - `arriba 47` gives `.notch`
  - `arriba 20` gives `.ninguna`
- [ ] No `Theme.noche` text on blue in EnvioView. All text is white, at 15 pt semibold or larger, and any text under 19 pt sits on `veloTexto` + glass.
- [ ] No `Color.white` card backgrounds remain; the only white surface is the letter paper. No hex colours in views.
- [ ] **16 Pro sim:** the envelope disappears *into* the island with no visible gap, and the pill opens from the island.
- [ ] **13 mini / 14 (notch) and SE 3rd gen:** the pill floats below the status bar and does not cover the clock or the notch; nothing overlaps at the largest Dynamic Type (AX1) on the SE.
- [ ] With a fast server, the time from signing to Hoy is ≤ 7 s; a tap anywhere shortens it to the real waits only.
- [ ] With the real engine (~13 s), step 4 shows "Claude lee los perfiles uno a uno…", and the app lands on Hoy **with the proposal already loaded**. No `SinServidorView` and no second spinner (once the Proposals lead adds the 3 lines).
- [ ] Server off: "Tu carta no ha podido salir." appears on glass; "Enviar otra vez" works once the server is back; no red, no alert.
- [ ] Haptics: exactly two `.success` (Enviada, Hay alguien) at least 3 s apart; none fires at the start of an animation; with `nadieEncaja`, only one.
- [ ] Reduce Motion: no movement, the same rhythm and the same haptics.
- [ ] VoiceOver: each step is announced, nothing advances in under 1.5 s, and the list reads "Leyendo tu carta, Product manager · Madrid, hecho".
- [ ] Brand: no "Nova" in the brand sense (only "tu perfil en Nova" as the data source, which is true); the drop and the seal are in one ink; only the Allo fonts (`kith*`) are used.

**Estimate:** about 2 h.
- EnvioView rewrite: 75 min.
- IslaDinamica + tokens + haptics: 15 min.
- Deleting DatosFinalesView + the build: 5 min.
- Simulator passes on 16 Pro, 13 mini and SE: 25 min.

---

## 

# Spec: "Esta semana": proposals and match

**Scope:** 5 files in `ios/Kith/Views/Proposals/` plus one new helper file. Read from `origin/main`.
**Budget:** about 2 h for one engineer. Work in priority order (P0 then P1 then P2). Every step leaves the app compiling.

## 0. What is wrong today (from reading the code)

- **`ProposalsView.swift:51`:** `.foregroundStyle(Theme.noche)` makes the header, the countdown, the "1 de 3" label and the final state dark navy on blue. These are the "black" bits the founder sees.
- **`ProposalCard.swift` `SobreCarta`:** this is the envelope the founder rejected.
  - Navy flap and pocket (`Theme.noche`).
  - A white letter with radius 14 inset 12 pt inside a radius-20 body. The radii are not concentric, which is why the borders look odd.
  - `.clipShape(Rectangle())` cuts the letter off hard.
  - A 92 pt white front plus a 64 pt `PosoView` seal cover the content.
  - An inner vertical `ScrollView`.
  - The letter is a white card on blue, against the brief.
- **Accept flow (`responder`) is broken as a peak.**
  - The card flies up (`offset -1000`) before the network answers. On `.aceptada` it springs back with a passive sentence, so the user sees the letter leave and then return.
  - `aceptadas += 1` fires a haptic before success is known.
  - On failure there is no haptic and no VoiceOver feedback.
- **Swipe-up-to-accept** is a `simultaneousGesture` on a card that contains a vertical `ScrollView`. Scrolling to read the card can accept a coffee by accident, and the gesture is undiscoverable.
- **Loading:** if the load fails, `semana` stays `nil` and `CargandoSobre` spins forever. It also shows the old envelope.
- **`MatchView`:**
  - `.sensoryFeedback(.success, trigger: juntos)` fires at `onAppear`, not when the cups meet 1.7 s later.
  - The text is navy on blue.
  - The layout jumps when `quedada` loads (sizes go 104→76 and 36→30).
  - "Ahora no" is unstyled navy.
- **Dark-theme leftovers:**
  - `EventoAvisoSheet` and `EventBanner` use `Theme.surface` and `textSecondary`.
  - `EventHeroCard` is solid `Theme.noche`.
  - `EventChip`, `AporteTexto` and `SelloEncontradoConNova` use ice backgrounds with navy text.
  - `PorQueSheet` uses `Theme.niebla` with navy text and a solid navy block.
- **"Encontrado con Nova" chip:** the brand is now a standalone SaaS with no "by Nova".

## 1. New helpers (the only file added outside the area)

Create **`ios/Kith/Theme/CristalAzul.swift`**. It is a new file so it does not conflict with other streams editing `Theme.swift` or `Haptics.swift`. XcodeGen picks it up because `sources: path: Kith`.

```swift
import SwiftUI

extension Theme {
    /// Content on the brand blue: white. Small text only in semibold or heavier (white on #1193FF ≈ 3.2:1).
    static let tinta = Color.white
    static let tintaSuave = Color.white.opacity(0.85)
    static let cristalTinte = noche.opacity(0.22)
    static let cristalBorde = Color.white.opacity(0.24)

    enum Motion {
        static let aterriza = Animation.spring(duration: 0.35, bounce: 0.2)   // ordinary moments, bounce ≤ 0.3
        static let linea = Animation.spring(duration: 0.5, bounce: 0.12)      // text stagger
        static let pico = Animation.spring(duration: 0.6, bounce: 0.45)       // mutual match only
        static let fundido = Animation.easeInOut(duration: 0.2)               // Reduce Motion
        static let escalon: Double = 0.08                                     // 80 ms between lines
        static let segundoLatido: Double = 0.28                               // beat 2 = 280 ms after beat 1
    }
}

extension Haptics {
    static let aterriza = SensoryFeedback.impact(weight: .light, intensity: 0.6)   // card lands, accept sent
    static let pico = SensoryFeedback.success                                      // ONLY the mutual match in this area
    static let aviso = SensoryFeedback.warning                                     // failure, never .error
}

/// Card on the blue: navy tint + system glass + white edge, one radius.
struct KithCristal<S: InsettableShape>: ViewModifier {
    let shape: S
    func body(content: Content) -> some View {
        content
            .background(Theme.cristalTinte, in: shape)
            .kithGlass(in: shape)
            .overlay(shape.strokeBorder(Theme.cristalBorde, lineWidth: 1))
    }
}
extension View {
    func kithCristal<S: InsettableShape>(in shape: S) -> some View { modifier(KithCristal(shape: shape)) }
}

/// Primary action on the blue: white capsule, azul700 ink (high contrast). Replaces kithPrimarySobreClaro (navy block) in this area.
struct BotonBlancoStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.kith(.headline))
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .foregroundStyle(Theme.azul700)
            .background(Color.white.opacity(isEnabled ? 1 : 0.5), in: .capsule)
            .shadow(color: Theme.noche.opacity(0.18), radius: 12, y: 6)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: configuration.isPressed)
            .sensoryFeedback(Haptics.pulsar, trigger: configuration.isPressed) { _, p in p }
            .contentShape(.capsule)
    }
}
extension ButtonStyle where Self == BotonBlancoStyle { static var kithBlanco: BotonBlancoStyle { .init() } }
```

Note: `kithGlass` already handles Reduce Transparency, giving a solid `surface2`. No hex colours appear in any view.

## 2. P0: `ProposalCard.swift`, the new letter (about 45 min)

### Remove

- `SobreCarta`, `SolapaAbierta`, `FrenteSobre`, `BordeV`.
- The inner `ScrollView`.
- `PosoView` on the card.
- `AporteTexto`.
- `ConTapado` (replaced by the gap row below).

### New layout

`ProposalCard` becomes a single glass sheet, `PropuestaHoja`. All text is white:

```
shape = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)   // one radius, 28
VStack(alignment: .leading, spacing: 16) {
  pistas        // row of glass chips: sector · distance · "Los dos en <comunidad>" (if present)
  cabecera      // role
  porque        // the hook
  aportes       // "Te aporta" (filled) + "Le aportas" (outline)
  hueco         // the curiosity gap: Cara · Nombre · Empresa → "Se desvela en el café"
}
.padding(22)
.frame(maxWidth: .infinity, alignment: .leading)
.kithCristal(in: shape)
.overlay(alignment: .topTrailing) { KithArtwork(mark: .drop).fill(.white.opacity(0.9)).frame(width: 18, height: 24).padding(20) }  // small single-ink mark, replaces the 64 pt seal
acciones  (below the sheet, outside it)
```

### Each element

- **`pistas`:** `ChipKith(texto:, icono:, estilo: .contorno)` (see §5).
  - Sector uses icon `AporteChip.icono(sector)`.
  - Distance uses `"mappin"`.
  - Community uses `"person.2.fill"` with the copy `"Los dos en \(c)"`, taking `propuesta.comunidad ?? otro.comunidad`.
  - Wrap in `ViewThatFits(in: .horizontal)`. The fallback drops the community chip.
- **Role:** `Text(otro.rol)`, `.kithDisplay(28, .heavy, relativeTo: .title)`, `.lineLimit(2)`, `.minimumScaleFactor(0.8)`. Under it, `otro.nivel` in `.kithTexto(15, .semibold)`, `Theme.tintaSuave`.
- **Hook (`porque`):**
  - Label row: "Os juntamos porque" in `.kithTexto(14, .bold)`, `Theme.tintaSuave`.
  - Trailing on the same row, a glass-capsule button: "Ver el porqué" plus `chevron.right`. Use `.kithTexto(15, .semibold)` white, `minHeight: Theme.minTouch`, `.buttonStyle(.softPlain)`. Keep `.accessibilityIdentifier("porque")` and delete the `.padding(.vertical, -10)` hack.
  - Then `porqueParaTi` in `.kithDisplay(21, .bold, relativeTo: .title3)` white, `.lineLimit(3)`.
- **`aportes`:**
  - "Te aporta" uses `teAporta.prefix(3)` with chip style `.relleno`.
  - "Le aportas" uses `leAportas.prefix(2)` with chip style `.contorno`.
  - Labels in `.kithTexto(14, .bold)`, `tintaSuave`.
  - Keep the existing `ViewThatFits` plus horizontal scroll with a fade mask.
  - Show "Le aportas" only if it is non-empty. This is the reciprocity hook.
- **`hueco`:**
  - An HStack of 3 glass capsules, height 32, horizontal padding 12. Each has a white icon and a frosted bar instead of text:
    - `person.crop.circle` with "Cara"
    - `textformat` with "Nombre"
    - `building.2` with "Empresa"
  - Each capsule is `Image` + `Capsule().fill(.white.opacity(0.35)).frame(width: 34, height: 8)`.
  - Caption below: "Se desvela en el café" in `.kithTexto(14, .bold)` white.
  - VoiceOver: one element, label "A ciegas. Su nombre, su cara y su empresa se desvelan cuando os veáis."
  - Delete `ConTapado` from the card. `BarraTapada` stays in Components, untouched.
- **Demo chip:** `SelloVerificado()` replaces `SelloEncontradoConNova`. Shown when `demo && origen == "nova"`, placed after the `pistas` row (see §5).
- **Fit:** the card fits without scrolling at default sizes. For accessibility Dynamic Type, wrap the sheet as `ViewThatFits(in: .vertical) { hoja; ScrollView { hoja }.scrollIndicators(.hidden) }`. This is safe now that the swipe gesture is gone (§3).

### `acciones` (outside the sheet), state `.pendiente`

- HStack with spacing 12:
  - **Pass:** a 56×56 `Circle` with `.kithCristal(in: Circle())` and a white `xmark` in `.kith(.title3, .bold)`. Use `.buttonStyle(.softPlain)` and `.accessibilityLabel("Pasar")`.
  - **Accept:** `Label("Quedamos", systemImage: "cup.and.saucer.fill")` with `.buttonStyle(.kithBlanco)` and `.frame(height: 56)`. Keep `.accessibilityIdentifier("aceptar")`.
  - The cup icon gets `.symbolEffect(.bounce, value: busy)`.
  - While busy, show `ProgressView().tint(Theme.azul700)`.
- Under the buttons: "1 h · esta semana · cerca de los dos" in `.kithTexto(14, .semibold)`, `tintaSuave`. This shows the cost before the yes (B=MAP).

### `acciones`, state `.aceptada`

- A glass capsule, `.kithCristal(in: Capsule())`, minHeight 56, containing:
  - `LiveDot()`
  - `Label("Has dicho que sí · esperando su sí", systemImage: "checkmark.seal.fill")` in `.kithTexto(16, .semibold)` white
- The seal icon gets `.symbolEffect(.bounce, value: propuesta.estado)`.
- `.transition(.scale(0.9).combined(with: .opacity))`.

### First-reveal choreography (two beats, first time only)

- **Inputs:** add `var primeraVez: Bool` and `var orden: Int` to the card.
- **State:** `@State private var etapa = 0`. Stages: 0 = hidden, 1 = sheet, 2 = role, 3 = hook, 4 = all.
- **Beat 1 (t=0):** the sheet goes from opacity 0 → 1 and scale 0.96 → 1 with `Theme.Motion.aterriza`, plus `.sensoryFeedback(Haptics.aterriza, trigger: etapa) { _, n in n == 1 }`.
- **Beat 2 (t = 280 ms):** each of these appears 80 ms after the previous one, with opacity, `offset y 8 → 0` and `Theme.Motion.linea`:
  1. pistas + role
  2. hook
  3. aportes
  4. hueco + actions

  No `.success` here; that is reserved for the match.
- **Second and third cards of the week** (`orden > 0`): beat 1 lasts 0.2 s.
- **Skip:** a tap on the card during the sequence sets `etapa = 4` inside `withTransaction(Transaction(animation: nil))`. Use `.simultaneousGesture(TapGesture())`, active only while `etapa < 4`.
- **Return visits** (`!primeraVez`): `etapa = 4` with `.opacity` and `.easeOut(0.25)`.
- **Reduce Motion:** `etapa` goes 0 → 4 with `Theme.Motion.fundido`, keeping the same haptic.
- **VoiceOver running** (`@Environment(\.accessibilityVoiceOverEnabled)`): `etapa = 4` immediately, and post `AccessibilityNotification.Announcement("Nueva propuesta: \(rol). \(porqueParaTi)")` once.
- **Implementation:** run `.task { … }` with `Task.sleep` between stages. Gate each stage with `.opacity(etapa >= n ? 1 : 0)`. Content stays in the hierarchy, so VoiceOver is unaffected because it is already at 4.

## 3. P0: `ProposalsView.swift`, the week deck (about 40 min)

1. **Ink:** `.foregroundStyle(Theme.noche)` → `.foregroundStyle(Theme.tinta)`.
2. **Header:**
   - "Esta semana" in `.kithDisplay(36, .heavy, relativeTo: .largeTitle)`.
   - Subline: `Tirada.textoCuentaAtras()` in `.kithTexto(15, .semibold)`, `Theme.tintaSuave`.
   - When there is a deck, add a leading count: `"\(baraja.count) personas para ti · "`. Use "1 persona" for the singular.
3. **Order by fit:**
   ```swift
   baraja = filtered.enumerated()
       .sorted { ($0.element.encajeMutuo ?? 0, -$0.offset) > ($1.element.encajeMutuo ?? 0, -$1.offset) }
       .map(\.element)
   ```
   This puts the best fit first and is stable. Hard cap with `.prefix(3)`.
4. **Deck that peeks (premium, finite):**
   - `LazyHStack(spacing: 12)`.
   - Each card: `.containerRelativeFrame(.horizontal)` plus `.contentMargins(.horizontal, 28, for: .scrollContent)` on the ScrollView. Remove the per-card `.padding(.horizontal, Theme.margin)`.
   - `.scrollTargetBehavior(.viewAligned)`, keeping `.scrollTargetLayout()`.
   - `.scrollTransition { c, f in c.scaleEffect(f.isIdentity ? 1 : 0.93).opacity(f.isIdentity ? 1 : 0.6).rotationEffect(.degrees(reduceMotion ? 0 : f.value * 2)) }`.
   - Keep `.scrollClipDisabled()`.
5. **Page indicator:** replace the "1 de 3" text with:
   ```swift
   HStack(spacing: 6) {
       ForEach(baraja) { p in
           Capsule()
               .fill(.white.opacity(p.id == pagina ? 1 : 0.4))
               .frame(width: p.id == pagina ? 22 : 7, height: 7)
               .overlay {
                   if p.estado == .aceptada {
                       Image(systemName: "checkmark").font(.system(size: 0)).hidden()
                   }
               }
       }
   }
   ```
   - Accepted dots: drop the overlay above and fill white at full opacity with width 7.
   - `.animation(.snappy, value: pagina)`.
   - `.accessibilityElement()` with `.accessibilityValue("\(i+1) de \(n)")` and label "Propuesta".
   - Add `.sensoryFeedback(Haptics.elegir, trigger: pagina)`.
6. **Remove the swipe-up gesture.** Delete `deslizarArriba`, `arrastre` and `dy`. On each card add:
   - `.accessibilityAction(named: "Quedamos") { Task { await responder(p, acepta: true) } }`
   - `.accessibilityAction(named: "Pasar") { … false }`

   This is the safest choice for the live demo.
7. **New accept sequence (`responder`):** no fly-out, no teleport.
   - **On tap:** set `busy = p.id`. The card gets `.scaleEffect(busy == p.id ? 0.98 : 1)` with `Theme.Motion.aterriza`. Remove `salida` for accept.
   - **Success, `.aceptada`:**
     - Update the model inside `withAnimation(Theme.Motion.aterriza)` so the card's actions morph into the "esperando su sí" pill.
     - Increment `aceptadas += 1` after the await. The haptic is `.sensoryFeedback(Haptics.aterriza, trigger: aceptadas)`, which replaces the medium impact on line 75.
     - Show a seal overlay on the card's top corner: `KithArtwork(mark: .symbol).fill(.white)`, 44 pt, inside a 64 pt `.kithCristal(in: Circle())`. Animate scale 1.4 → 1 and rotation −8° → 0 with `.spring(duration: 0.35, bounce: 0.3)`, plus `Haptics.sello` at landing (`trigger: selloId`).
     - Post `AccessibilityNotification.Announcement("Enviado. Si dice que sí, os avisamos.")`.
     - After 0.9 s, if another card is pending: `withAnimation(.snappy) { pagina = next pending id }`.
   - **Success, `.match`:** keep the current behaviour (`huboMatch = true`, `matchCon = nueva`). Do not fire `aterriza` here; `MatchView` owns the peak.
   - **Pass:** keep the downward exit, `salida = (id, false)`, scale 0.85 and opacity 0 with `.spring(duration: 0.35, bounce: 0)`, plus `.sensoryFeedback(Haptics.elegir, trigger: pasadas)`. No loss copy.
   - **Failure (`intentar` returns nil):**
     - `.sensoryFeedback(Haptics.aviso, trigger: fallos)`.
     - Shake: `.keyframeAnimator(initialValue: 0, trigger: fallos)`, offset x `0, -8, 8, -5, 5, 0` over 0.35 s. Skip with Reduce Motion.
     - Reset `salida = nil`.
   - Keep the `DebugNav` hooks (`match`, `porque`, `aceptar`) working.
8. **Mark cards as seen:**
   - `@AppStorage("kith.semana.vistas") private var vistas = ""`, a comma-joined set of ids.
   - Pass `primeraVez: !vistasSet.contains(p.id)` and `orden: index` to the card.
   - In `onAppear` of each card, append the id after 1.6 s.
9. **Loading state:** delete the `CargandoSobre()` call (keep the type; Meetups uses it). Replace it with a private `BuscandoSemana` view:
   - Show only after a 0.4 s delay so it does not flash.
   - `KithArtwork(mark: .symbol).fill(.white)`, 72×76. Breathing scale 1 ↔ 1.04 with `.easeInOut(duration: 2).repeatForever`, static under Reduce Motion.
   - Below it, one line in `.kithTexto(17, .semibold)` white, rotating every 1.4 s with `.contentTransition(.opacity)`: "Mirando lo que buscas…" → "Cruzando con la red…" → "Eligiendo a quién conocer…".
   - Accessibility label: "Preparando tu semana".
10. **Error state:**
    - `@State private var fallo = false`. In `cargar()`: `if let s { semana = s; fallo = false } else if semana == nil { fallo = true }`.
    - View: `KithArtwork(.symbol)` white at 0.6, "No llegamos a Kith." in `.kithDisplay(22, .heavy)`, "Vuelve a intentarlo en un momento." in `.kithTexto(16, .semibold)`, and `Button("Reintentar")` with `.kithBlanco` and `maxWidth: 240`.
    - Add `.onChange(of: scenePhase) { if $1 == .active { Task { await cargar() } } }` so a match arriving in the background shows up.
    - No pull-to-refresh on proposals (no slot machine).
11. **Closed ending (`final`):**
    - `KithArtwork(mark: .symbol).fill(.white)`, 88 pt, entering with scale 0.8 → 1 via `Theme.Motion.aterriza` (or `.entradaKith(0.1)`).
    - **Title** (`.kithDisplay(28, .heavy)`):
      - With a match: "Café en marcha. Nos vemos allí."
      - Without: "Esta semana, hecho."
    - **Subtitle** (`.kithTexto(17, .semibold)`, `tintaSuave`):
      - `nadieEncaja`: "Esta semana nadie encaja del todo. Preferimos esperar a alguien bueno."
      - Otherwise: `"\(Tirada.textoCuentaAtras()). Mientras, lo bueno pasa en persona."`
    - **Week summary:** a row of dots, one per item in `semana?.propuestas`, 10 pt each:
      - `.match` / `.aceptada`: white filled.
      - `.pasada` / `.caducada`: `Circle().strokeBorder(.white.opacity(0.6), lineWidth: 1.5)`.
      - Accessibility label: "\(n) aceptadas de \(total)".
    - **CTA** (only with a match): "Ver mis quedadas" with `.kithBlanco`, maxWidth 260.
    - Remove `DosTazas` from this file.
12. **`EventBanner`:** move it to `TiradaComponents.swift` (see §5).

## 4. P0: `MatchView.swift`, the biggest peak in this area (about 25 min)

- **Copy and text, all white:**
  - Title "Es mutuo." in `.kithDisplay(40, .heavy, relativeTo: .largeTitle)`.
  - Role on its own line: `Text(otro.rol)` in `.kithDisplay(20, .bold)`.
  - Body in `.kithTexto(17, .semibold)`:
    - With `propuestaKith`: "También quiere ese café. Kith ya os ha buscado sitio."
    - Otherwise: "También quiere ese café. Elige sitio y hora."
  - Last line: "Al juntar los iPhone sabréis quién es." in `tintaSuave`.
  - **Fixed sizes:** no size switch on `propuestaKith`. Remove the 104/76 and 36/30 jumps; the fusion area is a fixed 140 pt.
- **Fusion (replaces `DosTazas`):** a private `Fusion` view.
  - Two `KithArtwork(mark: .drop)` filled white, 56×72, start at x = ±130.
  - Draw them inside a `Canvas` metaball:
    ```swift
    ctx.addFilter(.alphaThreshold(min: 0.5, color: .white))
    ctx.addFilter(.blur(radius: 10))
    ctx.drawLayer { … }
    ```
    using `symbols`. Fallback if time runs short: plain offset, no Canvas.
  - Animate `juntos` with `.spring(duration: 0.6, bounce: 0.3)`.
  - **At contact (t = 0.52 s):** set `choque += 1`. The fused shape crossfades into `KithArtwork(mark: .symbol).fill(.white)` at 96 pt with `Theme.Motion.pico` (scale 1.15 → 1, bounce 0.45, reserved for this moment).
  - **Ripple:** 2 white `Circle().stroke(lineWidth: 2)`, scale 0.6 → 2.2, opacity 0.8 → 0, 0.9 s easeOut, the second 0.15 s later.
  - **Burst:** 10 white circles, 6–14 pt, opacity 0.5–0.9, rising 120–200 pt with ±40 drift, fading over 1.1 s. Use `TimelineView(.animation)` + `Canvas`, one-shot, no confetti colours.
- **Haptic:** remove `.sensoryFeedback(.success, trigger: juntos)`. Use `.sensoryFeedback(Haptics.pico, trigger: choque)`, which fires at contact. Nothing else within 1 s.
- **Timeline:** text appears at 0.65 s and CTAs at 0.85 s, both with `Theme.Motion.linea`.
- **Accessibility:** post `AccessibilityNotification.Announcement("Es mutuo. \(rol) también quiere ese café.")` at t=0.
- **Reduce Motion / VoiceOver:** final state at once with `fundido`, and `choque += 1` immediately so the haptic is kept.
- **Celebrate once:**
  - `@AppStorage("kith.celebrados") var celebrados = ""`, comma-joined proposal ids.
  - If the id is already present, render the final state with no choreography and no haptic. Otherwise play it and append the id.
- **CTAs:**
  - "Elegir sitio y hora" and "Ver la quedada" use `.kithBlanco`.
  - "Ahora no" → "Más tarde": `.kithTexto(17, .semibold)` white at 0.85, `.buttonStyle(.softPlain)`, `minHeight: Theme.minTouch`.
  - `PropuestaKithCard` lives in Meetups and is outside this area. Leave it, and tell the Meetups lead that it is still a white ticket with `.success` on `yoAcepto`, which should drop to `.impact(light)`.
- **`EventoAvisoSheet`:**
  - `.presentationBackground { FondoKith(fondo: .faro) }`.
  - All text white; secondary lines in `.kithTexto(16, .semibold)`, `tintaSuave`.
  - Pin inside a 76 pt `.kithCristal(in: Circle())` with `.font(.kith(.title, .semibold))`. This removes `.system(size: 32)`.
  - `LiveDot()` without `colorMultiply`.
  - Button "Ver quién hay" with `.kithBlanco`.

## 5. P1: `TiradaComponents.swift` and `Sellos.swift` (about 15 min)

- **`ChipKith`** (new):
  - API: `ChipKith(texto: String, icono: String? = nil, estilo: Estilo = .relleno)`, with `enum Estilo { case relleno, contorno }`.
  - Text in `.kithTexto(15, .semibold)` white, `.lineLimit(1)`, horizontal padding 12, `minHeight: 32`.
  - `.relleno`: `.kithCristal(in: Capsule())`.
  - `.contorno`: `Capsule().strokeBorder(.white.opacity(0.55), lineWidth: 1.2)` with no fill.
  - Optional leading SF Symbol in white.
- **`AporteChip`:** keep the type and `static func icono` (KithTests rely on it). Restyle the body to white on `.kithCristal(in: Capsule())`, or delegate to `ChipKith`.
- **`EventHeroCard`:**
  - `.kithCristal(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` replaces the solid navy.
  - The "Ver quién hay" button uses `.kithBlanco` with `minHeight 44`.
  - The attendees count stays `Theme.cielo`, readable on the navy-tinted glass.
- **`EventChip`:**
  - `Image(systemName: "mappin")` + name, white, in `.kithTexto(14, .semibold)`.
  - Distance in white at 0.8, semibold.
  - `.kithCristal(in: Capsule())`.
- **`EventBanner`:** moved here from ProposalsView. Use `.kithCristal(in: Capsule())`, white text, chevron at 0.8 white, and `Circle().fill(.white)` instead of the accent dot. Its call site in `EventView` keeps compiling (same type name, same module).
- **`SelloEncontradoConNova` → `SelloVerificado`:**
  - `Label("Perfil comprobado", systemImage: "checkmark.seal.fill")` in `.kithTexto(13, .bold)` white on `.kithCristal(in: Capsule())`, `minHeight 26`.
  - No "Nova" on the card.
- **`CitaVerificadaView`:**
  - `.kithCristal(in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))` instead of white.
  - Bar `.white.opacity(0.6)`.
  - Quote white `.kithTexto(16, .semibold)`.
  - Caption "Frase literal de su perfil" in `Theme.cielo`, `.kithTexto(14, .bold)`.

## 6. P1: `PorQueSheet` (in `ProposalCard.swift`, about 10 min)

- `.presentationBackground { FondoKith(fondo: .propuestas) }`, plus `.foregroundStyle(.white)` on the ScrollView.
- Headings in `.kithDisplay(17, .bold)` white. Body in `.kithTexto(16, .semibold)` white. Labels in `Theme.cielo`, `.kithTexto(14, .bold)`.
- Icebreaker block: `.kithCristal(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))` instead of `Theme.noche`.
- Demo-only footer, if judges need the Nova provenance: "Encaje calculado con la red de Nova Recruiter." in `.kithTexto(13, .semibold)`, `tintaSuave`. This is data provenance, not branding. **The founder must confirm this line before the demo**; if he says no, drop it.

## 7. P2 (only if time remains)

- **Undo for Pass:** a 4 s glass toast "Pasada · Deshacer" that delays `responder(acepta:false)` until it dismisses.
- **Rung 2 teaser on the card:** `«\(pregunta)»` blurred 6 pt, with the label "Para romper el hielo · se abre al aceptar".
- **"Esperando su sí" pill pulse:** opacity 0.6 ↔ 1, 1.6 s period (static with Reduce Motion).

## 8. Moments of delight (summary)

| Moment | Motion | Haptic |
|---|---|---|
| Card first arrives | Beat 1 scale 0.96→1 `spring(0.35, 0.2)`; beat 2 +280 ms, lines staggered 80 ms `spring(0.5, 0.12)` | `impact light 0.6` at beat 1 |
| Page change | Peek deck, `scrollTransition` scale 0.93 / opacity 0.6 | `.selection` |
| Quedamos (accepted) | Button bounce → glass seal drops 1.4→1, −8°→0, `spring(0.35, 0.3)`; pill morph; auto-next after 0.9 s | `impact light` on success, rigid `sello` at seal landing |
| Pass | Card drops, scale 0.85 and fades, `spring(0.35, 0)` | `.selection` |
| Failure | Shake ±8 pt over 0.35 s | `.warning` |
| Mutual match | Drops fuse (metaball) → symbol `spring(0.6, 0.45)`, ripple, 10 white bubbles | `.success` at contact, once per id |
| Week done | Symbol scale-in, summary dots | none |

## 9. Remove (checklist)

- `SobreCarta`, `SolapaAbierta`, `FrenteSobre`, `BordeV`, `AporteTexto`.
- The card `ScrollView`.
- `PosoView` and `ConTapado` on the card.
- The swipe-up gesture (`deslizarArriba`, `arrastre`).
- The fly-out on accept.
- `aceptadas += 1` before the await.
- The medium impact on `aceptadas`.
- The "1 de 3" text.
- `CargandoSobre` and `DosTazas` in ProposalsView and MatchView.
- `.success` on `juntos`.
- `.foregroundStyle(Theme.noche)` and every `Theme.noche`, `pizarra`, `hielo`, `surface`, `textSecondary` or `niebla` used as text or background in these 5 files. `Theme.noche` is allowed only through `cristalTinte`.
- `kithPrimarySobreClaro` in this area.
- `.system(size:)`.
- `SelloEncontradoConNova` and the "Encontrado con Nova" copy.

## 10. Acceptance checks

1. Build: `xcodegen` + `xcodebuild -scheme Kith build` succeeds. KithTests pass (`AporteChip.icono` is unchanged, and so is `Tirada`).
2. `grep -nE "Theme\.(noche|pizarra|hielo|niebla|surface|textSecondary)" ios/Kith/Views/Proposals/` returns no foreground or background uses.
3. `grep -n "Nova" ios/Kith/Views/Proposals/` returns at most the demo-only PorQueSheet footer.
4. `grep -n "kithPrimarySobreClaro\|SobreCarta\|DosTazas\|CargandoSobre" ios/Kith/Views/Proposals/` returns nothing.
5. Demo mode, Hoy tab:
   - The header and all text are white on the moving blue bubbles.
   - Card 1 is the best fit.
   - The next card peeks at the edge.
   - The page capsule animates and the device ticks on swipe.
   - Card content plays the two-beat entry once. After relaunch it appears with a plain fade.
6. **Quedamos:** the card does not leave. The seal drops and the pill reads "Has dicho que sí · esperando su sí". After about 0.9 s the deck moves to the next pending card. With the network off: shake plus warning haptic, and the card stays.
7. **Match** (`DebugNav.abrir = "match"`):
   - The drops fuse and the success haptic lands at contact, not at appear.
   - Nothing jumps when the quedada loads.
   - Reopening the same match shows the final state with no haptic.
   - "Más tarde" dismisses.
8. **Last answer:** "Esta semana, hecho." with summary dots and the countdown. No navy blocks.
9. **Accessibility:**
   - **Reduce Motion:** all crossfades, haptics kept.
   - **VoiceOver:** the card reads role, hook and the gap sentence. Rotor actions "Quedamos" / "Pasar" work. Match is announced. No auto-advance is lost.
   - **Dynamic Type AX3:** the card scrolls inside itself and nothing is clipped.
   - **Reduce Transparency:** glass becomes solid `surface2` and text stays white.
10. iPhone SE, 16 and 16 Pro Max: the card plus actions fit without overlapping the tab bar at the default text size.

## 11. Files touched

- **New:** `ios/Kith/Theme/CristalAzul.swift`. It holds the tokens `Theme.tinta`, `tintaSuave`, `cristalTinte`, `cristalBorde` and `Theme.Motion`; the haptics `Haptics.aterriza`, `pico`, `aviso`; the `kithCristal(in:)` modifier; and `BotonBlancoStyle` / `.kithBlanco`.
- **Edited:** `ios/Kith/Views/Proposals/ProposalsView.swift`, `ProposalCard.swift`, `MatchView.swift`, `TiradaComponents.swift`, `Sellos.swift`.
- **Not touched:**
  - `Theme.swift`, `Haptics.swift` and `ObjetosPantallas.swift`: `CargandoSobre`, `DosTazas` and `ConTapado` stay for other screens.
  - `PropuestaKith.swift`: hand-off note to the Meetups lead in §4.
  - `EventView.swift`: it still compiles because `EventBanner` keeps its name.

## 12. Order of work

1. Helpers file (10 min).
2. ProposalCard sheet, actions and chips (35 min).
3. ProposalsView ink, deck, accept and loading/error/final states (40 min).
4. MatchView (25 min).
5. TiradaComponents / Sellos (10 min).
6. PorQueSheet (10 min).
7. Checks (10 min).

Build after each step.
---

## 

# Spec: Welcome and onboarding questions (Kith iOS)

Area files: `ios/Kith/Views/Onboarding/{WelcomeView,AltaView,PasosAlta,AltaModel,ObjetosMarca}.swift`.
Outside the area, this spec only adds tokens and helpers to `ios/Kith/Theme/Theme.swift` (listed in §0). Everything was read from `origin/main` at bc5af7d.

**Test constraints (KithTests/AltaTests.swift, must still pass):**
- `pasos == [.rol, .busca, .ofrece, .regla, .carta]` and `.carta` remains the last case.
- `segmentosLlenos == 1` at the start.
- After `pedirNombre()`, `segmentosLlenos == AltaModel.segmentos`.
- The area step does not count: `segmentosLlenos` is 2 at index 2 and 3 at index 3.
- So keep `segmentos`, `segmentosLlenos`, `.carta` and `.nombre` exactly as they are. The new progress is a **new, additive** computed value.

**Contract with the EnvioView owner (not my file):**
- `ResumenCarta(modelo:compacta:)` keeps its signature.
- EnvioView should drop `.padding(10).background(Color.white, in: .rect(cornerRadius: 14))` in `cartaGrande`, because the letter now carries its own paper.
- EnvioView should use the same `IslaGeometria` helper instead of its hard-coded `islaY = max(8, arriba - 48)`.

Budget is about 2 h. P0 is required for the demo, P1 should ship, P2 only if time remains.

---

## 0. Tokens and helpers to add in `Theme/Theme.swift` (P0, 10 min)

```swift
// Sobre azul
static let veloSobreAzul = noche.opacity(0.24)   // chip/campo en reposo: blanco sube a ~4.5:1
static let veloSobreAzulFoco = noche.opacity(0.34)
static let filoSobreAzul = Color.white.opacity(0.55)
static let isla = Color.black                     // negro de hardware de la Dynamic Island
static let papelRadio: CGFloat = 22               // la carta (papel único)

enum Motion {
    static let paso = Animation.spring(duration: 0.45, bounce: 0.15)      // entre preguntas
    static let barra = Animation.spring(duration: 0.5, bounce: 0.2)       // relleno de progreso
    static let posar = Animation.spring(duration: 0.7, bounce: 0.18)      // sobre que aterriza
    static let isla = Animation.spring(duration: 0.45, bounce: 0.3)       // isla que se abre/cierra
    static let fundido = Animation.easeInOut(duration: 0.2)               // Reduce Motion
    static let autoUnico: Int = 400       // ms, chip de elección única
    static let autoMultiple: Int = 1100   // ms, busca/ofrece
}

/// Dónde sale el sobre en cada iPhone. Se lee de la ventana, no de la vista (el aviso sin servidor no la mueve).
enum IslaGeometria: Equatable {
    case isla(CGRect)     // Dynamic Island: 126×37 a y = arriba − 48
    case muesca(CGFloat)  // notch: corte en y
    case ninguna          // SE, iPad: cae desde el borde

    static func actual(ancho: CGFloat) -> IslaGeometria {
        let arriba = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow?.safeAreaInsets.top ?? 0
        if arriba >= 51 { return .isla(CGRect(x: (ancho - 126) / 2, y: max(8, arriba - 48), width: 126, height: 37)) }
        if arriba >= 40 { return .muesca(arriba - 16) }   // ~30 pt en 13/14: el canto queda bajo la muesca
        return .ninguna
    }
    /// Línea de recorte: el borde del sobre siempre queda escondido bajo algo negro.
    var corte: CGFloat {
        switch self { case .isla(let r): r.midY; case .muesca(let y): y; case .ninguna: 0 }
    }
}
```

Haptics need no new tokens. Use the existing ones:
- `Haptics.elegir` (.selection) for chips and going back.
- `Haptics.golpeSuave` for moving forward and for each letter line.
- `Haptics.golpeMedio` for physical contact.
- `Haptics.sello` (rigid) only in EnvioView.
- `.success` only at send (EnvioView), never in this area.

---

## 1. WelcomeView.swift

### 1.1 Envelope out of the island with no gap, on every iPhone (P0, 35 min)

**Remove:**
- `islaY = max(8, arriba - 48)` and `islaAbajo = islaY + 37*1.3 + 2`.
- `scaleEffect(1.3, anchor: .top)` on the island.
- `g.frame(in: .global)`.
- The top `KithWordmark` (two logos, and it sits in the envelope's path).

**Geometry:**
- `let geo = IslaGeometria.actual(ancho: size.width)`.
- Put `.coordinateSpace(.named("bienvenida"))` on the root ZStack.
- In `fijarHueco` use `g.frame(in: .named("bienvenida"))`. This fixes the banner offset, so RootView's `safeAreaInset` no longer shifts the scene.

**Draw order in the ZStack (already correct):** `FondoKith`, then `contenido`, then `capaSobre`, then `islaViva`. The island is drawn over the cut, so the seam is always hidden under black.

**Island (`.isla` only):**
- `Capsule().fill(Theme.isla)` with `.frame(width: abierta ? 184 : 128, height: abierta ? 46 : 38)` (128×38 so it always covers the hardware island).
- Top-anchored at `r.minY - 0.5`, growing downward and sideways. This reads as the island opening, not a zoom.
- Animate with `Theme.Motion.isla`.

**Notch (`.muesca`):** draw no capsule. The hardware notch hides the seam. Envelope print width is 130 pt, narrower than the notch (about 160 pt or more).

**No island (`.ninguna`):**
- No capsule, `corte = 0`.
- The envelope starts at `desplaza = -(hueco.minY + alto)`, falls from above the screen and lands with `Theme.Motion.posar`.

**Mask:** `Rectangle().padding(.top, recorte ? geo.corte : 0)`.

**Start state:** `escala = 0.45` (anchor .top). Set `desplaza` so the envelope's top edge equals `geo.corte - alto*0.45`, which puts it fully hidden above the cut.

**Sequence** (rewrite `entrada()`, total ≤ 2.3 s, was about 4.4 s):

| t | What happens | Haptic |
|---|---|---|
| 0.15 s | `islaAbierta = true` (Motion.isla) | `Haptics.golpeSuave` |
| 0.40 s | `sobreVisible = true`. Print: `withAnimation(.easeOut(duration: 0.75)) { desplaza = geo.corte - hueco.minY }`. Top edge stays tucked under the island and no blue strip appears. Keep `PatronAnillos.shared.imprimir(duracion: 0.75)`. | — |
| 1.20 s | `recorte = false`. `withAnimation(Theme.Motion.posar) { desplaza = 0; escala = 1; inclinacion = -2 }` (see 4.1) | — |
| 1.35 s | `islaAbierta = false` | — |
| 1.75 s | Landing | `Haptics.golpeMedio` |
| 1.75 s | `withAnimation(.easeOut(duration: 0.45)) { detalle = 1 }` | — |
| 1.95 s | `aparecido = true`. Text and buttons stagger in through the existing `entradaSuave` | — |

- **Skip:** a tap anywhere on the scene during the sequence jumps to the final state. Use `withTransaction(Transaction(animation: nil))` to set every value to its end and set `aparecido = true`.
- **Reduce Motion:** keep the current path (crossfade 0.4 s, no island, no mask).
- **Keep:** the `#if DEBUG kithAutoDemo` hook.

### 1.2 Hand-off "Escribir mi carta" (P1, 10 min)

`abrirYContinuar`:
1. `Haptics.confirmarAhora()`.
2. `withAnimation(.spring(duration: 0.6, bounce: 0.2)) { abre = 1 }`. The letter rises out of the envelope; today it never comes out.
3. Wait 420 ms, then `Haptics.golpeMedio` (g2).
4. `withAnimation(.easeIn(duration: 0.25)) { escala = 0.92; sobreVisible = false }`.
5. Wait 260 ms, then `ir()`.

Total is about 0.7 s. Reduce Motion: call `ir()` immediately.

### 1.3 Copy, colour and contrast (P0, 10 min)

- Headline: `"No sabrás con quién. Sabrás por qué."`, `.kithDisplay(36, .heavy)`, `Color.white`, `.shadow(color: Theme.noche.opacity(0.18), radius: 12, y: 4)`.
- Body: `"Un café de una hora con alguien que puede ayudarte y a quien tú puedes ayudar."`, `.kithTexto(17, .semibold)`, `Color.white`.
- Primary button: `"Escribir mi carta"` with `.kithPrimarySobreClaro` (noche fill, unchanged).
- Remove the footnote `"4 preguntas, un toque cada una."` (not true: up to 6 screens).
- Replace it with a secondary text button **`"Ya tengo cuenta"`**:
  - `.font(.kith(.headline))` (17 semibold), white, `minHeight: Theme.minTouch`, `.buttonStyle(.softPlain)`.
  - `.entradaSuave(aparecido, orden: 4)`.

### 1.4 Existing account (P0, 20 min)

**A. Token already on the phone.** Add `.task` in WelcomeView:

```swift
if app.token != nil, !app.sinServidor {
    if app.usuario == nil { app.usuario = await app.intentar { try await $0.yo() } }
    if let u = app.usuario, !u.busca.isEmpty { cuentaLista = u }
}
```

If `cuentaLista != nil`:
- The primary button reads `"Seguir como \(primerNombre)"` and does `Haptics.confirmarAhora(); app.paso = .listo`.
- The link below becomes `"Empezar otra carta"`, which goes to `.alta` as today.
- Above the headline, show a small greeting `"Hola de nuevo."` in `.kithDisplay(22, .bold)`, white.

Silent failure: if `yo()` fails, show the normal welcome with no alert.

**B. "Ya tengo cuenta" with no token.** Open `.sheet` with `CuentaExistente` (private struct in WelcomeView.swift):
- Height `.presentationDetents([.height(300)])`, `.presentationBackground(Theme.azul)`, `FondoKith(fondo: .bienvenida)` behind.
- Title `"Bienvenido de vuelta."` (`kithDisplay(26, .heavy)`, white).
- Detail `"Entra con la misma cuenta de Apple."` (`kithTexto(17, .semibold)`, white).
- `SignInWithAppleButton(.signIn)` with `.signInWithAppleButtonStyle(.black)`, `.frame(height: Theme.buttonHeight)`, `.clipShape(.capsule)`.

On success:

```swift
let s = await app.intentar { try await $0.alta(appleUser: c.user, nombre: nombre, email: c.email, novaPerfil: nil, identityToken: token) }
app.guardarSesion(s); dismiss
app.paso = s.usuario.busca.isEmpty ? .alta : .listo
```

Cancelling returns silently. Any other error sets `app.errorMessage = "No hemos podido entrar. Prueba otra vez."`.

---

## 2. AltaView.swift

### 2.1 AltaRaiz: no infinite spinner; complete account goes in (P0, 10 min)

- Add `@State var cargado = false`.
- Run `.task { app.usuario = await app.intentar { try await $0.yo() }; if app.usuario?.busca.isEmpty == false { app.paso = .listo }; cargado = true }`.
- Branch: if `!cargado` show the loader, otherwise show `AltaView(tieneSesion: app.token != nil && app.usuario != nil, usuario: app.usuario)`. It never blocks.
- Loader on `FondoKith(.bienvenida)`:
  - `KithArtwork(mark: .symbol).fill(Color.white).frame(width: 56, height: 60)` breathing `scaleEffect(1 ↔ 1.06)`, `.easeInOut(duration: 0.9).repeatForever` (static under Reduce Motion).
  - Below it, `"Abriendo tu cuenta…"` in `.kithTexto(17, .semibold)`, white.
- Remove `ProgressView().tint(Theme.noche)`.

### 2.2 One tap per screen: the footer only when it is needed (P0, 20 min)

Show `pie` only when this is true:

```swift
var necesitaBoton: Bool {
  voiceOver
  || modelo.paso == .nombre
  || (modelo.paso == .rol && (otroRol || otraCiudad))          // expone vía @Binding o en AltaModel: var escribiendoLibre = false
  || ((modelo.paso == .busca || modelo.paso == .ofrece) && modelo.escribiendoLibre)
  || (modelo.paso == .area && modelo.escribiendoLibre)
}
```

To keep it simple:
- Move the `otroRol`, `otraCiudad`, `otraArea` and `otro` flags into a single `var escribiendoLibre = false` in AltaModel.
- Set it from the "Otro"/"Otra"/"+ Concretar" chips.
- Reset it in `avanzar()` and `retroceder()`.

On `.carta`, the footer is §3.3 (sign or auto-send).

Auto-advance through `pasarSolo`:
- Single choice (rol, area, regla): `Theme.Motion.autoUnico` (400 ms).
- busca/ofrece: `autoMultiple` (1100 ms), restarted on every tap.
- **Any keystroke cancels it.** Call `escribiendo()` from `onChange` of `buscaDetalle`, `ofreceDetalle`, `buscaOtro` and `rol`.
- Never auto-advance when `voiceOver` is on (this is already the case).

On busca/ofrece, replace the invisible timer with a **visible draining line**:
- 3 pt high `Capsule` white at 0.9 under the chips, width animating from 100% to 0% over `autoMultiple` ms (`.linear`).
- It restarts on each tap and is hidden when cancelled.
- Text beside it: `"Seguimos…"` `.kithDato(13, .bold)`, white.
- Reduce Motion: no line, keep the text.

Remove "Prefiero no decirlo" from the footer (it moves into the chips, §3.2).

Make the remaining text buttons legible: any secondary text button on blue uses `.font(.kith(.headline))` or the pill `.padding(.horizontal, 18).background(Theme.veloSobreAzul, in: .capsule)`.

`textoBoton` copy:

| Step | Text |
|---|---|
| rol | `"Seguir"` |
| busca | `"Esto busco"` |
| area | `"Seguir"` |
| ofrece | `"Esto aporto"` |
| regla | (no button) |
| carta | `"Enviar mi carta"` |
| nombre | `"Firmar y enviar"` |

### 2.3 Progress bar (P0, 15 min)

Replace `ProgresoFino` with `BarraAlta(progreso: Double, ultimo: Bool)`. This is one continuous bar, not segments.
- Track: `Capsule().fill(Theme.veloSobreAzul)` 6 pt high, full width.
- Fill: `Capsule().fill(Color.white)`, width `progreso`, with `.shadow(color: .white.opacity(0.7), radius: 6)` on the leading tip.
- Animation: `Theme.Motion.barra`.
- One-shot glow when a step completes: shadow radius 0→8→0 over 0.6 s `.easeOut`. Under Reduce Motion use `Theme.Motion.fundido` with no glow.
- When `ultimo` is true, show `"Último paso"` on the trailing side in `.kithDato(13, .bold)`, white. Show no other "Paso X de Y" text.
- Accessibility: one element, label `"Progreso"`, value `"Paso \(n) de \(AltaModel.segmentos)"`. Post `AccessibilityNotification.Announcement` on advance only when VoiceOver is on.
- Header: the chevron only takes space when `indice > 0`. Use `if modelo.indice > 0 { chevron }` so the bar is not off-centre with a ghost 44 pt slot. Animate it in with `.transition(.opacity.combined(with: .move(edge: .leading)))`.

The value comes from `AltaModel.progreso(parcial:)` (§5). The bar starts with the endowed first slice. Chip taps add a partial fill. The letter screen sits at 0.9 and **never shows 100% before sending**; EnvioView owns the 100%.

### 2.4 Swipe back that follows the finger (P1, 15 min)

Replace the `simultaneousGesture` with an **edge swipe**:
- `DragGesture(minimumDistance: 10)`, used only when `g.startLocation.x < 32`.
- Track with `@GestureState var arrastre: CGFloat`.
- Apply `.offset(x: max(0, arrastre) * 0.6)` and `.opacity(1 - min(0.25, arrastre / 600))` to the question content.
- Commit if `translation.width > 80 || predictedEndTranslation.width > 160`, then `moverse(adelante: false)` with `Haptics.elegir`.
- Otherwise snap back with `Theme.Motion.paso`.
- Going back keeps the answers (already the case), and the bar drains with the same spring.
- Remove the swipe-left-to-advance (it competed with chips; tapping is the advance).

### 2.5 Transition between steps (P1, 5 min)

In `MovimientoCarta`:
- Remove `rotation3DEffect` (the whole screen twists now that there is no card).
- Use offset ±40, `scaleEffect(fase == .reposo ? 1 : 0.97)` and opacity.
- Exit: `.easeIn(duration: 0.14)`. Entry: `Theme.Motion.paso`.
- Haptic: forward `Haptics.golpeSuave` (existing `toques`), back `Haptics.elegir`.

### 2.6 Bubbles visible down to the bottom edge (P1, 5 min)

- Remove `.background(LinearGradient(Theme.azul.opacity(0)→0.90))` from `pie`.
- On iOS 26: `.scrollEdgeEffectStyle(.soft, for: .bottom)` on the ScrollView.
- On older iOS: mask the scroll content with `LinearGradient(stops: [.black @0.88, .clear @1])`.

### 2.7 Apple button (P0, 5 min)

`firmaApple` becomes:

```swift
SignInWithAppleButton(.continue) { … }
  .signInWithAppleButtonStyle(.black)
  .frame(height: Theme.buttonHeight)
  .clipShape(.capsule)
```

- Remove the overlay capsule with `.system(size: 19)`. It used a font outside Theme and an Apple title that is not allowed.
- The word "firma" moves into the step title (§3.3).

Below it, `"Entrar con la demo"` as a velo pill (`Theme.veloSobreAzul`, 17 semibold, white, `minHeight: 44`).

### 2.8 Remove `TrasAbrirCarta` (P0, 2 min)

The buttons show at once when the letter is complete (§3.3).

---

## 3. PasosAlta.swift

### 3.1 Chips and fields with contrast on blue (P0, 10 min)

`ChipAlta`:
- Text `.kithTexto(17, .semibold)`.
- Background `elegido ? Color.white : Theme.veloSobreAzul`.
- Border `Theme.filoSobreAzul` at rest, none when selected.
- On iOS 26 add `.kithGlass(in: Capsule())` under the velo at rest so the bubbles show through.
- Keep the 1.08 jump, but change the spring to `.spring(duration: 0.3, bounce: 0.3)` (was 0.5; ordinary moments get bounce ≤ 0.3).
- When selected, prefix `Image(systemName: "checkmark")` 13 bold with `.transition(.scale.combined(with: .opacity))`. This shows selection without relying on colour.
- Keep `.isSelected`.

`TituloPaso` detail: `Color.white` with no opacity, `.kithTexto(17, .semibold)`.

`EtiquetaAlta`: `Color.white`, 14 bold.

`CampoAlta`:
- Fill `propio ? Theme.veloSobreAzulFoco : Theme.veloSobreAzul`.
- Border `Theme.filoSobreAzul` at rest, white 2 pt on focus.
- Placeholder white at 0.75.
- Shape `.rect(cornerRadius: 16, style: .continuous)`.
- Fix the doc comment (it said "sobre blanco").

### 3.2 Questions: chips only (P0, 15 min)

- **PasoRol:** detail `"Toca tu rol y seguimos."` (unchanged). The role chip auto-advances at 400 ms.
- **PasoOpciones:**
  - Detail for busca: `"Hasta 3. Seguimos solos."`. For ofrece: `"Hasta 3. Es lo que aportas en la mesa."`.
  - Hide `CampoAlta("¿En qué? (opcional)")` behind a final chip **`"+ Concretar"`**. Tapping it sets `escribiendoLibre = true`, cancels autoPaso, shows the field and focuses it.
  - If `buscaDetalle`/`ofreceDetalle` already has text, show the field open.
- **PasoArea:** no change in behaviour (400 ms).
- **PasoRegla:**
  - Title `"Si te escribe alguien que no conoces, ¿qué te gusta?"`, detail `"Toca una."`.
  - Add a **last chip `"Prefiero no decirlo"`**: `modelo.reglaElegidas = []; listo()`. Mark it `elegido` only if the user has chosen it in this visit (local `@State`).
  - `puedeSeguir` for `.regla` is already `true`.

### 3.3 `PasoCarta` becomes the letter written in front of you and sent (P0, 30 min)

**Delete:** `abre`, `latido`, `abriendo`, `golpeSello`, `golpeSale`, `abrir()`, `lineas`, the `Button` around `SobreView`, the repeatForever, and the copy `"Abre tu carta."` / `"Toca el sello."` / `"Abrir tu carta"`.

**New body:**
1. `TituloPaso(titulo: "Tu carta, lista.", detalle: tieneSesion ? "Sale ahora hacia quien puede ayudarte." : "Fírmala y sale hacia quien puede ayudarte.")`.
2. `ResumenCarta(modelo: modelo, escribiendo: true)` (see 3.4). Its lines appear one by one:
   - `@State var visibles = 0`. On `.task`, for i in 0..<filas: wait 160 ms, then `withAnimation(.spring(duration: 0.5, bounce: 0.12)) { visibles = i+1 }` and `Haptics.golpeSuave`. Every 160 ms, never closer than 150 ms.
   - The seal (`PosoView(size: 44)`) lands last: `scale 1.3→1`, `.spring(duration: 0.35, bounce: 0.3)`, `Haptics.golpeMedio`.
   - Total is about 0.9 s. A tap on the letter completes it instantly.
   - Reduce Motion or VoiceOver: everything at once (fade 0.2 s), plus one announcement `"Tu carta: \(resumen)"`.
3. Expose `onLista: () -> Void`, called after the seal lands.

**In AltaView, on `.carta`:**
- **With a session** (`app.token != nil`, app reopened): there is no button. `onLista` waits 500 ms, then `enviando = true`. The letter is sent directly with no confirmation. Cancel the wait if the user swipes back.
- **Without a session:** the footer appears **when `onLista` fires** (fade + offset 12→0, `Theme.Motion.paso`). It holds `firmaApple` and `"Entrar con la demo"`. The Apple tap is the only required tap: it is the signature.

### 3.4 `ResumenCarta`: one paper surface, on brand (P0, 15 min)

Keep the signature `ResumenCarta(modelo:compacta:)` and add `var escribiendo = false` and `var visibles = Int.max`.

**Remove:**
- `.background(Theme.noche, in: .rect(cornerRadius: 14))`.
- In PasoCarta, the outer `.padding(14).background(Color.white, in: .rect(cornerRadius: 24))`.

These were the double frame with radii that did not nest.

**Paper:**
- `.padding(compacta ? 16 : 22)`.
- `.background(Color.white, in: .rect(cornerRadius: Theme.papelRadio, style: .continuous))`.
- `.shadow(color: Theme.noche.opacity(0.18), radius: 24, y: 12)`.
- No stroke.

**Header (not compact):**
- `"Para: alguien que puede ayudarte"` in `.kithTexto(15, .semibold)`, `Theme.pizarra`.
- Then a 1 pt `Theme.lineaClara` hairline.

**Rows:**

| Label | Value |
|---|---|
| `"Soy"` | `"\(rol) en \(ciudad)"` |
| `"Busco"` | resumenBusca |
| `"Me piden consejo en"` | resumenOfrece |
| `"Si me escribe alguien"` | resumenRegla (if any) |

- Labels: `.kithDato(12, .semibold, relativeTo: .caption)`, `Theme.pizarra` (about 7:1 on white). Never `bruma` on white.
- Values: `.kithDisplay(compacta ? 16 : 19, .bold, relativeTo: .headline)`, `Theme.noche`.
- A `Theme.lineaClara` 1 pt hairline between rows.
- Each row `.opacity(i < visibles ? 1 : 0).offset(y: i < visibles ? 0 : 8)`.

**Seal (not compact):** `PosoView(size: 44)` in `.overlay(alignment: .bottomTrailing)` with `.rotationEffect(.degrees(-8))` and `.offset(x: -14, y: -14)`.

Accessibility: `.accessibilityElement(children: .combine)` (unchanged).

---

## 4. ObjetosMarca.swift

### 4.1 `SobreView` without the wedge at the seam (P0, 5 min)

- Add `var inclinacion: Double = -2`.
- Use `.rotationEffect(.degrees(inclinacion * (1 - abre)))`.
- Make it animatable: `AnimatablePair<AnimatablePair<Double, Double>, Double>` for (abre, detalle, inclinacion).
- In WelcomeView, start at `inclinacion = 0` while printing and animate to -2 when it lands (§1.1). The edge stays flat against the island, so no blue wedge.
- Inner letter: `.background(Color.white, in: .rect(cornerRadius: 12, style: .continuous))` (nests inside the envelope's 20).
- Front: `RoundedRectangle(cornerRadius: 20, style: .continuous)`.

### 4.2 One-ink logo (P0, 2 min)

- `PosoView`: `KithArtwork(mark: .symbol).fill(Theme.noche)` instead of the `accent→noche` gradient.
- This is used in RevealView, ProposalCard, MeetupComponents and ObjetosPantallas; all of them get one ink, as the brand asks.

### 4.3 Clean up (P2, 3 min)

- Delete `logoPunto`, `KithLogoForma`, `KithLogoPunto` and `KithLogoTaza` (no usages in `git grep`).
- Fix the `OdometroView` doc comment ("Martian Mono" → Allo via `kithDato`).

---

## 5. AltaModel.swift (P0, 10 min)

- **Delete** `var cartaAbierta` (only used by PasoCarta and AltaView).
- **Add** `var escribiendoLibre = false`. Reset it in `avanzar()`, `retroceder()` and `pedirNombre()`.
- **Add** the additive progress, without touching `segmentos` or `segmentosLlenos`:

```swift
/// Barra continua: arranca con un trozo regalado (ya has empezado), los chips suman medio paso
/// y la carta se queda en 0,9 ("Último paso"): el 100 % es el envío.
func progreso(parcial: Double = 0) -> Double {
    if paso == .carta || paso == .nombre { return 0.9 }
    let n = Double(Self.segmentos)
    let base = Double(segmentosLlenos - 1) / n + 0.06
    return min(0.85, base + min(parcial, 0.6) / n)
}
var esUltimoPaso: Bool { paso == .carta || paso == .nombre }
```

In AltaView, `parcial` is 0.55 after the first chip and 0.75 after the second (busca/ofrece), and 1 for single choice.

**Optional test** (add to AltaTests, P2):
- `progreso()` is in [0.06, 0.1) at the start.
- It equals 0.9 on `.carta`.
- It increases monotonically across `avanzar()`.

---

## 6. Moments of delight (summary)

1. **The island prints the envelope.** The black capsule opens downward and the envelope slides out from under it with no seam. It lands with a medium knock and tilts -2°. The whole thing takes under 2.3 s and a tap skips it.
2. **The letter comes out of the envelope** when you tap "Escribir mi carta", and the questions follow.
3. **One tap, one screen.** The chip fills white with a check (`.selection`) and the screen slides forward with a soft knock. On multi-select steps, a thin draining line shows that we move on by ourselves.
4. **A bar that never stands still.** Each chip adds a partial fill, each completed step glows, the letter step says "Último paso" at 90%, and the 100% belongs to the send.
5. **Your letter is written in front of you.** Your answers drop onto white paper one line at a time, each with a soft knock, and the seal lands last. The letter feels like yours (IKEA effect).
6. **No "open your letter".** With a session it goes out by itself; without one, the only tap is the Apple signature. EnvioView then takes it into the island.
7. **"Seguir como Lucía".** A returning user enters with one tap.

## 7. What gets removed

- The "Abre tu carta / Toca el sello" step: the pulsing seal, `cartaAbierta` and `TrasAbrirCarta`.
- The 14 pt white frame plus the noche box in the letter.
- `rotation3DEffect` between steps.
- The blue gradient band in the footer.
- The always-visible footer button, plus "Prefiero no decirlo" as a separate button.
- The always-visible "¿En qué?" field.
- The top wordmark on Welcome.
- The fake island on notch phones and on SE.
- The `.global` coordinate space.
- The `PosoView` gradient.
- The "Firmar con Apple" overlay with a system font.
- The bare `ProgressView`.
- The footnote "4 preguntas…".
- The dead logo shapes.

## 8. Acceptance checks

**Build and tests:**
- [ ] `xcodegen` + build with no warnings from these files.
- [ ] KithTests passes, AltaTests unchanged and green.

**Devices.** Simulators: iPhone 17 Pro (island), iPhone 16 Pro Max (island), iPhone 13 mini or 14 (notch), iPhone SE 3rd gen (none). On each:
- [ ] Island devices show zero blue pixels between island and envelope at every frame of the print. Check with a 0.25× slow-animations screen recording.
- [ ] Notch devices draw no black capsule, and the envelope comes out from under the notch.
- [ ] SE draws no capsule; the envelope falls from the top edge.
- [ ] With the no-server banner visible, the envelope and island do not move.

**Welcome:**
- [ ] Headline and body are white.
- [ ] There is no top wordmark.
- [ ] Buttons appear at about 2 s.
- [ ] A tap during the animation skips to the end.

**Returning account:**
- [ ] With a token and a `busca`, Welcome shows "Seguir como {nombre}" and one tap goes to tabs.
- [ ] "Ya tengo cuenta" → Apple → goes to tabs (account with busca) or to `.alta`.
- [ ] AltaRaiz never stays on the loader when `/api/yo` fails.

**Questions:**
- [ ] Minimum taps from Welcome to sent (demo, fixed role, 1 busca chip, 1 ofrece chip): Escribir, rol, busca, ofrece, regla, Apple = 6 taps with no footer buttons in between.
- [ ] No footer button shows on rol, area or regla unless "Otro" is in use.
- [ ] With VoiceOver, "Seguir" buttons show and nothing auto-advances.
- [ ] Typing in "Concretar" or "Otro" never moves the screen.
- [ ] The busca/ofrece draining line restarts on each tap.
- [ ] An edge swipe follows the finger, goes back past 80 pt, returns below that, and keeps the answers. A swipe that starts in the middle does nothing.
- [ ] The bar never shows 100% before sending, and shows "Último paso" on the letter.

**The letter:**
- [ ] One white sheet, continuous corners, no inner box, no white frame.
- [ ] Lines in turn about 160 ms apart, seal last.
- [ ] With a session it is sent without a tap.
- [ ] With Reduce Motion everything appears at once and the haptics stay.

**Contrast and brand:**
- [ ] No small text in white regular on the blue.
- [ ] Chips at rest on `veloSobreAzul`.
- [ ] No hex values in views.
- [ ] No "by Nova".
- [ ] Every logo is one ink (`PosoView` in noche).

**Demo safety:** the `kithAutoDemo` and `kithAltaIndice` (including 99 → envelope) DEBUG flags still work.

## 9. Suggested order (about 2 h)

1. §0 tokens (10 min).
2. §5 model (10 min).
3. §3.3 and §3.4 letter, plus §2.8 (45 min, the biggest visible win).
4. §2.2 and §3.2 one tap (35 min).
5. §1.1 and §4.1 island (40 min).
6. §2.3 bar (15 min).
7. §1.4 account (20 min).
8. §1.3, §3.1 and §2.7 contrast (20 min).
9. P1: §2.4, §2.5, §2.6, §1.2.
10. P2: §4.3.

If time runs short, cut P1/P2 first. Do not cut §3.3 or §1.1: those are what the founder asked for.

---

## 

```json
{
 "branch": "ui/shell",
 "pushed": true,
 "build_ok": true,
 "summary": "P0 and P1 of the shell spec are done and pushed to ui/shell as commit 2705358. No PR was opened. The app builds with no errors, and all 89 KithTests pass on a temporary iPhone 17 simulator (iOS 27 runtime), which I deleted afterwards.\n\nWhat changed:\n- **Theme:** new tokens for content on blue (`sobreAzul`, `sobreAzulSuave`, `cristalSobreAzul`, `cristalSobreAzulFuerte`, `lineaSobreAzul`, `veloNoche`, `tintaSobreAzul`, `cristalSolido`). The palette aliases no longer repeat hex values, and the old dark tokens carry \"solo sobre noche\" doc comments. Added `Theme.Movimiento` and `Animation.kith(_:reducir:)`. `sectionLabel` is now white bold.\n- **FondoKith:** blur is 5 pt, or 7 pt on the form background. Increase Contrast now darkens the blue instead of lightening it. When the app goes inactive the animation pauses instead of swapping to the still image.\n- **EntradaKith:** uses `@State` and the new entry spring.\n- **Buttons:** `PrimaryButtonStyle` has three variants: white (the default), night and blue.\n  - `.kithPrimary` is now a white capsule with night text, which fixes the 7 blue-on-blue buttons without touching their files.\n  - `.kithPrimarySobreClaro` looks the same as before. Added `.kithPrimarySobreNoche`, and `init(sobreClaro:)` still works.\n  - Every press gives one haptic, and buttons don't shrink under Reduce Motion.\n  - `SoftPressStyle` around a brand button no longer shrinks or vibrates a second time.\n- **Cards and glass:** `SecondaryButtonStyle` and `.kithCard` lost the navy fill and border. `kithGlass(in:tinte:)` gives plain glass on iOS 26, material with a thin white edge on 17–18, and solid azul700 under Reduce Transparency.\n- **Haptics:** added `pestaña`, `avanzar`, `aterriza`, `contacto`, `pico`, `aviso`, `PatronAnillos.envioIsla()` and `dosCorazones()`. A custom pattern that fails now plays a medium tap, not a success buzz.\n- **Components:**\n  - `Chip`: glass when not chosen; when chosen, white with blue text, a checkmark and the selected trait for VoiceOver.\n  - `Pill`: white bold on a dark veil.\n  - `KithWordmark`: one ink only, so the blue i can't come back.\n  - New `EstadoKith` for empty and finished states.\n- **App shell:**\n  - The root background is always blue, so no black frame between screens.\n  - The offline warning is a glass capsule floating at the bottom instead of a strip at the top, so the welcome screen layout doesn't move.\n  - `SinServidorView` sits on the blue background with new copy and a white button. The error alert now reads \"Vaya, no ha salido\".\n  - On iOS 18+ the tabs use the new Tab API, with Yo in its own bubble. On iOS 26 the bar shrinks when you scroll down and a \"Tu café\" bar sits above it and goes to Hoy. On iOS 26.1+ that bar is hidden on Hoy itself; on 26.0 it says \"Esta semana · Kith\" there. iOS 17 keeps the old four tabs on an azul700 bar.\n  - Tab changes give one selection tick, and the active tab is white.\n- **Clean-up:** the launch screen is now blue (one line in `project.yml`, regenerated). Deleted `KithCard.swift` and the unused logo assets (`KithOriginal`, `KithLogoClaro`, `KithLogoOscuro`, `KithInterfaz`); none had references.",
 "files_changed": [
  "ios/Kith/Theme/Theme.swift",
  "ios/Kith/Theme/Haptics.swift",
  "ios/Kith/Views/Components/Components.swift",
  "ios/Kith/App/KithApp.swift",
  "ios/Kith/Theme/KithCard.swift (deleted)",
  "ios/Kith/Assets.xcassets/KithOriginal.imageset (deleted)",
  "ios/Kith/Assets.xcassets/KithLogoClaro.imageset (deleted)",
  "ios/Kith/Assets.xcassets/KithLogoOscuro.imageset (deleted)",
  "ios/Kith/Assets.xcassets/KithInterfaz.imageset (deleted)",
  "ios/project.yml",
  "ios/Kith/Info.plist"
 ],
 "notes": "Places where I differed from the spec:\n- **Logo mark:** the \"Tu café\" bar and `EstadoKith` use `KithArtwork(mark: .symbol)` instead of `.drop`. The `.drop` shape is drawn inside the full wordmark frame, so at 14–28 pt it would be almost invisible.\n- **\"Tu café\" bar:** it has no haptic of its own. The tab change already gives one, and a second would double it.\n- **Secondary button edge:** no extra white edge below iOS 26, because `kithGlass` already draws one there.\n- **Server sheet:** it uses a white tint instead of azul700, because the app is forced into dark mode so the Form is dark, not light. It also hides the Form background so the blue shows through.\n- **No \"Ver la demo\" button:** the demo switch comes from the server, not something the app can turn on itself.\n- **Successful retry:** the haptic is a light tap fired directly, because the view disappears as soon as the server comes back.\n\nNot checked:\n- I only looked at the welcome screen: it is blue, there is no black frame, and the warning capsule doesn't move the layout.\n- The new tab bar is not seen yet, because getting to the tabs needs the full onboarding. Still open: whether Yo shows its own icon and title rather than a magnifier, and what VoiceOver says for it. If it shows a magnifier, switch to `Tab(value:role:) { } label: { Label(\"Yo\", image: \"KithYo\") }`, or drop the role.\n- The spec's acceptance check builds for iOS 17, 18 and 26 simulators; I only built for the generic simulator and ran tests on the iOS 27 runtime.\n- The simulator name iPhone 17 was busy with other runs, so I used a temporary simulator.\n\nI did not post on the Message Board. The board post written in the spec still needs posting. It covers the new tokens, haptics and the white `.kithPrimary`, the rule that every navigation screen sets its own blue background (sheets on the form background), and that AppModel's `sinRespuesta` case should not set `errorMessage`."
}
```