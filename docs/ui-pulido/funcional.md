# Resultados del workflow funcional

Salida en bruto de los agentes (investigación, auditorías y especificaciones). Parado por límite de uso; sirve de punto de partida.

---

## 

```json
{
 "principles": [
  {
   "name": "Doherty threshold: answer every touch in under 400 ms, locally",
   "source": "Doherty & Thadani, 'The Economic Value of Rapid Response Time', IBM Systems Journal 1982 (summary opened at lawsofux.com/doherty-threshold)",
   "rule_for_kith": "Every tappable thing in Kith (Aceptar/Pasar propuesta, Confirmar quedada, Ya he llegado, Presentar, Valorar) changes visually and fires a Haptics.* within 100 ms on the main actor, before any await. The network call never starts the feedback. CI check: no Button action whose first statement is `await model.intentar`. Set the local state and the haptic first, then call the server in a Task."
  },
  {
   "name": "Nielsen's 0.1 s / 1 s / 10 s limits",
   "source": "Jakob Nielsen, 'Response Times: The 3 Important Limits' (nngroup.com, from Usability Engineering 1993)",
   "rule_for_kith": "Under 100 ms: show the result itself, with no indicator. From 100 ms to 1 s: a subtle in-place state (button label goes to '…', glass pulse) and no spinner. From 1 to 10 s: an indicator that names the work ('Buscando a tu kith de la semana', 'Leyendo tu perfil de Nova'). Over 10 s: real stages plus a Cancelar. Today APIClient.timeout is 8 s and AppModel.intentar retries once after 600 ms, so a dead server blocks a button for about 16.6 s before the 'No hay conexión' alert. For user-initiated taps, lower that to about 3 s plus 1 retry, and switch to the DEMO cache and an offline queue instead of an alert."
  },
  {
   "name": "Optimistic UI with a quiet rollback",
   "source": "Simon Hearne, 'Optimistic UI Patterns for Improved Perceived Performance' (simonhearne.com/2021/optimistic-ui-patterns), on Twitter's like button and the Allbirds cart",
   "rule_for_kith": "Accepting a proposal, confirming a quedada, marking 'servido' on a connection and accepting a presentación all commit locally at once. The card animates into its new state (for example 'Aceptada · esperando a la otra persona'). Failed writes go into a persisted retry queue (a new Services/ColaPendiente.swift) that retries on reconnect and on scenePhase .active. The UI reverts only after N failures, with a soft fade and a single non-modal line ('No se pudo guardar, lo reintento'), never an alert. Never be optimistic about outcomes that depend on the other person: the mutual match and the reveal are only shown after the server confirms."
  },
  {
   "name": "Labor illusion: show the engine working when the result is valuable",
   "source": "Buell & Norton, 'The Labor Illusion: How Operational Transparency Increases Perceived Value', Management Science 57(9), 2011 (abstract; the experiments include online dating); Buell, Kim & Tsay 2017 follow-up. Laws of UX also notes that a deliberate delay can build trust.",
   "rule_for_kith": "The weekly proposal is Kith's moment of value. Even when DEMO cache answers in 20 ms, reveal it as a short (1.2 to 2 s) staged sequence of real steps taken from the engine output: 'Cruzando 1 200 perfiles de tu comunidad' → 'Nova encuentra 3 que te pueden ayudar' → 'Claude elige a quien tú también puedes ayudar'. Each step shows a real count or reason returned by server/agents (add an optional `pasos`/`razones` field to the propuesta in shared/api.md). Only for this high-value moment: never pad ordinary actions, and the user can skip it with a tap after the first time."
  },
  {
   "name": "Flow condition 1: a clear goal at every step",
   "source": "Csikszentmihalyi, Flow (1990) and Creativity (1996); Jenova Chen, 'Flow in Games (and Everything Else)', CACM 50(4), 2007 (full text read)",
   "rule_for_kith": "Every screen has exactly one primary action, written as a verb plus an object in Kith's tú voice ('Elige hora', 'Ve hacia Lucía', 'Toca su iPhone'). The home screen always answers 'what's my next step this week?' with a single card ordered by the state machine: onboarding → propuesta → quedada pendiente → día de la quedada → valorar → presentar. Never more than one filled accent (Theme.accent) button per screen."
  },
  {
   "name": "Flow condition 2: direct, immediate feedback in more than one sense",
   "source": "Chen 2007 (games 'deliver instantaneous, accessible sensory feedback'); gamedeveloper.com 'Cognitive Flow: The Psychology of Great Game Design' (search result)",
   "rule_for_kith": "Each state change pairs visual, haptic and (optionally) sound feedback with the same easing. Use a light impact for selection, success notification haptics for commitments (accept, confirm, tap with PeerLink), and a rising haptic ramp in the NearbyFinder as distance drops. The compass or proximity view updates at 10 Hz or faster (under 100 ms per frame of heading or distance) so it feels like direct manipulation rather than polling. Don't throttle NearbyFinder UI updates to the 500 ms polling cadence used in Encounter.swift; interpolate between samples."
  },
  {
   "name": "Flow condition 3: balance challenge and skill, embedding choices in the core activity",
   "source": "Chen 2007: too many choices overwhelm and break control and concentration; embed choices into the core activity",
   "rule_for_kith": "Onboarding asks at most 5 questions on 5 screens, each answered with 1 tap (chips) and free text optional, so it stays under 60 s. Prefill from Nova when available. Instead of 'pick a place from a list of 30', the quedada flow shows 2 or 3 places pre-ranked by the engine (midpoint, open at the free slot), so the choice is part of the flow and not a form. Advanced options sit behind 'Otra opción'."
  },
  {
   "name": "Flow condition 4: merge action and awareness, never leave the context",
   "source": "Csikszentmihalyi's components 'merging of action and awareness' and 'concentration on the task at hand' (listed in Chen 2007)",
   "rule_for_kith": "Any app switch (Google Maps, Apple Maps, Safari, Calendar app) breaks flow. Directions go in an in-app MapKit view (MKDirections walking route, styled with Theme.noche/accent overlays) in a new Views/Ruta/. Add to calendar uses EventKitUI's EKEventEditViewController inside a sheet, or EKEventStore write-only access, with the 'Añadido a tu calendario' confirmation shown in-app. Reminders are local notifications scheduled from the quedada. Links to profiles open in an in-app reader. Audit: zero `openURL`/`UIApplication.shared.open` calls with http or maps URLs."
  },
  {
   "name": "Sense of control: interruptible, reversible actions with no confirmation dialogs",
   "source": "Csikszentmihalyi's 'sense of control' (Chen 2007); Nielsen (2 to 10 s: give a clearly signposted way to interrupt)",
   "rule_for_kith": "Replace 'Are you sure?' alerts with undo. After Pasar or Cancelar quedada, show a glass toast 'Hecho · Deshacer' for 5 s and delay the server write until it closes (the optimistic queue handles this). Every wait over 2 s has Cancelar. This is an ethical guardrail too: the user can always back out, and nothing is hidden or shamed."
  },
  {
   "name": "Loss of the sense of time comes from continuity, not from an infinite feed",
   "source": "Chen 2007 (altered sense of time; we tolerate a temporary lack of stimulation 'assuming we are given hope that more is on the way')",
   "rule_for_kith": "Keep one coherent spatial model. Proposal → quedada → encuentro → red are one continuous object, using matchedGeometryEffect so the proposal card becomes the quedada card, then the reveal, then the contact in Tus kith. Don't use hard cuts or modal stacks. Between weekly proposals, fill the gap with honest anticipation: a countdown to next Monday's proposal and 'Mientras tanto' actions that have real value (presentar a alguien, repasar tu perfil). No endless feed: the weekly cadence is the product's promise and its ethical line."
  },
  {
   "name": "Progress indicators: stages, deceleration and front-loaded pauses",
   "source": "Harrison, Yeo & Hudson, 'Faster Progress Bars', CHI 2010 (backwards-moving, decelerating ribbing felt fastest); Harrison, Amento, Kuznetsov & Bell, 'Rethinking the Progress Bar', UIST 2007 (pauses are tolerated better early than late), as summarized by chrisharrison.net, figlab and OII",
   "rule_for_kith": "Where Kith shows progress (the engine computing, onboarding steps, Nova import), the bar fills quickly up to about 60 % and then moves steadily, with no stalls near the end. Put slow work (network, Claude) at the start of the visible sequence and finish with a fast flourish. The animated shimmer moves against the direction of progress. Never show a bar sitting at 99 %."
  },
  {
   "name": "Skeletons only where the layout is familiar",
   "source": "Viget 2017 skeleton test (via search; the page returned 429): skeletons tested worst for perceived duration in a new UI; UX Collective: left-to-right shimmer feels shorter than pulse (small sample). LinkedIn's claim favoring skeletons is unverified.",
   "rule_for_kith": "Don't put skeletons on first-run screens. Use them only on screens the user already knows (Tus kith list, Quedadas list), with a left-to-right shimmer, not a pulse. Better still: open every tab instantly from the last cached snapshot (persist the last /api/red, /api/quedadas and /api/propuestas responses on disk) and refresh in the background. This also makes the demo work offline and keeps the stale-while-revalidate behavior aligned with DEMO=1."
  },
  {
   "name": "Predict and prefetch the next step",
   "source": "Hearne 2021 (pre-emptive loading on touchstart or hover); Nielsen's 1 s limit for unbroken thought",
   "rule_for_kith": "When a proposal is accepted, prefetch the candidate places and slots for the quedada, and the MKDirections route once a place is fixed. On the day of the quedada, start Nearby and location warm-up when the app opens within 30 minutes of the time, not when the user taps 'Ya he llegado'. Warm the API (salud) on scenePhase .active. The next screen should always be ready before it's needed."
  },
  {
   "name": "Peak-end moments get the craft budget",
   "source": "Chen 2007 (Flow duration is what users value); Doherty (above 400 ms the experience stops feeling 'addicting'). Applied to Kith's two emotional peaks.",
   "rule_for_kith": "Spend the animation and haptic budget on two peaks. (1) The mutual match: both accepted, so the blind avatar reveals with a crystal shatter, plus a success haptic and a 'Os veis el jueves a las 9' line. (2) The PeerLink tap and reveal. Each lasts 1.5 to 2.5 s, can be skipped after the first time, and respects Reduce Motion (cross-fade plus haptic only). Everything else animates in 200 to 350 ms with spring(response: 0.3, dampingFraction: 0.8) so routine work never feels slow."
  },
  {
   "name": "Microcopy that keeps momentum",
   "source": "Nielsen (feedback should say what the system is doing); Csikszentmihalyi (clear goals, concentration)",
   "rule_for_kith": "Loading copy names the real work, in the present, with tú: 'Buscando tu mesa en Café Comercial', not 'Cargando…'. Success copy names what happens next: 'Hecho. Te avisamos cuando Lucía confirme'. Error copy is calm, blames no one and gives one action: 'Sin conexión. Lo guardo y lo envío solo'. Max 8 words per state line."
  },
  {
   "name": "Ethical boundary: flow, not compulsion",
   "source": "Csikszentmihalyi frames flow as optimal experience tied to well-being (positive psychology, per Chen 2007), not compulsion; Doherty's 'addicting' meant productive engagement",
   "rule_for_kith": "Measure flow by completed real-world outcomes (quedadas held, presentaciones accepted), not by time in the app. Fast, rewarding interactions are the 'addictive' quality the founder wants. Don't add fake latency to build suspense except for the labor-illusion reveal backed by real engine steps. Don't add artificial countdown scarcity, streaks that punish, or notifications without a real event."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Compare yourself with your past self, not with other people (Festinger's 'objective means first')",
   "source": "Festinger 1954, 'A theory of social comparison processes', Human Relations 7(2), hypotheses I-II (summarised from en.wikipedia.org/wiki/Social_comparison_theory). People only look to others when they have no objective way to judge themselves. Li et al. 2019 (fitness apps): users who compared upward were less likely to keep using the app.",
   "rule_for_kith": "Give every progress number an objective, self-referenced anchor so users never have a reason to look at other people's counts. In Tus kith, replace the bare '12 personas' with a personal timeline: 'Desde marzo: 12 cafés · 4 te sirvieron · 2 presentaciones que hiciste'. Never show other users' totals, ranks or percentiles ('top 10 %', 'más activo que…'). A new MiProgreso view (ios/Kith/Features/Progreso/) shows month-over-month bars for the user only, with copy like 'Este mes: 2 cafés más que en octubre'."
  },
  {
   "name": "Turn upward comparison into inspiration: aim it at a reachable path, not at a person",
   "source": "Collins 1996, and Taylor & Lobel 1989 (upward comparison can inspire when the target feels attainable and similar), cited in Social_comparison_theory; Valkenburg, van Driel & Beyens 2022 New Media & Society (passive viewing produces inspiration as well as envy); Meier & Johnson 2022 critical review (effects are conditional).",
   "rule_for_kith": "When Kith shows what someone else did, frame it as a path you can follow, never as a scoreboard. Example in the weekly proposal: 'Laura empezó como tú, en producto, y tras 3 cafés dio el salto a IA. Esta semana te proponemos a alguien que ya lo hizo.' The next step is always one tap away ('Aceptar café'). Never show a feed of other people's achievements."
  },
  {
   "name": "Bask in reflected glory: celebrate your kith's wins as your own (Tesser SEM, reflection over comparison)",
   "source": "Tesser 1988, Self-Evaluation Maintenance model: a close other's success lifts you (reflection) when the area is not central to your own identity, and threatens you (comparison) when it is. Cialdini et al. 1976 JPSP 'Basking in reflected glory: three (football) field studies' (www2.psych.ubc.ca/~schaller/528Readings/Cialdini1976.pdf).",
   "rule_for_kith": "Add a 'Lo que pasó después' card in Tus kith that turns a kith's milestone into shared credit: 'Marta consiguió la ronda. Os tomasteis un café en marzo.' Show it only when the milestone is in a different area from the user's own goal (compare the onboarding 'busca' fields). When it is the same area, hide it or frame it as help: '¿Le pides cómo lo hizo?'. Trigger a soft Haptics.success, never a count."
  },
  {
   "name": "Credit for helping others, not for collecting contacts (social worth beats self-efficacy)",
   "source": "Grant & Gino 2010, JPSP 98(6) 'A little thanks goes a long way': a thank-you raised later helping because people felt socially valued. Self-efficacy did not explain the effect. In the field study, thanked fundraisers made more than 50 % more calls.",
   "rule_for_kith": "The main reward loop is a written thank-you from the other person. It is not your contact count. After the encounter, the 'Os sirvió' step asks each side for one short sentence: '¿Qué te llevaste?'. That sentence goes to the other person as a card ('Javier: «me desbloqueaste el pricing»') with a warm reveal animation. Gratitude cards collect in a private 'Lo que has aportado' shelf. That shelf is the closest thing to a status display Kith has."
  },
  {
   "name": "Badges as community identity, not as rank (Tajfel & Turner, positive distinctiveness)",
   "source": "Tajfel & Turner 1979/1986, social identity theory: part of the self comes from the groups you belong to, and people want those groups to stand out in a good way. The minimal-group studies show that even arbitrary labels create belonging (en.wikipedia.org/wiki/Social_identity_theory).",
   "rule_for_kith": "A badge should mark belonging to a meaningful group, never a position on a ladder. Examples: 'Fundadora de Kith Madrid', 'Primeros 100 de la comunidad Builderbase', 'Kith de la hackathon Nova × Claude'. Show the community name and its shared growth ('Esta comunidad ha hecho 340 cafés') instead of your rank inside it. Never use tiered metals (bronce, plata, oro) or levels, because they turn your own group into a competition."
  },
  {
   "name": "Optimal distinctiveness: unique within a group you belong to",
   "source": "Brewer 1991, 'The Social Self: On Being the Same and Different at the Same Time', PSPB 17(5):475-482. People need to belong and to stand out at the same time, and they prefer groups that are distinctive but not too broad.",
   "rule_for_kith": "Each user gets one specific identity marker inside their community: a role, not a score. Generate it from the engine (server/agents) using what they offer, for example 'La que conecta diseño y datos'. Show it on the ProfileCard and in the reveal. Keep communities small and named, never 'Kith global'. Copy: 'Eres 1 de 40 en Kith Builderbase'."
  },
  {
   "name": "No vanity metrics: show what the network does, not how big it is",
   "source": "Burke & Kraut 2016, JCMC 21(4): written messages from close ties improved well-being, while one-click feedback and passive reading did not. Verduyn et al. 2017, Social Issues and Policy Review: passive use goes with comparison and envy, active use with connection. Instagram's 2019-2021 hidden-likes tests (Fortune, 15 Apr 2021) were run to reduce social comparison.",
   "rule_for_kith": "Kith has no follower counts, no like counts, no views and no public stat for each person. Every number must describe an action of the user themselves or a result for both people ('2 presentaciones tuyas acabaron en café'). The network view sorts kith by how recent and how deep the relationship is, never by how 'impressive' the person is. Ban the words 'seguidores', 'popular', 'ranking' and 'top' in the UI copy (add a check to the integrator's copy guide or KithTests)."
  },
  {
   "name": "Small groups make comparison helpful; avoid large public leaderboards",
   "source": "Garcia & Tor 2009, Psychological Science 20(7), 'The N-Effect: More Competitors, Less Competition': motivation drops as the number of comparison targets grows, and social comparison is what drives the drop. Garcia, Tor & Gonzalez 2006: people near a meaningful standard compete more.",
   "rule_for_kith": "If Kith ever shows a collective goal, show it for the small community you actually belong to, with a shared target rather than individual ranks. Example: a 'Este mes en tu comunidad' ring, '28 de 40 cafés'. Your own contribution is highlighted and nobody else's is listed by name. Never build a leaderboard."
  },
  {
   "name": "Badges steer behaviour, so only badge behaviour that helps both people",
   "source": "Anderson, Huttenlocher, Kleinberg & Leskovec 2013, WWW, 'Steering User Behavior with Badges' (archives.iw3c2.org/www2013/proceedings/p95.pdf): activity rises as users approach a badge threshold. Kusmierczyk & Gomez-Rodriguez 2020 (arXiv 2002.06160) and Yanovsky et al. 2021 JASIST: most users don't care about badges and effects vary by user, so badges must be optional and low-key.",
   "rule_for_kith": "Award milestones only for actions that give value to both sides: 'Primer café', 'Primera presentación que acabó en café', 'Tres personas te dieron las gracias', 'Volviste a ver a un kith'. Never award opening the app, streaks or volume ('50 conexiones'). Show the next milestone at most once, after a completed encounter: 'Te falta una presentación para…'. No permanent progress bar nagging on Home."
  },
  {
   "name": "Feedback that informs, not feedback that controls (self-determination theory)",
   "source": "Deci, Koestner & Ryan 1999, Psychological Bulletin 125(6):627-668, meta-analysis of 128 studies: rewards that are expected and tied to doing a task undermine intrinsic motivation (d about -0.28 to -0.40). Praise that informs keeps it. Praise that feels like control undermines it.",
   "rule_for_kith": "Make celebrations surprising and specific to what happened, never promised in advance as payment. After a reveal, say what the user did well ('Le preguntaste lo justo: se fue con dos contactos'), not 'Has ganado 10 puntos'. Don't announce rewards before an action ('Acepta y gana un sello'). Badges appear unexpectedly in the post-café summary."
  },
  {
   "name": "Weak ties are the real value: make bridging visible, not hoarding",
   "source": "Rajkumar, Saint-Jacques, Bojinov, Brynjolfsson & Aral 2022, Science 377:1304-1310, 'A causal test of the strength of weak ties': moderately weak ties produced the most job mobility, in a randomised study of 20M LinkedIn users.",
   "rule_for_kith": "Status in Kith comes from being a bridge. Add a 'Puentes' view to Tus kith: a small, private constellation (MapKit-style canvas in our style) that shows the different worlds your kith come from ('Conoces gente de 5 sectores distintos'). Suggest presentaciones that connect distant clusters: 'Ana (salud) y Pedro (IA) no se conocen y se ayudarían'. The engine already has the data in server/agents, so expose a /red/puentes endpoint."
  },
  {
   "name": "Identity from the start: you join a group on day one, not when you hit a number",
   "source": "Tajfel's minimal-group paradigm (belonging forms right away, even from a minimal label) and Self-categorization theory (Turner 1987): you take on a group's norms when that group identity is salient.",
   "rule_for_kith": "At the end of onboarding (EnvioView hook for the integrator), show a welcome screen naming the community and its norm: 'Ya eres de Kith Builderbase. Aquí cada uno ayuda una vez por semana.' Before the first café, the user should already see their role marker and the community's shared count. This sets helping, not collecting, as the group norm."
  },
  {
   "name": "Safe comparison context: private by default, shared only by explicit choice",
   "source": "Verduyn et al. 2017 and Meier & Johnson 2022 (harm depends on the person and context); Instagram 2021 gave users the choice to hide like counts (Fortune). The Pitt expert commentary notes that hiding public counts reduces comparison but not focus on your own numbers.",
   "rule_for_kith": "All progress stats are visible only to the user. Sharing is a deliberate act that sends a gratitude card or a 'Lo que pasó después' card to one specific kith. There is never a public profile with numbers. The ProfileCard other people see shows only your role marker, what you offer and what you're looking for."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Fitts's law: one dominant primary action, sized and placed for the thumb",
   "source": "Fitts 1954, 'The information capacity of the human motor system' (via lawsofux.com/fittss-law); Hoober 2013, 'How Do Users Really Hold Mobile Devices?' UXMatters (49% one-handed, 36% cradled, 15% two-handed; users pull content toward the center); Apple HIG: 44x44 pt minimum hit target",
   "rule_for_kith": "Every screen's main action (Aceptar on the weekly proposal, 'He llegado', 'Estamos juntos', 'Confirmar quedada', 'Presentar') is a full-width kithGlass/accent capsule at least 56 pt tall, pinned in the bottom third via safeAreaInset(edge: .bottom), 16-20 pt above the home indicator. Secondary actions (Ahora no, Cambiar hora) are plain text at least 44x44 pt and at least 12 pt from the primary. Nothing that matters goes in the top corners, and no tap-only targets under 44 pt (use .contentShape for icon buttons). In the NearbyFinder compass and route views, the 'Estamos juntos' / PeerLink tap button sits bottom-center, where both thumbs reach."
  },
  {
   "name": "Hick-Hyman law: fewer choices, faster and more confident decisions",
   "source": "Hick 1952, Hyman 1953 (lawsofux.com/hicks-law): decision time grows with the log of the number of choices; break complex tasks into steps, highlight the recommended option",
   "rule_for_kith": "Show one proposal per week, not a deck. Ask one onboarding question per screen, with 3-5 chip answers and the most common pre-highlighted when it is a safe default. Time pickers for a meetup show 3 suggested franjas (from Franjas.swift) plus 'Otra hora', never a full calendar first. Each screen gets at most one accent-filled button. Tab bar stays at 4-5 tabs."
  },
  {
   "name": "Working memory is about 4 chunks (Miller 7 plus or minus 2, revised by Cowan)",
   "source": "Miller 1956; Cowan 2001, 'The magical number 4 in short-term memory', Behavioral and Brain Sciences 24(1):87-114 (pubmed 11515286); lawsofux.com/millers-law warns against using 7 as an arbitrary cap",
   "rule_for_kith": "A proposal card shows at most 3-4 chunks above the fold: why you two (one line), what you can give, what you can get, and when/where. Everything else goes behind 'Ver más'. Group meetup details as Cuándo · Dónde · Cómo reconoceros. Show the code or word you exchange on the day in groups of 2-3 characters. Never ask the user to remember something from a previous screen: repeat the place and time on the finder, route and reveal screens."
  },
  {
   "name": "Jakob's law: use native iOS patterns for maps, calendar, notifications and sheets",
   "source": "Jakob Nielsen (lawsofux.com/jakobs-law): users spend most of their time in other apps and expect yours to work the same way",
   "rule_for_kith": "The in-app route (a new Views/Ruta/ RutaView using MapKit Map + MKDirections walking route, MapPolyline styled with Theme.accent, UserAnnotation, Marker in our ink) behaves like Apple Maps: pinch and pan, a recenter button bottom-right, an ETA pill at the top, and a bottom sheet with presentationDetents for steps. 'Añadir al calendario' uses EventKitUI's EKEventEditViewController inside the app. Reminders are local notifications. Swipe-down dismisses sheets, back-swipe works, and nothing reinvents the gestures. Hook for the integrator: MeetupComponents.swift:187-189 currently calls MKMapItem.openInMaps, which leaves the app and breaks the 'everything inside' goal; replace that call with presenting RutaView(destino:) as a sheet or fullScreenCover."
  },
  {
   "name": "Tesler's law: Kith absorbs the complexity, not the user",
   "source": "Larry Tesler, Xerox PARC, mid-1980s (lawsofux.com/teslers-law): complexity is conserved; an engineer should spend an extra week so millions of users don't spend an extra minute",
   "rule_for_kith": "The engine picks the person, the place (near both, from the community's venues), and 2-3 times that fit both calendars. The user only taps Aceptar or picks a franja. Pre-fill everything known (name, role from Nova, location permission timing). The finder works out the mode itself: route when far away, compass at around 150 m, proximity haptics under 20 m, PeerLink tap together. No 'choose a mode' toggles. On a network error, retry silently and fall back to DEMO cache before ever showing an error."
  },
  {
   "name": "Aesthetic-usability effect: beauty buys forgiveness for small issues only",
   "source": "Kurosu & Kashimura 1995, Hitachi (26 ATM layouts, 252 participants); Norman, Emotional Design 2004; NN/g 'Aesthetic-Usability Effect' (it forgives minor issues, not major ones, and masks problems in testing)",
   "rule_for_kith": "Polish the FondoKith backgrounds and glass, but treat the core path (proposal, accept, meetup, find, reveal) as non-negotiable: zero dead ends and zero leaving the app. In the hackathon demo, judge by whether a tester completes accept-to-reveal unaided in under 90 s, not by 'qué bonito'. Never let an animation block input. Every transition is interruptible and stays under 350 ms, except the one-off reveal ceremony."
  },
  {
   "name": "Von Restorff effect: one isolated highlight per screen",
   "source": "Hedwig von Restorff 1933 (lawsofux.com/von-restorff-effect): the item that differs is remembered; use emphasis sparingly, don't rely on colour alone, mind motion sensitivity",
   "rule_for_kith": "Only one element per screen gets Theme.accent fill plus motion (the primary CTA or the new proposal). Everything else is glass or neutral ink. In Tus kith, the newest connection gets a subtle accent ring for 24 h, not a red badge. Pair the accent with shape or weight (an SF Symbol and kithDisplay weight) so it works for colour-blind users. Wrap any pulsing or animated emphasis in a check for accessibilityReduceMotion and swap it for a static glow."
  },
  {
   "name": "Serial position: what matters goes first and last",
   "source": "Ebbinghaus; primacy and recency (lawsofux.com/serial-position-effect)",
   "rule_for_kith": "Proposal card order: the human hook first ('Te puede ayudar con…'), the logistics in the middle, and the reciprocal 'Tú le puedes ayudar con…' last, just above the button so it is the freshest when deciding. In the tab bar, put Esta semana (proposals) at the far left and Yo or Tus kith at the far right, with secondary tabs in the middle. In onboarding, the easiest, most flattering question comes first and the 'what you want to get' question last, right before the payoff screen."
  },
  {
   "name": "Nielsen 1 + response-time limits + Doherty threshold: always show status within 100-400 ms",
   "source": "Nielsen, 10 Usability Heuristics #1; Nielsen 'Response Times: The 3 Important Limits' (0.1 s instant, 1 s flow, 10 s attention); Doherty & Thadani 1982, IBM Systems Journal (under 400 ms)",
   "rule_for_kith": "Every tap gets a Haptics.* tick plus a visual state change within 100 ms, using optimistic UI (Aceptar flips to 'Aceptado · esperando a X' instantly and the server call follows). Engine waits of 1-10 s, such as the first matching after onboarding, show staged copy that names real steps ('Leyendo tu perfil… Buscando en tu comunidad… Encontrado') instead of a bare spinner. Past 10 s, show progress plus 'Te avisamos cuando esté' and let the user leave. The meetup shows a clear state line at all times: Propuesta → Aceptada por ti → Aceptada por los dos → Hoy → Encontrados."
  },
  {
   "name": "Nielsen 2: match the real world with the user's own words",
   "source": "Nielsen heuristic #2",
   "rule_for_kith": "Use café, quedada, te espera en, a 3 min andando, and never engine words like match score, embedding or Nova ID. Show distance on the finder in human terms ('Muy cerca · a unos 10 pasos') next to metres. The compass arrow points to the person in real space, and the route ETA is in minutes walking."
  },
  {
   "name": "Nielsen 3 + 5: user control, undo, and error prevention on social commitments",
   "source": "Nielsen heuristics #3 (clearly marked exits, undo) and #5 (prevent high-cost errors, confirm committed actions)",
   "rule_for_kith": "Accepting is reversible for 10 s (snackbar 'Aceptado · Deshacer'). Cancelling a confirmed quedada is the one high-cost action: role .destructive, placed away from the primary, with a sheet that offers 'Mover la hora' first and asks for an optional one-line reason sent kindly to the other person. 'Bloquear y denunciar' stays .destructive behind a confirmationDialog. Disable 'He llegado' until the geofence (Geocerca) says you are within range, with the reason shown ('Se activa al llegar a 100 m'). Every full-screen flow (finder, route, reveal) has a visible close control top-left."
  },
  {
   "name": "Nielsen 6: recognition over recall",
   "source": "Nielsen heuristic #6",
   "rule_for_kith": "On the day, the meetup screen and the Live Activity / lock-screen notification carry everything needed: place, time, the clue to recognise each other, and a single 'Encontrar' button that opens the in-app route or compass. Tus kith shows where and when you met plus what you talked about (a one-line note prompted after the reveal), so introductions (presentaciones) can be written without recalling details."
  },
  {
   "name": "Nielsen 7: accelerators for repeat users, invisible to novices",
   "source": "Nielsen heuristic #7",
   "rule_for_kith": "Long-press a kith in Tus kith for a context menu (Presentar a…, Proponer otro café, Ver nota). Add App Intents and Siri shortcuts ('¿Dónde es mi café?') plus a home-screen widget that shows the countdown to the next quedada. Swipe a proposal card right to accept only after the user has accepted once by button (progressive disclosure)."
  },
  {
   "name": "Nielsen 8: aesthetic and minimalist design",
   "source": "Nielsen heuristic #8 (every extra element competes with the essential ones; minimalist does not mean flat)",
   "rule_for_kith": "Each screen has one job and one headline in kithDisplay of at most 6 words, one supporting line in kithTexto of at most 15 words, and one primary button. Remove decorative counters that do not drive the next action. Keep the bright animated FondoKith, but darken or blur it behind text to keep at least 4.5:1 contrast."
  },
  {
   "name": "Nielsen 9: errors in plain words with a way out",
   "source": "Nielsen heuristic #9 (plain language, no codes, state the problem precisely and suggest a fix)",
   "rule_for_kith": "Replace the generic alert 'Algo ha fallado' in KithApp.swift:48 (protected file, so this is a hook for the integrator) with specific, warm copy plus a one-tap fix. Examples: 'Sin conexión. Seguimos con lo que ya tenías.' (auto DEMO cache), 'No vemos tu ubicación. Actívala para guiarte hasta el café.' with a button that opens the permission prompt, and 'No hemos encontrado ruta andando; te mostramos la línea recta.' Never a dead-end alert with only OK."
  },
  {
   "name": "Nielsen 10: help in context, no tutorials",
   "source": "Nielsen heuristic #10; Tesler (help in the user's current context)",
   "rule_for_kith": "No onboarding carousel explaining features. Show one-time inline coach marks at the moment of use, for example the first time the compass appears: 'Gira hasta que la flecha brille'. Dismiss them on first success. A '?' at most 44 pt in the finder opens a 3-step sheet."
  },
  {
   "name": "Peak-end rule: design the reveal and the close of every flow",
   "source": "Kahneman, Fredrickson, Schreiber & Redelmeier 1993, 'When more pain is preferred to less' (lawsofux.com/peak-end-rule)",
   "rule_for_kith": "The peaks are the mutual accept ('Los dos habéis dicho que sí') and the reveal after PeerLink. Each gets a 1.2-2 s ceremony with a crescendo haptic, the logo metaball fusion animation and a name reveal. It is the only place long animation is allowed, and it is skippable. Every flow ends on a positive, forward-looking screen ('Ya sois kith · Tu próximo café llega el lunes') instead of dropping back to a list. Soften the negative peaks (no match this week, cancellation) with honest copy and a concrete next date, never guilt."
  },
  {
   "name": "Ethical engagement guardrail for all heuristics above",
   "source": "Nielsen heuristic #3 (user control); App Store Review Guidelines; same NN/g corpus distinguishing usability from persuasion",
   "rule_for_kith": "Apply these laws to reduce effort toward real value (meeting a person), never to trap the user. No fake countdowns or scarcity ('Solo hoy'). No confirmshaming on decline: use neutral 'Ahora no', and declining is as easy to reach as accepting, if visually secondary. No streaks that punish. No infinite feed. The weekly cadence itself creates healthy anticipation: show 'Tu próximo kith llega en 3 días' with progress, not pressure."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Un gracias concreto duplica la ayuda futura (valor social, no competencia)",
   "source": "Grant & Gino 2010, JPSP 98(6):946-955, 'A Little Thanks Goes a Long Way' (PMID 20515249; typeset.io full text; Stanford GSB coverage). A short thank-you raised repeat helping from 25% to 55% and 32% to 66%. Fundraisers' weekly calls rose more than 50%. The mediator was feeling socially valued, not self-efficacy.",
   "rule_for_kith": "Add a 'Gracias' loop that does not exist yet (no thanks endpoint in shared/api.md on origin/main). 24 h after a café or after an introduction turns into a coffee, show one card: '¿Qué te llevaste de Carla?' with 3 chips taken from what she offered (p22_puede_ayudar) and an optional line of up to 140 characters. Send it as a gift card in our style to the other person: 'Ana te da las gracias: «me desbloqueaste el pitch»'. The copy must say what changed for the person, not rate them ('Gracias por…', never stars). One tap sends it with Haptics.success. Server: POST /api/gracias {conexion_id|presentacion_id, chips[], texto?}, kept in the demo cache. Never public and never counted on a leaderboard."
  },
  {
   "name": "La gente infravalora lo que significa dar las gracias: quita la fricción de redactar",
   "source": "Kumar & Epley 2018, Psychological Science, 'Undervaluing Gratitude' (PMID 29949445; UChicago News; APS Observer). Senders underestimated the recipient's positive feelings and surprise and overestimated awkwardness. Worrying about wording was the main barrier, while recipients cared about warmth.",
   "rule_for_kith": "In the Gracias card, start with a draft Claude writes from the meetup context (the 'porqué' and the chips) that the user edits or sends as is. Main button: 'Enviar gracias'. Secondary: 'Ahora no', which brings it back once only, the next morning, and never again. Microcopy under the button: 'A Carla le va a hacer más ilusión de lo que crees.' No character counter and no spell check that adds pressure."
  },
  {
   "name": "Find-remind-bind: las gracias convierten a un desconocido en relación",
   "source": "Algoe 2012, 'Find, Remind, and Bind: The Functions of Gratitude in Everyday Relationships' (Social & Personality Psychology Compass; CiNii record). Williams & Algoe 2015, 'Warm thanks', Emotion (PMID 25111881): new acquaintances who were thanked were more likely to share their contact details, mediated by perceived warmth.",
   "rule_for_kith": "Make the thanks the bridge from 'quedada' to 'Tus kith'. Receiving or sending a thank-you moves the connection forward one step (e.g. 'Conocido → Kith'), shown with a soft animation in kithGlass. It also unlocks 'Seguir en contacto': an in-app chat or 'Proponer otro café' with calendar options in the app. In each person's card in Tus kith, keep a small timeline: 'Os conocisteis · Os disteis las gracias · Presentó a Bruno'. That is the 'remind': open it and you remember why that person matters."
  },
  {
   "name": "Pedir ayuda es la palanca, no dar: la gente subestima cuánto le dirán que sí",
   "source": "Flynn & Lake (Bohns) 2008, JPSP 95(1):128-143, 'If you need help, just ask' (PMID 18605856; Cornell eCommons). Askers underestimated face-to-face compliance by about half. Caveat: with emails to strangers they overestimate it. Wayne & Cheryl Baker's Reciprocity Ring, Givitas (in Grant's Give and Take; PsychologyToday 'What is the Reciprocity Ring'; U. Michigan Positive Orgs).",
   "rule_for_kith": "Before each week's proposal, the onboarding or a weekly ritual asks for one concrete need ('Esta semana me vendría bien… ayuda con mi primera ronda'), in the style of the Reciprocity Ring's 'request'. The engine uses it for matching (Nova + Claude) and it is shown to the other person as 'Ana busca: …' next to 'Tú puedes aportarle: …'. Turn the existing Pedir button in presentaciones (/pedir) into first-class copy: 'Pedirle a Ana que te presente a Carla' with the reassurance 'A la gente le gusta que le pidan esto'. Since compliance is overestimated with strangers by text, never send cold requests to strangers: always go through the network (Ana)."
  },
  {
   "name": "Pedir consejo te hace parecer más competente (si se lo pides a quien sabe)",
   "source": "Brooks, Gino & Schweitzer 2015, Management Science 61(6):1421-1435, 'Smart People Ask for (My) Advice' (IDEAS/RePEc; Scientific American). Seeking advice raised perceived competence on hard tasks. It backfired when the person asked was not an expert.",
   "rule_for_kith": "Before the café, give the user one 'pregunta para abrir' generated from the other person's real expertise ('Pregúntale cómo levantó su primera ronda'), never generic. It lowers the anxiety of the blind meetup and flatters the right person. Show it on the meetup screen and in the reveal as 'Tu pregunta'. The engine only suggests questions in the area where encaje_para_ti is high, so you never ask someone who doesn't know."
  },
  {
   "name": "Reciprocidad de Cialdini: lo que cuenta es dar primero, personalizado e inesperado",
   "source": "Cialdini, Influence (influenceatwork.com, 'Science of Persuasion'). The restaurant mints studies, reported second-hand: a personal, unexpected second mint gave about +20-23% tips against about +3% for one mint with the bill. ASU W.P. Carey 'Gentle science of persuasion: Reciprocity'.",
   "rule_for_kith": "Use giving first as an act of value, not as a trap. When a proposal is accepted, before the café, Kith suggests an optional 'pequeño regalo': one resource, contact or idea for the other person's stated need ('Llévale a Bruno el enlace de tu plantilla de pitch'), personalized by Claude from p22. Show it as a surprise on the day of the café, after the reveal ('Ana te ha traído algo'). Ethical line: never make anything depend on returning the favour, never show debt counters ('le debes 1'), and do not use reciprocity to push people to accept proposals."
  },
  {
   "name": "El favor de cinco minutos y la presentación con doble consentimiento",
   "source": "Adam Grant, Give and Take (2013), chapter on Adam Rifkin and the five-minute favor (Entrepreneur 'How you can get ahead in business in just 5 minutes'; Next Big Idea Club '9 surprising ways givers are more successful'). The 'five-minute favor' is a small act with a big impact on the other person; Rifkin is known for introductions.",
   "rule_for_kith": "Frame each introduction as 'un favor de 5 minutos' with a progress bar showing it takes 2 taps. The current flow already asks Carla before Bruno sees her (double opt-in); keep it and show it in the copy: 'Carla decide primero; Bruno nunca sabrá si dijo que no'. Add one proactive suggestion a week, 'Hoy puedes hacer un favor de 5 minutos', that the engine computes from your network (Tus kith × open needs). Its CTA is 'Presentar' and it disappears if you don't use it, with no penalty."
  },
  {
   "name": "El dador 'otherish' no se quema: da en bloques y con límites",
   "source": "Grant & Rebele 2017, HBR 'Beat Generosity Burnout' (wpa.wharton.upenn.edu summary). Give and Take on otherish versus selfless givers and on chunking, giving in blocks instead of sprinkling it across the week (Shortform; Fast Company 'How mental shortcuts can help us avoid burnout'). In the call-centre study, the most helpful staff had the most burnout and the lowest performance.",
   "rule_for_kith": "Cap giving to protect the giver. At most 2 introductions per café (already in the API) and a 'Mis límites' setting in Yo: introductions a week (1-3) and topics I help with. Group requests into one weekly moment, 'Tu rato de dar' (e.g. Thursday 18:00, a local notification the user chooses), instead of pinging each request. When you hit your limit, Kith says 'Has dado mucho esta semana. Descansa, tu red te lo agradece', never 'te quedan 0'. The motivation shown is always two-way: 'Tú ganas X · Ella gana Y' (encaje_para_ti and encaje_para_el_otro side by side)."
  },
  {
   "name": "Dar hace feliz solo si ves el impacto (cierra el bucle)",
   "source": "Aknin, Dunn, Whillans, Grant & Norton 2013, JEBO, 'Making a difference matters' (dash.harvard.edu). The emotional benefit of giving appears when the giver knows the impact. Aknin, Dunn, Sandstrom & Norton 2013: social connection between giver and recipient amplifies the warm glow. Dunn, Aknin & Norton 2008, replicated in 2022 (PMID 36070255).",
   "rule_for_kith": "Each introduction gets a closing notification for the person who made it, with real facts: 'Bruno y Carla quedaron el martes gracias a ti' and then '…y se han dado las gracias'. Delivered with a Haptics.success and a small celebration animation (the KithArtwork logo merging two drops). In Tus kith, add a 'Tu huella' view: a living map of connections that exist because of you, with names and what came out of each, not a numeric score. This gives the honest social dopamine of seeing impact without an empty points system."
  },
  {
   "name": "La generosidad se contagia en cascada (reciprocidad generalizada)",
   "source": "Fowler & Christakis 2010, PNAS, 'Cooperative behavior cascades in human social networks' (PMC2851803; LiveScience 'Cooperation is contagious'; National Geographic). Each unit given raised the recipient's later contributions by about 20%, up to 3 degrees of separation. Selfishness also spreads. A follow-up paper separates generalized reciprocity from third-party influence (PMC3923723).",
   "rule_for_kith": "When someone receives an introduction or thanks, offer to 'pasarlo' within the next 24 h: 'Carla te presentó a alguien. ¿A quién de tu red le vendría bien conocer a…?', with a suggestion from the engine. In 'Tu huella', draw the chain ('Ana → Bruno → Carla → Diego') so people see the cascade they started. Since negative behaviour spreads too, add a quiet no-show signal (not public): the engine stops proposing people who repeatedly don't turn up or never accept introductions, with no public shaming."
  },
  {
   "name": "No pagues la generosidad con puntos: premia con reconocimiento social",
   "source": "Warneken & Tomasello 2008, Developmental Psychology, 'Extrinsic rewards undermine altruistic tendencies in 20-month-olds' (Duke Scholars). Material rewards reduced later helping; praise did not. Overjustification-effect literature: rewards that don't reflect competence undermine intrinsic motivation.",
   "rule_for_kith": "Don't use XP, coins, giver leaderboards or streaks for introductions or thanks. Reward only with social meaning that is concrete and personal: the other person's thanks, 'Tu huella' and the person's timeline. If badges are added, make them narrative and tied to real impact ('Primera presentación que acabó en café'), shown once in private, without rarity, competition or loss. App Store and ethics: no punishing streaks or confirmshaming in the 'Pasar' or 'Ahora no' buttons."
  },
  {
   "name": "Proteger la cara: un rechazo nunca debe verse (el coste de decir que no)",
   "source": "Flynn & Lake 2008 (mechanism: the helper avoids the discomfort of refusing; refusing is easier in writing). Grant, Give and Take: matchers punish takers, so a reputation for taking is costly.",
   "rule_for_kith": "Keep and extend the server rule 'Bruno nunca ve un rechazo' to every flow. Proposals declined, introductions not answered and thanks not returned all expire silently. The 'Pasar' button has the same visual weight as 'Aceptar' and neutral copy ('Esta vez no'), with no guilt. In the other direction, never show 'X te ha ignorado'. Decline reasons stay private and only feed the engine ('Ahora no tengo tiempo' pauses proposals for a week)."
  },
  {
   "name": "Timing: las gracias y la presentación en el pico emocional, no después",
   "source": "Algoe 2012 (gratitude works on a responsive partner in the moment). Grant & Gino 2010 (the effect came from a thank-you right after the help). Kith API: introductions appear 24 h after the encounter.",
   "rule_for_kith": "Sequence after the tap/reveal: (1) the reveal with celebration, (2) 2-3 h later, or when the app is next opened, the 'Gracias' card while the memory is fresh, (3) at 24 h the introductions (already in the API). (4) When the other person sends thanks, deliver it straight away with a local notification titled 'Carla te ha dado las gracias' and the text visible on the lock screen. Never batch thanks into a summary: each one arrives on its own."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "1. The savouring sweet spot: a short delay beats 'now' and beats 'someday'",
   "source": "Loewenstein (1987) 'Anticipation and the Valuation of Delayed Consumption', Economic Journal 97:666-684. Searched; the CMU PDF https://www.cmu.edu/dietrich/sds/docs/loewenstein/AnticipationDelayed.pdf could not be parsed (scanned), so the numbers come from search excerpts and RePEc https://ideas.repec.org/a/ecj/econjl/v97y1987i387p666-84.html. People would pay more for a kiss from their favourite film star in 3 days than right away or in 24 h. For pleasant, brief events a few days of waiting adds 'savouring' utility. Money was discounted in the normal way.",
   "rule_for_kith": "Engine/server: when the system proposes the quedada (propuesta_por = 'kith'), pick the first free shared Franja 48-96 h after the match, never the same day unless both chose it, and never more than 7 days out (beyond that the event goes abstract and anticipation fades). iOS copy in the match moment: 'Vuestro café es el jueves. Tienes tres días para ir pensando qué le preguntas.' Show the delay as a gift ('tres días'), not as a wait."
  },
  {
   "name": "2. Anticipation is felt more strongly than memory, and the mechanism is mental simulation",
   "source": "Van Boven & Ashworth (2007), J Exp Psychol Gen 136:289-300, 'Looking forward, looking back: anticipation is more evocative than retrospection' (PubMed 17500652; abstract seen via search summary). The effect is mediated by people simulating future events more than past ones. Partial replication by Chin & Feldman (2025). Van Boven, Caruso & Maglio temporal-asymmetry review, CU Boulder: https://www.colorado.edu/asmagazine/2025/10/03/hindsight-may-be-2020-people-feel-more-strongly-about-future (opened).",
   "rule_for_kith": "Fill the days between match and café with material to simulate, not empty waiting. Build a new 'Tu próximo café' view (e.g. ios/Kith/Features/Anticipacion/) for the time between 'confirmada' and 'llegado'. It shows: the place photo and an in-app MapKit route preview (MKLookAroundScene of the entrance where available), the time, te_aporta/le_aportas chips, and the icebreaker `pregunta`. It ends with one prompt, 'Escribe una cosa que te gustaría llevarte', saved locally. Every element should help the user picture the moment. Avoid generic countdown digits."
  },
  {
   "name": "3. Uncertainty about the person prolongs pleasure (the pleasure paradox)",
   "source": "Wilson, Centerbar, Kermer & Gilbert (2005), JPSP 88:5-21, 'The Pleasures of Uncertainty' (summary of the 3 experiments opened at https://www.spring.org.uk/2008/05/how-to-feel-more-pleasure-crank-up.php; Harvard DASH record). A $1 coin card, a film epilogue and anonymous positive feedback all kept people happy for longer when the reason or source stayed unexplained. People predicted the opposite and preferred certainty. Bar-Anan, Wilson & Gilbert (2009): uncertainty intensifies affect.",
   "rule_for_kith": "Keep the blind café blind until the tap (a_ciegas). Never add a 'peek' button or paid early reveal: explaining the person early shortens the joy. The reveal stays the payoff. Copy: 'Sabrás quién es cuando os encontréis.'"
  },
  {
   "name": "4. Curiosity is an information gap: give partial knowledge and drip it, one clue per day",
   "source": "Loewenstein (1994) 'The Psychology of Curiosity', Psych Bulletin; Golman & Loewenstein information-gap papers (CMU, found in search). Curiosity needs some prior knowledge and grows as a known gap narrows.",
   "rule_for_kith": "Server/iOS feature 'Pistas': reveal one more non-identifying field of the Ficha/Propuesta each day before the café, from data that already exists. Day -3: sector + nivel. Day -2: one verified `cita` del_otro. Day -1: 'le aportas' tags. Day 0 morning: the `pregunta`. Deliver each clue as a soft local notification at a fixed hour (e.g. 9:00, 'Nueva pista sobre tu café del jueves') that opens the anticipation view. Never reveal name, company or photo before the tap, and keep it under the contract's anonymity rules."
  },
  {
   "name": "5. Make the logistics certain and the person uncertain (good uncertainty, not dread)",
   "source": "Berns et al. (2006) 'Neurobiological substrates of dread', Science 312:754 (PubMed 16675703; NIH release). Dread comes from attention spent on an expected aversive outcome, and some people take a worse outcome sooner to escape waiting. Van Boven's 'control' axiom: the future feels controllable, and lack of control turns waiting into anxiety.",
   "rule_for_kith": "Split the two kinds of uncertainty. Whether it will happen, where, when and how to find each other must be certain and visible: confirmed place, time, in-app route and ETA, and a 'Cómo os encontraréis' explainer (geofence, then compass/NearbyFinder, then tap). Only 'who' stays open. Notify the match instantly, with no artificial delay on good news. When a quedada is still 'propuesta', show the clear next step ('Esperando su sí al jueves 10:00'), not a spinner. Cancellation stays blameless and quiet (already in the contract)."
  },
  {
   "name": "6. The liking gap: people underestimate how much the stranger wants this too",
   "source": "Epley & Schroeder (2014) 'Mistakenly seeking solitude', JEP:General (PubMed 25019381; Chicago Booth release). Commuters enjoyed talking to strangers more than they predicted and underestimated others' interest. Boothby, Cooney, Sandstrom & Clark (2018) 'The Liking Gap in Conversations', Psych Science: partners liked us more than we thought.",
   "rule_for_kith": "Fight pre-café social anxiety (the main cause of last-minute cancellation) with true reciprocal signals. When both accept, show 'Los dos habéis dicho que sí' with encaje_para_el_otro ('Le aportas un 82'), plus a short line: 'La gente suele disfrutar estas charlas más de lo que espera.' On the day, if otro_llegado, say 'Ya está allí, con ganas'. Only show signals that are real. Never invent the other person's enthusiasm."
  },
  {
   "name": "7. If-then plans turn intention into showing up",
   "source": "Gollwitzer & Sheeran (2006) meta-analysis of implementation intentions, 94 studies, d≈0.61-0.65 (Konstanz repository and Gollwitzer & Oettingen 2019 chapter, via search).",
   "rule_for_kith": "At confirmation, one primary button 'Guardar el plan' creates three native items without leaving the app. (1) An EventKit calendar event with the café location and the `pregunta` in the notes, added through EKEventEditViewController. (2) A local 'hora de salir' notification, computed from MKDirections ETA plus 5 min, whose text is an if-then plan: 'Son las 9:40: sal hacia Café Pepe, 12 min andando.' Tapping it opens the in-app route, never Apple or Google Maps. (3) A day-before reminder. Show the plan as a sentence the user can read: 'El jueves a las 9:40 salgo hacia Café Pepe.'"
  },
  {
   "name": "8. Anticipation peaks as the event approaches, so escalate presence as the day nears",
   "source": "Van Boven, Caruso & Maglio temporal asymmetry (CU Boulder article, opened): events grow more concrete and emotionally intense as they approach, and attention drops right after they pass.",
   "rule_for_kith": "Use a graded timeline, not one flat reminder. Day -3 to -1: a quiet card on Home. Day -1 evening: 'Mañana es tu café' with the last clue. Day 0: Home becomes the quedada (hero card plus a Live Activity/lock-screen widget showing time, place and 'Sal en 15 min'). At -60 min: the route opens in-app with ETA. Inside the geofence ('llegado'): the compass/NearbyFinder takes the whole screen. Intensity rises with closeness, so the app is never loud on day -3."
  },
  {
   "name": "9. Peak-end: the remembering self keeps the reveal and the ending",
   "source": "Fredrickson & Kahneman (1993): peak and end explained 94% of variance in retrospective ratings. Kahneman's experiencing vs remembering self, and duration neglect (search results, incl. Wikipedia/Princeton). Caveat: weaker for diffuse day-long experiences, so it applies to bounded episodes like the café.",
   "rule_for_kith": "Design two moments with full craft. PEAK: the tap reveal (full-bleed FondoKith, name and photo appear, Haptics success, the shared `comunidad`). END: never drop the user onto a list after 'conectados'. Show a closing card ('Hoy has conocido a Marta en Café Pepe') with one tap to write 'qué me llevo' (saved on the Conexion), then a soft hint about the next week. For caducada or cancelled proposals, also end warmly ('La semana que viene, otra persona'). Never end on an error or an empty state."
  },
  {
   "name": "10. Pleasure fades after the event, so build reminiscence",
   "source": "Nawijn, Marchand, Veenhoven & Vingerhoets (2010), Applied Research in Quality of Life, 1,530 Dutch adults (abstract via EUR repository / ScienceDaily). Vacationers were happier before the trip, mainly from anticipation, but not after it. Bryant & Veroff (2007) 'Savoring': savouring has three tenses, anticipation, moment and reminiscence, with memory-building and sharing among the strategies (Frontiers in Psychology 2021 review, found in search).",
   "rule_for_kith": "Add 'Recuerdos' in Tus kith. A month after a Conexion, send a single, opt-in, local notification 'Hace un mes conociste a Marta en Café Pepe' that opens the memory card (place, date, pregunta, your 'qué me llevo' note) with a natural next action: presentar or volver a quedar. That action links back into presentaciones, so the fading after the event becomes a new beginning."
  },
  {
   "name": "11. A predictable weekly rhythm is anticipation you can count on (not a slot machine)",
   "source": "Combines Loewenstein (1987) savouring, Nawijn (2010) on pre-event happiness, and Kumar, Killingsworth & Gilovich (2014) 'Waiting for Merlot', Psych Science 25:1924. Waiting for experiences is more pleasant and less impatient than waiting for possessions (Cornell release, ScienceDaily).",
   "rule_for_kith": "Release the weekly propuesta at a fixed, known time (e.g. lunes 9:00, 'Tu kith de la semana llega el lunes'), with the next date visible after each cycle. This is anticipation without variable-ratio rewards. Frame everything as an experience ('tu café del jueves'), never as collecting contacts. No counters of connections as scores, and no leaderboards."
  },
  {
   "name": "12. Allow sharing the anticipation, without exposing anyone",
   "source": "Bryant & Veroff savouring strategies: sharing with others and 'building up' anticipation amplify positive affect (Frontiers 2021 conceptual analysis; Hidden Brain episode 'Make the Good Times Last', found in search).",
   "rule_for_kith": "Optional share card from the anticipation view, rendered in-app with ImageRenderer and shared through ShareLink: 'Tengo un café a ciegas el jueves · Kith', with the KithArtwork logo and a blue FondoKith style. It may show only day, neighbourhood and the shared community, never data about the other person. It is fully optional, so there is no pressure to share."
  },
  {
   "name": "13. The ethical line: anticipation, not anxiety",
   "source": "Berns (2006) on dread and Wilson (2005) on the pleasure paradox together: good uncertainty delights, while uncertainty about loss or being judged hurts. Kumar (2014): waiting with competition sours the experience.",
   "rule_for_kith": "Forbidden in the waiting flow: expiry countdowns used as pressure ('¡Caduca en 2h!'), streaks that break, 'X personas están mirando', and notifications more than once a day before day 0. A pending propuesta may show its week (semana) calmly. Every reminder needs an in-app off switch in Yo > Avisos. Notification copy is always a promise ('Nueva pista'), never a threat ('Vas a perder')."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Mirroring before matching (Winnicott: the mother's face as the first mirror; Kohut: mirroring selfobject need)",
   "source": "Winnicott 1967 'Mirror-role of Mother and Family in Child Development' (Playing and Reality, 1971) via therapyroute.com/article/the-first-mirror-by-a-robins (opened); Kohut self psychology summaries (en.wikipedia.org/wiki/Self_psychology; ro.ecu.edu.au/theses/1858)",
   "rule_for_kith": "The first thing a person sees after onboarding, and at the top of every proposal, is themselves as Kith understood them. Use their own words, taken from the Cita entries where del_otro=false. Example: 'Dijiste que buscas a alguien que haya levantado una seed. Te hemos escuchado.' Show this before the other person's Ficha. Never open the proposal with a score. Lead with the porque_para_ti sentence quoting the user. Put encaje_para_ti (0-100) one tap deeper, as a small bar."
  },
  {
   "name": "Being chosen must feel selective, not mass-produced (dyadic vs generalized liking)",
   "source": "Eastwick, Finkel, Mochon & Ariely 2007, 'Selective versus unselective romantic desire', Psychological Science 18:317-319. Opened Finkel & Eastwick, Current Directions PDF (faculty.wcas.northwestern.edu/eli-finkel/documents/CDir_FinkelEastwick_FINAL.pdf): unique, dyadic liking is reciprocated, while indiscriminate liking 'smacks of desperation' in romantic contexts. In platonic contexts both kinds are reciprocated.",
   "rule_for_kith": "Keep it at ONE proposal per week, and present it as chosen for this specific pair. The copy says 'Esta semana, de toda Claude Community Madrid, Kith te ha elegido a ti para esta persona, y a ella para ti.' Show both porque_para_ti and porque_para_el_otro side by side, so being chosen visibly runs both ways. Never show a carousel or 'more like this' list of proposals. Never tell either person how many people the other was matched with or rejected."
  },
  {
   "name": "Desire lives in the gap: keep a veil that the reveal resolves (Lacan: desire of the Other, objet a, 'Che vuoi?')",
   "source": "Hewitson, 'What does Lacan say about desire?', lacanonline.com (opened): 'Desire is always the desire of the Other'; 'desire... exists only to keep desire going'; the Other's desire is an enigma. Also the IEP entry on Lacan (iep.utm.edu/lacweb).",
   "rule_for_kith": "Use the blind Ficha as a designed veil, not a lack of data. Before the tap, show only role, level, sector, community and one verified quote of theirs. The blurred AvatarCiego slowly sharpens across the week: Monday a shape, the day before an initial-free silhouette, and on tap the full face. The one question the user can't answer, 'what does this person want from ME?', is answered on the card with le_aportas tags ('Le aportas: Fundraising, Producto'). That turns the Lacanian enigma into a motive to go, not into anxiety. The veil must NEVER be paid to remove (no 'reveal early' purchase)."
  },
  {
   "name": "The answer to 'Che vuoi?' must be mutual and confirmed before exposure (protect from unrequited wanting)",
   "source": "Lacan via lacanonline (opened). Williams' need-threat model: rejection threatens belonging, self-esteem, control and meaningful existence (Williams 2007, hendrix.edu PDF; PMC4449005).",
   "rule_for_kith": "Never tell anyone that the other person passed. A 'pasada' proposal resolves silently into 'Esta semana no ha cuadrado, la próxima viene otra'. It never says 'X ha dicho que no'. The 'match' state is the only moment either side learns about the other's choice. Animate it as a double reveal ('Los dos habéis dicho que sí'), with a Haptics success pattern and FondoKith(fondo: .match). That gives a pure reward with zero exposure to rejection."
  },
  {
   "name": "Belonging uncertainty: small cues of 'maybe I don't fit' have outsized effects; normalize them",
   "source": "Walton & Cohen 2007, 'A question of belonging', JPSP 92:82-96 (PDF opened and extracted). Being asked to list 8 friends who fit, which is hard, lowered sense of fit among people with belonging uncertainty. The intervention framed early social adversity as common and transient.",
   "rule_for_kith": "Never show counts that can feel low. No 'Tienes 0 kith', no empty grids, no 'others have 12 connections'. Tus kith with 0-2 people shows the next step instead: 'Tu primer café es el jueves'. When nadie_encaja is true or a meetup is cancelled, use normalizing, transient copy: 'A casi todos les pasa la primera semana. Kith sigue buscando para ti', plus when the next proposal is due. Cancelled meetups never reveal who cancelled; keep that contract rule."
  },
  {
   "name": "Secure base before exploration (Bowlby; Mikulincer & Shaver security priming)",
   "source": "Bowlby secure base / safe haven (simplypsychology.org/bowlby.html). Mikulincer & Shaver 2007, reply 'Reflections on security dynamics' (adultattachment.faculty.ucdavis.edu PDF): a secure base enables risky exploration such as entering new social situations. Security priming increases openness to out-groups and prosocial behaviour (Mikulincer 2001). Dual-function model (doi 10.3390/ijerph17218093).",
   "rule_for_kith": "Before the scary step (accept, go to the café, approach a stranger), activate a security cue. Show the shared community chip ('Los dos sois de Claude Community Madrid'), the verified sello, and a safety line ('Sitio público. Puedes cancelar sin dar explicaciones'). On meetup day, the in-app route (MapKit) and the compass screen show a calm, always-present Kith anchor: 'Estás a 4 min. Ella también va de camino'. Never show a countdown that pressures. Put cancel one tap away, with neutral copy and no guilt."
  },
  {
   "name": "Reliable holding beats intensity (Winnicott's 'good-enough' holding environment)",
   "source": "Winnicott on the holding environment and mirroring (taylorfrancis chapter on mirror role; changingminds.org/disciplines/psychoanalysis/theorists/winnicott.htm; Bahn paper via PMC9513407 search result)",
   "rule_for_kith": "Make the rhythm predictable, a ritual rather than a slot machine. The proposal always arrives at the same moment, e.g. Monday 9:00 Madrid, with one native notification: 'Tu kith de la semana está listo'. If the engine fails, demo/cache still delivers on time, so the holding never 'drops'. No random-interval rewards and no surprise push spam. At most these local notifications per week: proposal, match, meetup reminder (day before plus 1 h before), and post-coffee reflection."
  },
  {
   "name": "Capacity to be alone in the presence of another: the in-between space (Winnicott's potential/transitional space)",
   "source": "Winnicott, 'The Capacity to Be Alone' (1958) and 'Transitional Objects' (1953). Secondary sources: oro.open.ac.uk/75046, blog.oup.com/2017/03/winnicott-creativity-living-creatively, maxwell.vrac.puc-rio.br/58706 (search results)",
   "rule_for_kith": "Design the waiting days between match and coffee as a playful shared space, not dead time. Add a 'Antes del café' feature in a new file, e.g. Features/AntesDelCafe. Each person privately answers the icebreaker pregunta in 1 line. The answers are revealed to both only at tap, as part of the reveal. Neither sees the other's answer before. The space is shared but safe, which builds anticipation without exposure."
  },
  {
   "name": "Responsiveness = understanding + validation + caring (Reis & Shaver intimacy model)",
   "source": "Reis & Shaver 1988 via Visserman et al. 2022 (labsites.rochester.edu PDF) and PMC2891543 (search results): perceived responsiveness means the partner understands, validates and cares, and is central to intimacy.",
   "rule_for_kith": "Every Kith-to-user message should hit at least two of the three. Understanding means quoting their own words. Validation means naming what they bring: 'Lo que sabes de logística le ahorra meses'. Caring means attention to their real constraints: 'Lo hemos puesto a 6 min de ti, en tu franja de comida'. Apply this to proposal cards, the meetup suggestion (show minutos_a for you) and post-coffee screens. Avoid generic copy like '¡Nuevo match!'."
  },
  {
   "name": "The liking gap: people underestimate how much their new contact liked them, so close the loop",
   "source": "Boothby, Cooney, Sandstrom & Clark 2018, 'The Liking Gap in Conversations', Psychological Science 29:1742-1756 (pubmed 30183512; faculty.wharton.upenn.edu PDF). Epley & Schroeder 2014, 'Mistakenly seeking solitude', JEP:General (faculty.haas.berkeley.edu PDF): people predict talking to strangers will be worse than it is.",
   "rule_for_kith": "After the coffee, the valoracion step ('¿Te ha servido?') should also ask privately 'Una cosa que te llevas de esta persona' (optional, 1 line). Deliver it to the other person only if BOTH answered servido=true, as a 'Te ha dejado una nota' card in Tus kith. That counteracts the liking gap with true positive feedback and never sends negative or no-feedback signals. Before the first coffee, show the Epley finding as reassurance: 'Casi todo el mundo cree que la charla irá peor de lo que luego va'."
  },
  {
   "name": "Esteem is recognition of your particular contribution to a shared project (Honneth's third sphere)",
   "source": "Joel Anderson, translator's introduction to Honneth, The Struggle for Recognition (phil.uu.nl/~joel/research/publications/HonnethIntro.htm, opened): self-esteem comes from recognition of one's particular traits and contributions to shared goals, and what sets a person apart 'must be something valuable'.",
   "rule_for_kith": "Make giving visible and esteemed, not just receiving. In the profile (Yo), show 'Lo que has aportado': the le_aportas tags confirmed by people who said servido=true, and the introductions you made that got accepted ('Gracias a ti, Bruno y Carla se han conocido'). Introductions (presentaciones) are the main esteem loop. When a presentation you made turns into a coffee, send one warm notification and add a mark to your network constellation. Do NOT show rankings or leaderboards, since esteem in Honneth is about contribution, not comparison."
  },
  {
   "name": "Being introduced is being vouched for: protect the introduced person's consent and face (triadic recognition; Benjamin's mutual recognition/Third)",
   "source": "Jessica Benjamin, The Bonds of Love (1988) and Beyond Doer and Done To (2017), on mutual recognition and the Third (routledge.com product page; en.wikipedia.org/wiki/Jessica_Benjamin). Williams on ostracism (PMC4449005).",
   "rule_for_kith": "In presentaciones, Carla (te_presentan) sees WHO vouches for her first ('Ana cree que deberías conocer a Bruno') and only then why. That makes the introducer the warm secure base. Bruno (recibes) never learns if Carla declined: the card fades to 'Ana lo ha intentado; ahora no era el momento'. When Bruno 'se lo pide a Ana', Ana's button copy is a gift ('Presentarles'), not a duty, and Ana sees no badge or counter of pending requests."
  },
  {
   "name": "Rupture and repair, not perfection",
   "source": "Tronick still-face paradigm and the rupture-repair literature (scientificamerican.com blog 'Ed Tronick and the Still Face Experiment'; norland.ac.uk interview with Tronick; PMC3289403). The ~70% mismatch figure is unverified popular science, so use only the qualitative point: repair matters more than avoiding rupture.",
   "rule_for_kith": "Each failure state gets a repair action, not just an error. Cancelled meetup: 'Kith os vuelve a buscar hueco' with one tap to propose a new time to the same match. Missed tap or NearbyFinder lost: 'No pasa nada, decid hola en persona y tocad otra vez' with a fallback QR/code inside the app. Engine down: cached proposal plus 'Hoy te la traemos de la reserva'. Never use red error banners in the encounter flow. Use the calm night theme with a forward action."
  },
  {
   "name": "Shared good news amplifies the bond (capitalization, active-constructive responding)",
   "source": "Gable, Reis, Impett & Asher 2004, 'What do you do when things go right?' JPSP (pubmed 15301629; sas.rochester.edu PDF). Responding enthusiastically to good news predicts intimacy and well-being, more than support for bad news.",
   "rule_for_kith": "Add an opt-in 'Contarle algo bueno' action on each Tus kith card, e.g. a 1-line update a week or month later: 'Al final cerré la ronda'. The other person gets it with one-tap active-constructive replies ('¡Enhorabuena! Cuéntame cómo'), plus haptic and confetti-lite. This creates a healthy return loop driven by real value in place of an infinite feed, and keeps network ties alive beyond the first coffee."
  },
  {
   "name": "Ethical boundary: belonging hooks are powerful, so never weaponize the fear of exclusion",
   "source": "Williams' need-threat model (hendrix.edu Williams 2007 PDF; PMC4449005): even minutes of ostracism lower belonging, self-esteem, control and meaningful existence. Walton & Cohen 2007.",
   "rule_for_kith": "No streaks that break, no 'X people saw your profile', no 'you will lose your kith if you don't open', no expiring-proposal countdown in red. The weekly proposal's caducada state is described calmly ('La semana pasó; la nueva ya está aquí'). Every engagement loop must leave the user feeling more connected after closing the app than before opening it. Each new feature is checked against this test."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "1. Habits form from a stable context cue, not from motivation",
   "source": "Wendy Wood, interview in Behavioral Scientist 'Good Habits, Bad Habits' (opened): about 43% of daily actions repeat in the same context, and motivation and willpower were not the bottleneck. Wood & Rünger 2016, Annual Review of Psychology 67:289-314: habits are context-response links learned through repeated reward.",
   "rule_for_kith": "Make the weekly proposal a ritual with a fixed slot. It always arrives on the same weekday and at the same hour, which the user picks (default lunes 9:00), never at random. It always arrives with the same visual cue (the same envelope or sello animation, the same Haptics pattern, the same title 'Tu kith de la semana'). Engine/server: store `diaPropuesta` and `horaPropuesta` per user and release the weekly match only at that moment, served from the demo cache in DEMO=1. iOS: new Services/RitualSemanal.swift schedules a repeating UNCalendarNotificationTrigger for that slot. Never send the proposal from a background job at an arbitrary time."
  },
  {
   "name": "2. Fresh-start effect: start the week on a temporal landmark",
   "source": "Dai, Milkman & Riis 2014, Management Science, 'The Fresh Start Effect' (Wharton PDF, opened via search): goal-seeking behaviour (gym visits, 'diet' searches, goal commitments) rises after new weeks, months and birthdays, and freshness fades day by day through the week. Caveat from Koo et al.: an upcoming landmark can license slacking.",
   "rule_for_kith": "Default the proposal drop to Monday morning (Tuesday is the fallback). Any re-entry after a quiet week is framed as a new beginning, not as a gap. Copy: 'Semana nueva, café nuevo.' Never say 'Llevas 2 semanas sin…'. Do not show 'empieza el lunes' to someone who already has a pending action this week (Koo et al.'s loafing caveat); keep the current week's open item in front of them instead."
  },
  {
   "name": "3. Behavior = Motivation × Ability × Prompt, and the prompt type must fit the state",
   "source": "BJ Fogg, behaviormodel.org/prompts (opened), and Stanford Behavior Design Lab: Facilitator (motivated but blocked: make it easier), Spark (able but unmotivated: give a reason), Signal (both high: a light reminder). Keep the prompt simple and design one for the first step of each chain.",
   "rule_for_kith": "Each notification and banner has exactly one job and is typed by user state. SIGNAL: the meetup reminder, 'Tu café en Pino a las 10:00' (time and place only, as Recordatorios.swift already does). FACILITATOR: when a meetup is stuck in negotiation, a notification category with action buttons 'Me vale' and 'Otra hora' answered from the lock screen through UNNotificationCategory, without opening the app. SPARK: the proposal shows one line of mutual value ('Puede ayudarte con pricing; tú con hiring'), never a generic 'Tienes una propuesta'. Never send a Signal to a dormant user; for them, send nothing or one Spark that carries the concrete value."
  },
  {
   "name": "4. Friction decides more than willpower",
   "source": "Wood, Behavioral Scientist interview: people who succeed 'don't have much friction in their lives'. In her carrot-vs-M&M study, adding a small change that forced people to think flipped their behaviour. Fogg, Tiny Habits: shrink the behaviour until it is easy.",
   "rule_for_kith": "Accepting a proposal takes one tap. Scheduling is never free-form: the engine pre-proposes 2 concrete slots and a place, with the first preselected, so the user confirms instead of composing. Each screen holds at most one decision. Every leg of the day stays in the app: the MapKit walking route in Views/Ruta/, the compass, and the calendar through EKEventEditViewController shown in-app. An app switch to Google or Apple Maps breaks the context cue and is where people drop off. The whole meetup day must also work offline from the cache."
  },
  {
   "name": "5. Implementation intentions (if-then plans) turn intent into action",
   "source": "Gollwitzer & Sheeran 2006 meta-analysis (94 tests, more than 8,000 participants): d≈0.65 over goal intentions alone. Later domain meta-analyses find smaller effects (d≈0.3-0.5), which are still meaningful. James Clear, jamesclear.com/habit-stacking (opened): 'After [current habit], I will [new habit]'.",
   "rule_for_kith": "When both people accept, the confirmation screen writes the plan as a full if-then sentence. Example: 'El jueves a las 10:00 vas a Café Pino. A las 9:00 te avisamos, y al salir te llevamos andando (8 min).' It offers 'Añadir al calendario' (an in-app EventKit sheet with a travel-time alarm) and pre-loads the route. Server: include `plan` (a human sentence plus an ETA) in the meetup payload so the iOS app and the demo cache render the same text."
  },
  {
   "name": "6. Anchor the new habit to an existing routine (habit stacking)",
   "source": "Fogg, Tiny Habits ABC (Anchor, Behavior, Celebration), from Fogg's articles on TED Ideas and Nike and the Xavier University Tiny Habits guide; James Clear, habit stacking.",
   "rule_for_kith": "Onboarding asks one extra question, '¿Cuándo sueles tomarte un café?', with three chips: 'Al empezar el día', 'Después de comer', 'Al salir del trabajo'. That answer becomes both the proposal-drop time and the engine's default meetup franja (reuse Logic/Franjas.swift; the engine weights it). Because Onboarding/* is protected, ship the question as a standalone view in Features/Ancla/ and describe the one-line hook for the integrator."
  },
  {
   "name": "7. Reward must be immediate: celebrate within the dopamine window",
   "source": "Wood: 'That reward has to occur immediately', because the dopamine link between context and response is short-lived, and a delayed bonus will not build a habit. Fogg, TED Ideas 'power of celebration' (opened): the feeling of success he calls 'Shine' wires the habit in, and you should celebrate when you remember, while you act and right after you finish.",
   "rule_for_kith": "Every key action (accept, confirm meetup, 'He llegado', PeerLink tap, reveal) ends with feedback in under about 400 ms: a Haptics.success, a short animation on FondoKith, and one warm word ('Hecho.', '¡Ya estáis!'). Update the UI optimistically and never wait for the server before celebrating. After the reveal, the new person flies into 'Tus kith' and the counter ticks up right there. Celebrate the remembering too: when the user opens the app from the reminder, the first line is 'Ahí estás' and not a task list."
  },
  {
   "name": "8. Never punish a missed week: protect intact progress and make repair possible",
   "source": "Lally et al. 2010, European Journal of Social Psychology (UCL; BPS Research Digest): automaticity took a median of 66 days (range 18-254), and a single missed day did not hurt habit formation. Silverman & Barasch 2023, Journal of Consumer Research: highlighting a broken streak lowers further engagement, the drop is larger when people blame themselves, and repair weakens it.",
   "rule_for_kith": "Lead with cumulative progress ('9 cafés · 7 kith · 3 presentaciones'), which can never go down. If a weekly streak is shown, the user can mark 'Esta semana paso' in advance, which counts as a pause rather than a break and has no limit. A missed week is repaired by the next coffee ('Retomas donde lo dejaste'). There is no broken-streak screen, no red zero, no 'Has perdido tu racha', and no paid or ad-based repair. Engine: missed weeks never lower match priority."
  },
  {
   "name": "9. Notifications get a welcome when content and sender are valuable, few and predictable",
   "source": "Mehrotra et al., CHI 2016 'My Phone and Me' and UbiComp 2015 (UCL Discovery): acceptance depends mainly on content and sender, and even useful notifications disrupt. Fitz, Kushlev et al. 2019 (Computers in Human Behavior): batching notifications 3 times a day lowered stress, while no notifications at all raised anxiety. Pielot et al. 2014: about 63.5 notifications a day are linked to stress.",
   "rule_for_kith": "Set a hard notification budget outside a confirmed meetup day: at most 2 per week (the proposal drop at the user's anchor and 'Tu kith ha aceptado'). On meetup day: the 1 h reminder (exists), plus 'Tu kith ya ha llegado' only when geofence or Nearby confirms it. Set interruptionLevel .passive for network news (presentaciones, digests), .active for proposals and acceptances, and .timeSensitive only for 'ya ha llegado' on the day. Set threadIdentifier per meetup. Every body names a concrete value or fact and never uses re-engagement bait ('Te echamos de menos', 'No te lo pierdas'). Add per-type toggles in settings."
  },
  {
   "name": "10. Ask for notification permission at the moment of value",
   "source": "Apple HIG 'Managing notifications' and UserNotifications API guidance: request permission when a related feature is enabled rather than at launch; provisional authorization delivers quietly so people see the value first; limit frequency and keep promotions opt-in.",
   "rule_for_kith": "Keep the current rule (the prompt appears with the first confirmed meetup, in Recordatorios.swift). Add one step: when onboarding is sent, request .provisional so the first weekly proposal lands quietly in Notification Center. When the user accepts their first proposal, show an in-app pre-prompt in our style ('¿Te avisamos cuando tu kith acepte?' with 'Sí, avísame' / 'Ahora no'); only 'Sí' triggers the system prompt for full alerts. Never show the system prompt cold."
  },
  {
   "name": "11. A finite weekly arc with visible progress, not an infinite feed",
   "source": "Fogg: design prompts for each step of a behaviour chain. Wood & Rünger 2016: repetition in a stable sequence builds automaticity. Ethical line from the brief: no infinite manipulative feeds.",
   "rule_for_kith": "Home shows this week's arc as 5 steps: Propuesta → Aceptada → Quedada → Encuentro → Nuevo kith. The current step glows and has a single primary button. Between steps, show anticipation with a countdown ('Faltan 2 días para tu café'), plus a one-line teaser from the engine ('Le interesa lo mismo que a ti: producto B2B'). When the arc is complete, show a calm done state: 'Semana completa. El lunes, otro café.' That gives a natural, guilt-free stopping cue."
  },
  {
   "name": "12. Novelty and anticipation from genuine variety, not slot-machine randomness",
   "source": "Wood: habits need immediate reward, and enjoyment makes repetition easier. Fogg: the 'Shine' feeling. The ethical constraint in the brief rules out manufactured variable rewards. (Wood & Rünger 2016 was checked; I found no claim there about variable rewards, so this rule leans on genuine novelty rather than intermittent reinforcement.)",
   "rule_for_kith": "The weekly surprise is real: a new person chosen by the engine, with a reason the user can read on the reveal ('Por qué vosotros'). Engine (server/agents): never repeat a person, rotate sector and seniority so weeks feel different, and give the first 3 weeks the highest-confidence matches so early repetitions are rewarded (habits take about 2-3 months). Never fake scarcity ('solo hoy'), never invent another user's activity, and never send a fake 'alguien te ha visto'."
  },
  {
   "name": "13. Close the loop with a tiny reflection that makes the next week better",
   "source": "Fogg Tiny Habits: the 'tiny behavior' should take seconds and be followed by celebration. Wood: the rewarded response strengthens the context link.",
   "rule_for_kith": "About 2 h after the reveal (one local notification, .passive), ask '¿Qué tal con tu kith?' with 3 chips: 'Muy útil', 'Bien', 'No era para mí'. It takes one tap, followed by an instant 'Gracias. Lo tendremos en cuenta el lunes.' The answer goes to the engine as match feedback (a new field on the encuentro endpoint in shared/api.md; demo mode stores it locally). The next proposal's reason can cite it ('Como te gustó hablar de growth…'), which makes the user's action visibly pay off."
  },
  {
   "name": "14. Context changes open a window for new habits",
   "source": "Wood, Behavioral Scientist interview: a move or other life change disrupts old cues and opens a window to form new habits, and habits survive when the key cues carry over.",
   "rule_for_kith": "Detect context changes the app can see honestly: entering an event (EventView or Geocerca), a new city, a role change edited in the profile. At that moment, offer one optional extra ritual ('Estás en Builderbase: ¿un café a ciegas hoy aquí?'). Keep the core cues identical across contexts (same weekday, same proposal envelope, same haptic) so the habit travels with the user."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "La curiosidad nace de una brecha que la persona nota, no de ocultarlo todo (teoría de la brecha de información)",
   "source": "Loewenstein 1994, 'The Psychology of Curiosity: A Review and Reinterpretation' (Psych. Bulletin), leído en la reseña de PBS NOVA (pbs.org/wgbh/nova/article/how-to-stimulate-curiosity) y en Golman & Loewenstein, 'Information Gaps' (cmu.edu/dietrich/sds/docs/golman/golman_loewenstein_curiosity.pdf, texto completo extraído): 'a natural desire to fill an information gap... Uncertainty about such missing information is aversive, even if it doesn't matter what one might find.'",
   "rule_for_kith": "La Ficha de la propuesta nunca puede ser una tarjeta vacía con un '?'. Tiene que dar a la vez ingredientes concretos (rol neutro, nivel, sector, ciudad, distancia, los 2-3 porqués y la pregunta) y UNA pregunta explícita sin responder, a la vista: 'Te falta saber quién es. Lo sabrás al veros.' Esa brecha va escrita en una sola línea de texto dentro de la tarjeta (un hueco con forma de nombre, AvatarCiego) para que la persona la note. El resto se muestra con todo detalle."
  },
  {
   "name": "Curva en U invertida: la curiosidad sube con el conocimiento parcial y cae cuando ya se sabe casi todo",
   "source": "Kang, Hsu, Krajbich, Loewenstein et al. 2009, 'The Wick in the Candle of Learning' (Psychological Science 20(8); neuroecon.berkeley.edu y pubmed 19619181): la curiosidad sigue una U invertida respecto a la confianza y activa el caudado (recompensa anticipada); Loewenstein 1994: hace falta un 'priming' con información parcial.",
   "rule_for_kith": "Hay que dosificar la ficha para que la persona se sienta cerca de adivinar sin llegar a saberlo. La regla de producto es dar mucho contexto de valor (por qué os ayudáis) y nada de identidad. Si una pista dejaría adivinar a la persona con más del 50 % de probabilidad, el filtro de anonimato.ts la quita (ya lo hace con empresa e inicial). Una pista que no lleva a nada tampoco genera curiosidad, así que cada porqué tiene que ser específico ('Ha montado equipos de datos de 0 a 10'), no genérico ('Trabaja en tecnología')."
  },
  {
   "name": "Revelar en varias capas, no de golpe (efecto teasing)",
   "source": "Ruan, Hsee & Lu 2018, 'The Teasing Effect' (Journal of Marketing Research 55(4)); resumen en Chicago Booth Review (chicagobooth.edu/review/how-hook-customers-first-tease-them): crear una incertidumbre y resolverla poco después hace la experiencia más agradable que dar la respuesta directamente, aunque la gente, si puede elegir, pide la respuesta inmediata.",
   "rule_for_kith": "El revelado se diseña en la app como una secuencia corta y no se deja como opción. Primero, al aceptar ambos, se desbloquea una capa más ('Os une: producto B2B en Madrid'). El día antes llega una pista nueva y no identificativa ('Llegará con algo azul' o la respuesta a la pregunta). En el encuentro (NearbyFinder, la brújula, cada vez más cerca) suben la intensidad del háptico y el brillo. Con el tap de PeerLink aparecen el nombre y la foto, con una animación de 1-2 s (desenfoque que se aclara, Haptics.success). Nunca se ofrece un botón de 'ver ya quién es'. Cada capa debe llegar en un momento previsible."
  },
  {
   "name": "El tramo entre la pregunta y la respuesta debe ser corto. Lo que se alarga es la expectativa, no la duda",
   "source": "Ruan et al. 2018 (la incertidumbre de unos 12 s en los experimentos daba placer); Hsee & Ruan 2016, 'The Pandora Effect' (Psychological Science; APS y Chicago Booth Review): la incertidumbre sin resolver empuja a actuar compulsivamente y deja a la gente menos feliz; Golman & Loewenstein: la brecha es aversiva.",
   "rule_for_kith": "Está prohibida la incertidumbre abierta e infinita. Toda pista o revelado parcial lleva una fecha visible: 'Se revela el jueves a las 9:30, al veros'. El estado 'esperando a que acepte' tiene un plazo visible y luego se cierra con calma ('Esta vez no encajó: el lunes llega tu siguiente kith'), sin dejar a nadie días en vilo. Dentro de la app, cualquier micro-misterio (abrir una pista, girar la tarjeta) se resuelve en menos de 2 s. No hay notificaciones con el texto a medias ('Alguien te ha...') que obliguen a abrir la app."
  },
  {
   "name": "La espera saboreada vale más que la inmediata (utilidad anticipatoria)",
   "source": "Loewenstein 1987, 'Anticipation and the Valuation of Delayed Consumption' (Economic Journal 97; cmu.edu AnticipationDelayed.pdf): la gente pagaba más por un beso de un famoso dentro de 3 días que ahora mismo (savouring); Caplin & Leahy 2001, citados en Golman & Loewenstein.",
   "rule_for_kith": "Hay que convertir los días entre el 'sí' mutuo y el café en algo que se saborea, no en tiempo muerto. En la tarjeta de la quedada va una cuenta atrás tranquila ('Faltan 2 días'), un mini-mapa de la ruta con MapKit dentro de la app y un ritual de preparación opcional: '¿Qué le preguntarías?'. Ese texto se guarda y se ve tras el café. Un recordatorio local la víspera dice 'Mañana conoces a tu kith', con una pista nueva. Funciona porque la fecha es fija y llega una sola propuesta por semana: no hay que acortar a 'propuestas ilimitadas'."
  },
  {
   "name": "Solo buscamos la información que nos gusta imaginar (atención motivada / efecto avestruz)",
   "source": "Golman & Loewenstein, 'Information Gaps' (pdf extraído): 'people will seek information about questions they like thinking about and will avoid information about questions they do not like thinking about'.",
   "rule_for_kith": "La brecha tiene que tener una valencia positiva: hay que plantearla como '¿qué vais a aprender el uno del otro?' y no como '¿le gustarás?'. El copy enseña siempre primero el valor mutuo ('Puede ayudarte con... / Tú puedes ayudarle con...'). Nunca enseña un número de compatibilidad bajo ni nada que genere ansiedad social ('Te ha visto 3 veces'). Ya existe la regla de no revelar los rechazos y hay que mantenerla: cuando un misterio puede acabar en una mala noticia, la gente lo evita y abandona la app."
  },
  {
   "name": "La incertidumbre hace pensar más en la otra persona, y pensar en ella aumenta el atractivo",
   "source": "Whitchurch, Wilson & Gilbert 2011, '\"He loves me, he loves me not\": Uncertainty can increase romantic attraction' (Psychological Science 22(2); PubMed 21169522, nota de APS): la condición incierta fue la más atractiva, mediada por cuánto pensaban en la persona.",
   "rule_for_kith": "Lo que conviene mantener un poco incierto es QUIÉN es la persona, nunca SI la cita va a ocurrir ni si le importas. El misterio está en la identidad y la confirmación es certera: cuando ambos aceptan hay que decirlo claro y rápido ('Los dos habéis dicho sí'), con háptico de éxito. Hay que dar algo concreto en lo que pensar (la pregunta de la otra persona, '¿Qué te gustaría que te contara?'), porque eso es lo que convierte la incertidumbre en ganas. No se juega nunca con la ambigüedad sobre si aceptó: eso sería manipulación."
  },
  {
   "name": "Saber más no siempre gusta más: a ciegas, centrarse en lo que se comparte",
   "source": "Norton, Frost & Ariely 2007, 'Less is more: the lure of ambiguity' (JPSP 92(1)): más información sobre alguien redujo de media el agrado, porque la primera diferencia contamina la lectura del resto; réplicas posteriores mixtas (Horsham et al. 2025, Royal Society Open Science), así que hay que tomarlo con cautela.",
   "rule_for_kith": "Antes del café, la ficha enseña lo complementario y lo compartido (sector, objetivo, lo que busca y lo que ofrece) y no una biografía completa. No se muestra el CV, la empresa ni la universidad (ya lo prohíbe shared/api.md). Tras el revelado, la conexión enseña el perfil completo, pero encabezado por 'En qué os parecéis' (lo que generó el match). Así la primera impresión ancla en la similitud y no en una diferencia suelta."
  },
  {
   "name": "La curiosidad mejora la memoria de lo que se aprende mientras dura (circuito dopaminérgico e hipocampo)",
   "source": "Gruber, Gelman & Ranganath 2014, 'States of curiosity modulate hippocampus-dependent learning via the dopaminergic circuit' (Neuron 84(2); PMC4252494): en estado de curiosidad se recuerda mejor la respuesta y también la información incidental; el núcleo accumbens y la SN/VTA se activan con la curiosidad.",
   "rule_for_kith": "El momento del revelado es cuando más se graba lo que se ve, así que justo ahí va lo que queremos que recuerden: el nombre, la foto, una sola línea 'Pregúntale por...' y 'Os conocisteis en <sitio>, <fecha>'. Ese momento no se llena de botones ni de upsells. Tras el café, una tarjeta de recuerdo (Tus kith) repite esos mismos tres datos. Es un buen momento para pedir el repaso rápido ('¿Qué te llevas?'), porque la memoria está fresca."
  },
  {
   "name": "La caja misteriosa vale por la imaginación que despierta. Hay que abrirla y lo de dentro tiene que valer la pena",
   "source": "J.J. Abrams, 'The mystery box' (TED2007, ted.com/talks/j_j_abrams_the_mystery_box): 'mystery is the catalyst for imagination'; la caja que nunca abrió representa potencial. Clickbait: los titulares que prometen de más reducen la credibilidad (Northumbria; PMC8799425; PLOS ONE 2026).",
   "rule_for_kith": "Hay que prometer solo lo que la persona va a recibir. El revelado nunca puede quedarse por debajo de las pistas: las pistas salen del perfil real y del motor (Nova + Claude), no del copy de marketing. Nada de 'No vas a creer quién es'. Mejor 'Alguien que ya ha resuelto lo que tú estás resolviendo'. Cada caja se abre siempre: todo misterio de Kith tiene un final garantizado y con fecha, a diferencia de la caja de Abrams."
  },
  {
   "name": "Línea ética: nada de cajas de botín ni recompensas variables con pago o compulsión",
   "source": "Zendle & Cairns 2018, 'Video game loot boxes are linked to problem gambling' (PLOS ONE; eprints.whiterose.ac.uk/139116) y su réplica de 2019; Hsee & Ruan 2016 (efecto Pandora: la incertidumbre lleva a abrir aunque haga daño y reduce la felicidad); App Store Review Guideline 3.1.1 sobre loot boxes (probabilidades visibles).",
   "rule_for_kith": "El misterio de Kith es una persona concreta elegida por mérito, una vez por semana. Nunca debe ser un sorteo que se repite a demanda. No puede haber un botón de 'otra propuesta' ilimitado ni un 'agitar' que reparta personas al azar sin tope, ni nada que se pueda comprar para revelar antes, ni rachas que castiguen. Si existe la función de agitar o la de la sala de eventos, tiene que tener un tope diario visible y explicar por qué sale cada persona (los porqués), para que no sea una tragaperras."
  },
  {
   "name": "La cercanía progresiva funciona: la revelación mutua que va subiendo crea cercanía",
   "source": "Aron et al. 1997, 'The Experimental Generation of Interpersonal Closeness' (PSPB 23(4); stafforini.com y Greater Good Science Center, '36 questions'): las tareas de autorrevelación recíproca y creciente generaron más cercanía que la charla trivial; esperar gustarse o tener actitudes parecidas no tuvo efecto.",
   "rule_for_kith": "La revelación es mutua y simétrica: cada capa que tú ves, el otro también la ve de ti, al mismo tiempo, y se indica ('Ahora los dos sabéis...'). En la quedada se ofrecen 3 preguntas que escalan (de '¿En qué estás ahora?' a '¿Qué te gustaría que alguien te hubiera dicho hace 2 años?'), generadas por el motor según los porqués. Se muestran como cartas opcionales tras el revelado, dentro de la app y no como un chat infinito."
  },
  {
   "name": "Cerrar el ciclo y abrir el siguiente: cada resolución planta una brecha nueva con valor",
   "source": "Loewenstein 1994 y Golman & Loewenstein (la curiosidad necesita una pregunta activa; al resolverla, la atención se libera); Ruan et al. 2018 (el placer está en crear y resolver).",
   "rule_for_kith": "Después de cada revelado o café, la app cierra con una sensación de logro ('Ya son 4 kith: Laura, Pablo...', con la red creciendo en Tus kith) y abre UNA sola pregunta nueva con fecha: 'El lunes, tu siguiente kith. Kith ya está buscando a alguien de <sector deseado>.' O, mejor, una presentación: '¿A quién de tus kith le vendría bien conocer a Pablo?'. Así el bucle se basa en la expectativa, el progreso y la recompensa social. Hay que evitar un feed infinito: la sesión termina de forma natural y uno sale con ganas, no por culpa."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "1. Wanting and liking are separate systems: build both, judge by liking",
   "source": "Berridge & Robinson 2016, 'Liking, Wanting and the Incentive-Sensitization Theory of Addiction' (PMC5171207, opened): dopamine drives 'wanting' through 'large and robust neural systems'. 'Liking' runs on small, fragile hedonic hotspots, about 1 mm3 in the rat accumbens, and dopamine-depleted rats still 'like' sugar. Wanting can grow while liking stays flat or falls ('Addiction is not so much about satisfaction... as it is about wanting'). Berridge, Robinson & Aldridge 2009, 'Dissecting components of reward' (PMC2756052, search result).",
   "rule_for_kith": "Treat wanting (taps, opens) and liking (how good the coffee was) as two metrics, and only ship a mechanic if it raises liking. Liking should be the north-star metric: the post-coffee rating 'Valió la pena' plus the share of matches that end in a real coffee, not taps or sessions. Each new pull mechanic (badge, notification, animation) must trace to a better coffee or a better introduction. If a mechanic only raises opens, cut it, because that gap between wanting and liking is exactly the addiction pattern Berridge describes. Engine hook: in server/agents, log 'cafe_realizado' and 'valoracion' per match and report (liking per match) next to (opens per week) in the demo stats."
  },
  {
   "name": "2. Wanting comes in short pulses set off by cues: one clear cue, then rest",
   "source": "Berridge & Robinson 2016 (opened): wanting 'is often triggered in pulses by reward-related cues or by vivid imagery about the reward' and lasts seconds to minutes. Sensitized cue reactivity is the pathological version.",
   "rule_for_kith": "Every week has a small set of honest, meaningful cues, never a stream. (a) One proposal notification: 'Tu kith de esta semana ya está aquí'. (b) A reminder the day before the coffee. (c) A 'ya está cerca' haptic on the day. (d) A post-coffee prompt. Cap Kith-initiated notifications at 4 a week (Recordatorios.swift) and never re-cue a proposal already seen. Use vivid imagery as the cue rather than repetition: the proposal card leads with the 'por qué' line and the shared question (PropuestaMotor.porque_para_a / pregunta), so the person imagines the conversation."
  },
  {
   "name": "3. Prediction error: dopamine fires for better-than-expected, not for the expected",
   "source": "Fiorillo, Tobler & Schultz 2003, Science 299:1898 (full text read): dopamine neurons 'showed little or no response to fully predicted reward (P = 1.0)', and the reward response grew as probability fell (r2 = 0.97). Hollerman & Schultz 1998, Nat Neurosci (abstract): neurons code errors in both whether and when a reward arrives, with no response when it comes exactly on time. Schultz 2016 Nat Rev Neurosci 'two-component response' (abstract): a fast unselective salience burst, then a value-coding component.",
   "rule_for_kith": "Make the reliable parts dependable and silent, and put the delight in genuine surplus. Show the weekly proposal on a fixed, known moment, so trust lives in the timing and no dopamine is wasted on the timing. Put the 'better than expected' inside the content: each proposal card states one specific, unexpected overlap the engine found (a shared quote from citas[], a concrete 'te puede ayudar con...'), never generic text. The engine must check verificada and prefer specific reasons. At the reveal, show one fact the person did not know ('También estuvo en...'). Don't put a celebration animation on routine confirmations. Save confetti and strong haptics for real surprises: mutual accept, first coffee, someone introducing you."
  },
  {
   "name": "4. Cues absorb the reward: make the moment of acceptance the peak",
   "source": "Schultz (TD model, as in Fiorillo 2003 and Hollerman 1998, read): with learning, the phasic response moves from the reward to the earliest cue that predicts it, and it scales with that cue's predicted value (Fiorillo Fig. 2E).",
   "rule_for_kith": "Spend the biggest visual and haptic budget on the 'match' moment (both accepted), which is the earliest reliable predictor of the coffee. MatchView in Proposals is protected, so hand this to the integrator. A 'Los dos habéis dicho que sí' screen with Haptics success, the FondoKith bright background, and the meetup slot already filled in (Kith proposes place and time), so the cue carries a concrete, imaginable picture. The accept button should feel heavier than any other button: full width, accent, a 0.25 s press-and-hold fill with a rising haptic, not a plain tap. Committing then feels like a small ritual, and it also prevents mis-taps."
  },
  {
   "name": "5. Omission hurts: never let a predicted reward silently fail",
   "source": "Fiorillo et al. 2003 (read): when a probable reward did not arrive, 'neuronal activity was significantly suppressed', from -22% to -55% below baseline at P = 0.5, with deeper dips at higher expected probability.",
   "rule_for_kith": "Any failure of something the user was led to expect needs a soft landing and a replacement. If the other person declines or cancels, show no 'rechazado' state and no vanishing card. Say 'Esta semana no ha cuadrado. Kith ya está buscando a alguien para ti', and the engine queues proposerPara(id) immediately, not next week. The contract's nadie_encaja=true must map to a warm screen showing progress ('Tu comunidad crece: 3 personas nuevas esta semana') and the date of the next draw, never an empty list. Never promise a reward with certainty unless the engine has already secured it: say 'Kith está buscando' until the match exists, not 'Tu match llega el lunes'."
  },
  {
   "name": "6. Uncertainty sustains anticipation, so use honest mystery, not gambling",
   "source": "Fiorillo et al. 2003 (read): a sustained dopamine ramp between cue and outcome was 'maximal at P = 0.5... absent at P = 0.0 and 1.0'. Wilson, Centerbar, Kermer & Gilbert 2005 'Pleasures of uncertainty' (search summary): positive moods last longer when a pleasant event stays partly unexplained, and people wrongly predict they would prefer certainty. Bar-Anan, Wilson & Gilbert 2009 (Harvard DASH abstract, opened): uncertainty intensifies both positive and negative emotion.",
   "rule_for_kith": "Uncertainty is fine about who the person is (the blind coffee) and never about whether something good will happen or what the user must do. Keep identity hidden until the tap, which the contract already enforces (Ficha without name or company), and drip safe hints: one more trait of the Ficha unlocks the day before, then on arrival. Never use variable-ratio reward on the core loop: no random bonus matches, no slot-machine shuffles, no 'tira otra vez' to re-roll. Because uncertainty amplifies negative feelings too, keep logistics 100% certain: time, place and in-app route (MapKit) are always visible on the meetup card with a countdown."
  },
  {
   "name": "7. Anticipation is a product in itself: design the week as savoring",
   "source": "Loewenstein 1987, Economic Journal 97:666 (search summary and CMU PDF link): people would pay more for a kiss from a movie star in 3 days than immediately, which is 'savoring'. Van Boven & Ashworth 2007, JEP:General (PubMed abstract): anticipation evokes stronger emotion than retrospection. A 2025 replication found this only partially. Kumar, Killingsworth & Gilovich 2014, Psych Science 'Waiting for Merlot' (abstract): waiting for experiences is more pleasant than waiting for things. Knutson et al. 2001, J Neurosci (abstract): anticipating larger reward raises self-reported happiness and nucleus accumbens activity.",
   "rule_for_kith": "A 2-4 day gap between match and coffee is a feature, so fill it with savoring rather than nagging. Add a new 'Antes del café' card (a new file, e.g. ios/Kith/Features/Anticipacion/) shown on the meetup between confirmation and the day. It holds (a) the shared question from the engine as 'Piensa en esto', (b) one hint revealed per day ('Le gusta hablar de...'), and (c) a 'Qué te gustaría llevarte' note (max 140 characters) that Kith uses for the reveal. The countdown copy names the experience, not the deadline: 'En 2 días, café en Pez Tortilla'. Default the Kith-proposed slot to 2-4 days ahead when the calendar allows (engine/locales), not tomorrow."
  },
  {
   "name": "8. Goal gradient: show progress toward the next coffee, never punish a gap",
   "source": "Kivetz, Urminsky & Zheng 2006, J Marketing Research 43:39 (search summary): effort accelerates near the goal, and a 12-stamp card with 2 free stamps was completed faster than a 10-stamp card (illusory progress). Chicago Booth Review: purchase intervals shortened about 20% by the last stamp.",
   "rule_for_kith": "Visible progress, always counted toward something positive and never losable. Onboarding shows progress that starts above zero ('Ya tienes 2 de 5: tu perfil está casi listo'). The network view shows 'Tus kith' as a growing constellation with the next milestone ('Con 5 kith desbloqueas presentar a gente'), where the milestone gates a real capability, not a badge. No streak that breaks. If a week is skipped, the counter shows the total ('7 cafés') and never 'racha perdida'. Keep the progress ring on the meetup card (confirmada -> llegado -> conectados) so the day itself has a gradient: each step gets a slightly stronger haptic."
  },
  {
   "name": "9. Peak-end: the reveal and the goodbye are what gets remembered",
   "source": "Fredrickson & Kahneman 1993, JPSP (search summary): the peak and the end explained about 94% of the variance in global evaluations, and duration added little. Kahneman et al. 1993, Psych Science 'When more pain is preferred to less' (search summary).",
   "rule_for_kith": "Design two moments with care and keep everything else quiet and fast. PEAK: the reveal after the PeerLink tap. Name and face appear with a 1.2-1.5 s build (blur -> sharp, rising haptic pattern, a single strong 'success' at full reveal), plus the one engine-found reason they were matched. END: a closing screen after 'conectados', with the 30 s weekly review (POST /api/repaso) as 'Qué te llevas de hoy' and one concrete next step: 'Guarda su contacto' or 'Preséntale a alguien'. Never end the flow on a form, an error or a list. The last thing seen after each coffee is a warm, personal card that can be saved to Tus kith."
  },
  {
   "name": "10. Wanting without liking is the warning sign, so guard it in the product",
   "source": "Berridge & Robinson 2016 (opened): sensitized wanting can run 'in opposition to a cognitive desire or even unconsciously'. Behavioral addictions (gambling) follow similar sensitization, and Parkinson's patients on agonists develop compulsions without pleasure.",
   "rule_for_kith": "The ethical line built into the product: Kith tries to make people want the coffee, not the app. Rules: (a) The home screen ends. When there is nothing to do this week it shows the next date and 'Hasta el lunes', with no feed to scroll. (b) No pull-to-refresh on proposals: the draw is weekly and pulling changes nothing, so don't simulate a slot lever. (c) The weekly cap stays (the contract has 3 a week), framed as care: 'Pocas y buenas'. (d) Copy never shames: the decline button reads 'Esta semana no', at the same weight as accept, not 'No, prefiero no crecer'. This keeps App Store and judge trust and matches the founder's goal through real value."
  },
  {
   "name": "11. Timing is a signal: a dependable weekly rhythm with small surprises inside",
   "source": "Hollerman & Schultz 1998 (abstract): dopamine codes timing errors, and early or late rewards cause a response while on-time rewards do not. Combined with the Fiorillo 2003 finding that P = 1 rewards are 'fully predicted'.",
   "rule_for_kith": "Fix the rhythm: proposals land on Monday at 08:30 Madrid time (engine proponerSemana via cron, the server stamps semana 'YYYY-Www'), a reminder fires 24 h before each coffee, and the reveal happens only at the tap. Predictable timing builds the habit and the trust. Allowed surprises are positive and earned, never scheduled: an introduction from another kith can arrive any day ('Ana quiere presentarte a alguien'), which is a real social event and so a legitimate positive error. Never delay a proposal to create tension. If the engine is late, say so ('Tu kith llega en un rato') rather than staying silent."
  },
  {
   "name": "12. Buttons: make the cue state honest and the press rewarding",
   "source": "Synthesis of Schultz (the cue carries predicted value, and a fast salience burst comes before value coding, 2016 abstract) and Berridge (cues trigger wanting).",
   "rule_for_kith": "A button's look must predict its outcome accurately. Primary actions (Aceptar, Confirmar, Llegué) are accent and full width, with a press-down scale of 0.97 and a light haptic on touch-down (the fast salience burst). A medium or success haptic fires only when the server confirms (the value component). If the server fails, use a gentle error haptic and inline text, never a success then a rollback, because that is an omission dip. Disabled states explain why ('Se activa a 50 m'). Navigation actions (Cómo llegar, Brújula) open in-app views (the MapKit route and the NearbyFinder compass) with a matching transition, never an external app, so the cue keeps its promise of staying inside the experience."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "1. Variable-ratio is the slot machine: keep it away from the core loop",
   "source": "Skinner (1953), Ferster & Skinner (1957), as summarised in Lumen/UCF Psychology 'Reading: Reinforcement Schedules' (pressbooks.online.ucf.edu/lumenpsychology/chapter/reading-reinforcement-schedules/) and the Springer reference entry on the partial reinforcement extinction effect (link.springer.com/referenceworkentry/10.1007/978-1-4419-1428-6_276); behavioural momentum account in PMC3335979. Variable-ratio produces the highest response rate and the strongest resistance to extinction, so behaviour continues long after the value has gone. Skinner's own example was the gambling house.",
   "rule_for_kith": "No action in Kith returns a random payoff. Specifically: no pull-to-refresh or 'buscar otra vez' that might produce a new match, no shuffle or reroll of the weekly proposal, no gacha-style reveal of who it is, and no random bonus on tap. The weekly kith arrives on a fixed, announced schedule (engine cron, e.g. Monday 09:00 local), and opening the app more often never changes the odds. Any surprise lives in what the content is (who, and why this person), never in when or whether a reward appears. If randomised items are ever added, App Store 3.1.1 requires the odds to be disclosed. Simplest: have none."
  },
  {
   "name": "2. Announced fixed-interval cadence turns dopamine into anticipation (savouring), not compulsive checking",
   "source": "Schultz, Dayan & Montague (1997) 'A neural substrate of prediction and reward', Science 275:1593 (pubmed 9054347; gatsby.ucl.ac.uk/~dayan/papers/sdm97.html): dopamine neurons shift their firing from the reward to the cue that predicts it. Loewenstein (1987) 'Anticipation and the valuation of delayed consumption', Economic Journal 97:666: in his experiment people would pay more for a kiss from a film star three days away than for one right now, because anticipation (savouring) has value of its own.",
   "rule_for_kith": "Make the weekly rhythm a ritual people look forward to. The home screen has a calm countdown card, 'Tu próximo kith llega el lunes a las 9:00', shown as a filling FondoKith ring, never a red ticking timer. Reveal in stages across the week, each step carrying real information: Monday 'Alguien que sabe de pricing y busca a alguien como tú' (proposal with skills only), then after both accept 'Café el jueves 18:30 en ...' with a 'Faltan 2 días' card, then the face and name at the meetup. Default meetups to 2-5 days after acceptance, not the same day, so there is time to savour (and to prepare)."
  },
  {
   "name": "3. Prediction error: a broken promise hurts more than the reward pleased, so under-promise and surprise with genuine value",
   "source": "Schultz et al. 1997 (above): a reward better than expected raises dopamine, a fully predicted one does little, and an omitted one drops activity below baseline. The Harvard SITN piece 'Dopamine, Smartphones & You' (sites.harvard.edu/sitn/2018/05/01/dopamine-smartphones-battle-time) links that dip to disengagement.",
   "rule_for_kith": "Never announce something the engine might not deliver. If the Nova+Claude match falls below threshold (or DEMO cache is missing), the server must say so before Monday, with copy like 'Esta semana buscamos con calma: prefiero acertar.', and offer a real alternative (a presentación from an existing kith, or 'repasa a tus kith'). Pleasant surprises should be true, specific facts the engine found, e.g. after the reveal 'Os une algo: los dos habéis pasado por Glovo' or 'Marta ya ayudó a alguien con lo que tú buscas'. Send these immediately, never hold them back to time them. Engine: add a 'why you two' list of 2-3 concrete overlaps to every proposal payload so the client can show the surprise."
  },
  {
   "name": "4. Reinforce the valuable act, not the app open",
   "source": "Mobbin, 'Streaks are about losing: a study of 859 streak designs' (mobbin.com/blog/streaks-are-about-losing-a-study-of-859-streak-designs): most streaks count opens rather than progress, and Duolingo kept over 40% more people on a 7-day streak by lowering the bar to one lesson. Deci, Koestner & Ryan (1999) meta-analysis of 128 experiments, Psychological Bulletin 125:627 (pubmed 10589297): engagement-contingent tangible rewards reduce intrinsic motivation (d = -0.40).",
   "rule_for_kith": "Counters and celebrations attach only to real-world acts: a proposal accepted by both sides, a café actually held (confirmed by PeerLink tap or by both saying 'nos vimos'), a presentación that led to a meeting, a 'gracias' received. Nothing is awarded for logging in, opening a tab, scrolling or daily visits. Use no points or XP economy. 'Tus kith' shows a cumulative total ('12 cafés · 9 personas · 3 presentaciones'), never a count of consecutive days."
  },
  {
   "name": "5. Informational feedback, not controlling rewards (Self-Determination Theory)",
   "source": "Deci, Koestner & Ryan 1999 (above) and cognitive evaluation theory: unexpected, verbal, informational feedback does not undermine motivation, while controlling tangible rewards do. Ryan, Rigby & Przybylski (2006), 'The motivational pull of video games', Motivation and Emotion 30 (doi 10.1007/s11031-006-9051-8): engagement comes from satisfying autonomy, competence and relatedness.",
   "rule_for_kith": "Celebration copy describes impact rather than handing out prizes: 'Ayudaste a Marta con su ronda' beats '+50 puntos'. Badges, if any, are rare, unexpected, earned and descriptive ('Primer puente: presentaste a dos personas que ya han quedado'), shown once with a Haptics.success, and never shown as a locked grid that nags. Competence: a 'Tu red' map that grows as kith are added and shows which skills you now reach ('Ahora conoces a alguien de legal, diseño y ventas'). Relatedness: after each café both people can send a one-line 'gracias' that the other receives as a card. This is the strongest legitimate social reward in the product."
  },
  {
   "name": "6. Autonomy: every 'no' is respectable (no confirmshaming)",
   "source": "SDT autonomy need (Ryan, Rigby & Przybylski 2006). App Store Guidelines 5.1.1(iv) forbid trying to manipulate or force consent, and 2.5.18/3.1.2(a) forbid tricking users (developer.apple.com/app-store/review/guidelines/).",
   "rule_for_kith": "The proposal card gives 'Aceptar' and 'Esta semana no' equal visual weight; only the size and position follow the accent hierarchy. No guilt copy like 'No quiero crecer'. Declining asks one optional reason chip ('No me encaja el tema', 'No tengo tiempo', 'Ya la conozco') which feeds back into the engine. A 'Pausar Kith' toggle (1, 2 or 4 weeks) is reachable in one tap from Me. The pause has no penalty or reset, and the welcome back says 'Bienvenido de vuelta. El lunes tienes kith.' Notification permission is asked in context after the first accepted match ('¿Te aviso cuando Marta acepte?'), never on first launch."
  },
  {
   "name": "7. Forgiving rhythm instead of punishing streaks",
   "source": "Lally et al. (2010), 'How are habits formed', European Journal of Social Psychology, via UCL News (ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit): missing one opportunity did not materially affect habit formation, and the median time to automaticity was 66 days with a range of 18-254. The Mobbin study cites the Polivy & Herman 'what-the-hell' effect: a broken fear-based streak can end the habit entirely. Duolingo's own streak-research blog shows that slack and freezes improve retention.",
   "rule_for_kith": "If Kith shows a rhythm, it is weekly and tolerant: 'Ritmo: 5 de las últimas 6 semanas'. Never show 'racha perdida', a reset to 0, at-risk countdowns or red warnings. A skipped or paused week counts as neutral. The engine treats an explicit pause as not a miss. Copy after a gap: 'Retomamos cuando quieras', never 'Has perdido tu racha'."
  },
  {
   "name": "8. Goal gradient and endowed progress, used honestly and for finite goals",
   "source": "Kivetz, Urminsky & Zheng (2006), 'The goal-gradient hypothesis resurrected', Journal of Marketing Research 43:39 (business.columbia.edu): a 12-stamp coffee card with 2 stamps pre-filled was completed faster than a plain 10-stamp card, and effort accelerates near the goal. Nunes & Drèze (2006), 'The endowed progress effect', Journal of Consumer Research 32:504: artificial head starts increase persistence.",
   "rule_for_kith": "The onboarding progress bar starts already advanced by what the user truly has (name and photo from sign-in, or a Nova profile import), e.g. 'Ya tienes 2 de 6'. The last onboarding questions are the quickest ones (chips, not free text) so the end accelerates. Use one finite, chosen goal per season, e.g. 'Tu primer círculo: 5 kith', a ring in Tus kith that celebrates completion with a peak moment and then offers a new optional goal. Never use an endless meter. The pre-fill must reflect real data and must not be fabricated."
  },
  {
   "name": "9. Peak-end: design the peaks and the endings, because memory is built from them",
   "source": "Fredrickson & Kahneman (1993), JPSP, 'Duration neglect in retrospective evaluations' (bear.warrington.ufl.edu/.../fredr-kahneman-jpsp1993.pdf), and Kahneman et al. (1993), 'When more pain is preferred to less'. In a reanalysis, peak plus end explained about 94% of the variance in global evaluations. The rule applies to episodes with a clear beginning and end, and a meetup is exactly that.",
   "rule_for_kith": "Each café is an episode with a deliberate peak and end. Peak: the reveal when the PeerLink tap or proximity confirms you found each other, with a full-screen FondoKith bloom, name and photo, Haptics.success and one line of 'por qué vosotros'. End: about two hours later, a quiet in-app closure card asks '¿Qué os llevasteis?' (chips), offers a 'gracias' to the other person and suggests a presentación. Each app session also ends on a closure rather than a void: after acting on the week's task, show 'Todo listo. Nos vemos el lunes.' with the next anticipation card."
  },
  {
   "name": "10. Natural stopping points, no machine zone",
   "source": "Natasha Dow Schüll, 'Addiction by Design: Machine Gambling in Las Vegas' (Princeton UP 2012; press.princeton.edu/node/17683; Wikipedia summary): the 'machine zone' is designed around maximising time-on-device, is asocial, and players play to keep playing rather than to win. Schüll's 'ludic loop' extends this to feeds (empyre list, 2015).",
   "rule_for_kith": "Kith measures success by cafés held and introductions made, not by minutes spent. No infinite lists: every list has an end state ('Estás al día'), the weekly proposal is one card and not a deck to swipe, and 'Tus kith' is a finite, curated set. Do not autoplay the next thing after a celebration. Each heavy moment pushes the user outward to a real-world action (prepare the café, open the in-app route, write to an introduced person). The app should feel worth opening because something real happens there, not because it never ends."
  },
  {
   "name": "11. Notifications as honest, immediate cues tied to real events",
   "source": "App Store Review Guidelines 4.5.4: push must not be required for the app to work, and promotional push needs explicit opt-in plus an opt-out. Harvard SITN describes Instagram reportedly withholding likes and releasing them in bursts, which is a deliberate variable schedule to avoid.",
   "rule_for_kith": "Push only on events the user cares about, delivered the moment they happen and never batched for effect. The events: new weekly proposal (Monday, fixed time), the other person accepted ('Marta también quiere el café ☕' style without emoji, e.g. 'Marta ha aceptado. Elegid sitio.'), the meetup reminder (the evening before and 45 minutes before, with the in-app route), you are nearby (NearbyFinder), and a 'gracias' received. Ceiling of about 4 per week outside a meetup day. No 'te echamos de menos' re-engagement pushes and no promotional pushes without opt-in. A settings screen lets each category be toggled separately."
  },
  {
   "name": "12. Loss aversion only for true commitments to another person; no fake scarcity",
   "source": "Duolingo, 'How the streak builds habit' (blog.duolingo.com/how-duolingo-streak-builds-habit) openly uses loss aversion. The Mobbin study shows fear patterns (countdowns, threatened resets) drive opens rather than progress. App Store 2.3.1(a) forbids misleading claims.",
   "rule_for_kith": "The only deadlines are real reciprocity: 'Marta respondió; espera tu respuesta hasta el jueves' when the engine truly reassigns after a timeout. The server must enforce the same expiry the UI shows, and the copy says why (another person is waiting). Never use 'solo quedan X plazas', fake demand counters ('23 personas vieron tu perfil'), or loss-framed copy about the user's own value. Loss framing is allowed only for protecting a promise ('Si no puedes, avisa a Marta: un toque y reprogramáis'), and an in-app one-tap reschedule must exist so the honest exit is easy."
  },
  {
   "name": "13. Keep effort per reward constant and small (avoid ratio strain)",
   "source": "Reinforcement-schedule literature (Lumen/UCF chapter; PMC3926907 on trial versus time accounts): when the response requirement rises too fast, responding collapses (ratio strain). Mobbin and Duolingo: lowering the bar from the full daily goal to one lesson raised 7-day streak retention by more than 40%.",
   "rule_for_kith": "Every step of the loop costs one tap or one short choice and stays inside the app. Accept is one tap. Choosing a place and time is chips with 3 engine-suggested slots and places (the engine can propose venues halfway between both people). The route is in-app MapKit with no external app. Calendar uses an EventKit add sheet. Finding each other uses the in-app compass and PeerLink. Thanks is one tap plus an optional line. Never add steps such as mandatory reviews or long feedback forms in order to unlock the next proposal (App Store 3.2.2(x) also forbids forcing ratings)."
  },
  {
   "name": "14. Honest open loops (Zeigarnik), one at a time, closable in-app",
   "source": "Mobbin study (Zeigarnik effect: unfinished tasks stay active in memory, and near-complete rings create open loops). Combined with the SDT competence need.",
   "rule_for_kith": "The home screen shows at most one 'next step' card that reflects a real pending action, e.g. 'Falta elegir hora con Marta', 'Mañana: café a las 18:30 · Ver ruta', or 'Dile gracias a Marta'. Completing it closes the loop with a small haptic and a check, and the card is replaced by the anticipation card. Do not manufacture artificial incomplete rings or 'profile 87% complete' nags for data the product doesn't need."
  },
  {
   "name": "15. Variability that is natural (people) is fine; variability that is engineered (timing, odds) is not",
   "source": "Nir Eyal's 'variable rewards of the tribe' idea as critiqued by Harvard SITN, contrasted with Schüll: unpredictability of social contact is intrinsic to human interaction. The danger is engineered schedules detached from value.",
   "rule_for_kith": "Kith's legitimate source of delightful variety is that every week brings a different, real person chosen for fit. Lean into that: richer 'por qué vosotros' explanations, a pre-café 'tema para romper el hielo' generated by the engine from both profiles, and a post-café 'quién más debería conocer a Marta' presentación suggestion. Never vary reward timing, match quality or notification timing on purpose to drive opens. Engine and server should log and expose only deterministic weekly scheduling (testable in npm run test:motor, e.g. assert no rematch endpoint returns a new proposal within the same week)."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Autonomía 1: elegir de verdad, siempre con una salida digna",
   "source": "Ryan, Rigby & Przybylski 2006, 'The Motivational Pull of Video Games', Motiv Emot 30:347 (full PDF read): autonomy rises with 'choice over tasks and goals' and falls with 'events that diminish a sense of choice'. Peters, Calvo & Ryan 2018 METUX, Frontiers in Psychology 9:797 (opened): interfaces should 'offer options and choices over use'.",
   "rule_for_kith": "Each weekly proposal (Propuesta) gets two buttons of equal size and weight: 'Me apetece' (Theme.accent, filled) and 'Esta semana no' (kithGlass, same height, never a grey text link). No confirmshaming copy and no 'Are you sure?'. A 'pasada' proposal shows one line, 'Vale. Kith aprende de esto', plus an optional reason chip (no encaja / no tengo tiempo / ya lo conozco) that feeds the engine. Do not make the reason mandatory."
  },
  {
   "name": "Autonomía 2: explicar el porqué (rationale), no ordenar",
   "source": "Reeve 2009 and Reeve & Cheon 2021, Educational Psychologist (selfdeterminationtheory.org PDF, found by search and summarised there): autonomy-supportive behaviour means explanatory rationales, informational rather than pressuring language, and accepting negative feelings.",
   "rule_for_kith": "Every request the app makes carries one short 'para que' line in Spanish: permission prompts ('Para encontraros en el café sin enseñar tu ubicación a nadie'), Recordatorios ('Te aviso 1 h antes para que llegues sin prisa'), repaso semanal ('30 s para que la próxima persona encaje mejor'). Ban 'debes', 'tienes que', 'no te lo pierdas' and 'última oportunidad' from copy. Use invitations instead: '¿Te apetece…?', 'Cuando quieras'."
  },
  {
   "name": "Autonomía 3: el usuario manda en el ritmo (volición sobre frecuencia)",
   "source": "Deci, Koestner & Ryan 1999, Psychological Bulletin 125:627 (full PDF read): engagement-contingent rewards undermined free-choice intrinsic motivation (d = -0.40), as did completion-contingent ones (d = -0.36). METUX: engagement is not wellbeing, and 'too much engagement can crowd-out healthy activities'.",
   "rule_for_kith": "Add a 'Tu ritmo' control (new Feature file) with options 'Un café a la semana', 'Cada dos semanas' and 'Pausa' (with a resume date). It maps to PUT /api/yo next to disponibilidad. A pause never deletes anything, and coming back says 'Bienvenido de vuelta. Tu red sigue aquí'. Never use punishing streaks or 'pierdes tu racha'. If progress is counted, count cumulative things that never reset (cafés tomados, personas presentadas)."
  },
  {
   "name": "Autonomía 4: personalización = propiedad",
   "source": "METUX 2018 (opened): personalisation creates a sense of ownership at the interface sphere. Ryan et al. 2006: designs that 'respond dynamically to an individual's choices without constraining or anticipating them'.",
   "rule_for_kith": "Let the user edit what they look for and offer (busca/ofrece chips) and their 'regla' from the profile at any time, and show the effect immediately: 'Con esto, la semana que viene Kith buscará entre N personas' (from candidatos). On the match card, a button 'Ajustar lo que busco' opens that editor instead of a dead-end 'no me interesa'. Let people pick the meetup place among GET /api/locales on an in-app MapKit map (no Google Maps hand-off), with Kith's suggestion preselected but changeable."
  },
  {
   "name": "Competencia 1: feedback informativo, no evaluativo",
   "source": "Deci, Koestner & Ryan 1999 (full PDF read): positive feedback enhanced free-choice behaviour (d = +0.33) and interest (d = +0.31). The same paper warns that praise given in a controlling way can undermine motivation. The CET summary on selfdeterminationtheory.org/theory (opened) says competence support fosters intrinsic motivation.",
   "rule_for_kith": "After each meetup, the valoración (POST /conexiones/:id/valoracion) gets specific, informational feedback rather than generic praise: 'Le ayudaste con [teAporta/leAportas tema]. Eso es justo lo que Bruno buscaba'. Never use 'Buen trabajo!' or scores out of 10. In the network view, show what each kith gave and received (the topics), not a number of contacts."
  },
  {
   "name": "Competencia 2: controles intuitivos y reto óptimo en el día del encuentro",
   "source": "Ryan, Rigby & Przybylski 2006 (full PDF read): intuitive controls predicted in-game competence and autonomy, and with them presence and immersion. METUX: optimal challenge, since a task 'too easy' or 'too hard' stops satisfying.",
   "rule_for_kith": "Make the meetup day a guided flow with one primary action per screen (Ruta → Llegué → Buscar → Tap → Reveal). Each screen has a single huge button and the next step visible ('Paso 2 de 4'). The in-app compass and MapKit route must work in one tap from the meetup detail, never through a sheet of options. If NearbyFinder fails, offer the fallback right there ('Enséñale esta pantalla': a shared colour or word) so the user is never stuck feeling incompetent."
  },
  {
   "name": "Competencia 3: prepararte te hace sentir capaz (anticipación con contenido)",
   "source": "Peters, Calvo & Ryan 2018 (opened): competence comes from 'opportunities for learning' and removing obstacles to self-chosen goals.",
   "rule_for_kith": "Between match and meetup, add a 'Prepara tu café' card (new Feature) built from the Propuesta: three conversation openers generated from porqueParaTi, porqueParaElOtro and pregunta; 'Lo que tú le puedes aportar' (leAportas); and a 1-line goal the user writes ('Quiero salir sabiendo…'). After the reveal, show that goal back with 'Lo conseguiste?' (yes / en parte / no). This creates anticipation through value, not through countdown pressure."
  },
  {
   "name": "Relación 1: conexión real, no consumo pasivo",
   "source": "METUX 2018 (opened): 'simply tacking on social features… is not necessarily advisable'; favour communication over passive engagement (Burke et al.). Sheldon, Abad & Hinsch 2011, JPSP 100:766 (abstract via search): feeling disconnected drives use and actual connecting rewards it. Use driven by disconnection does not fix it.",
   "rule_for_kith": "Kith must not have a feed, an infinite scroll or a people catalogue. Every surface ends in a concrete human action: accept a coffee, confirm a time, present someone, write a thank-you. The home screen shows 'Tu próximo café' (or 'Kith está buscando a tu persona: el lunes la tienes'), not a list to browse. Measure success as cafés that happened and valoraciones 'me sirvió' (servido = true), not minutes in the app."
  },
  {
   "name": "Relación 2: reciprocidad visible (ayudar y ser ayudado)",
   "source": "Martela & Ryan 2016, J Personality 84:750 (abstract via search): beneficence, the sense of having a positive impact, predicts wellbeing independently of the three needs. Weinstein & Ryan 2010, JPSP 98:222 (abstract via search): autonomous helping improves wellbeing for both helper and recipient, and recipients feel more gratitude toward autonomous helpers.",
   "rule_for_kith": "Show both directions on every match card with equal visual weight: 'Te puede ayudar con…' (teAporta) and 'Tú le puedes ayudar con…' (leAportas). After a connection, a 'Huella' section in Tus kith lists who you helped and how ('Ayudaste a 3 personas con pricing'). Add a one-tap 'Dar las gracias' note (short text, delivered in-app) a day after the meetup. Presentaciones stay opt-in for the presenter ('¿Te apetece presentarles?'), never automatic, because forced helping loses its benefit."
  },
  {
   "name": "Relación 3: gratitud y cierre del ciclo",
   "source": "Weinstein, DeHaan & Ryan 2010, Motivation and Emotion (abstract via search): gratitude mediates recipients' closeness to autonomous helpers.",
   "rule_for_kith": "When someone you presented has their coffee (connection with origen presentación), notify the presenter with a warm, informational message: 'Bruno y Carla se tomaron el café que propusiste'. This is the strongest legitimate reason to send a notification because it is real social reward, not bait. Batch it as one notification, with nothing promotional attached."
  },
  {
   "name": "Recompensas: inesperadas e informativas, nunca contingentes al uso",
   "source": "Deci, Koestner & Ryan 1999 (full PDF read): expected tangible rewards undermine intrinsic motivation. Unexpected rewards showed no undermining (d = 0.12), and task-noncontingent rewards had no effect.",
   "rule_for_kith": "Celebrations (haptics, the Sellos stamps, reveal animations) fire after meaningful milestones and are not announced in advance as goals: first coffee, first presentation accepted, someone saying 'me sirvió'. No points, no levels, no badges for opening the app, and no 'acepta 3 propuestas para desbloquear'. Keep the delight in the reveal moment and the Haptics.* there. That is the variable, genuine surprise of who the person is."
  },
  {
   "name": "Notificaciones como servicio, no como anzuelo",
   "source": "METUX 2018 (opened): frequent checking (email) raised stress, and a phone's presence lowers the quality of face-to-face interaction. Lancaster fitness-app experiment (eprints.lancs.ac.uk 236648, via search): competition-based gamification increased stress, self-exploration framing reduced it.",
   "rule_for_kith": "Use a maximum of about 4 notification types, each tied to a real event: 'Tu persona de la semana' (Monday, once), 'El otro ha aceptado: elegid hora', 'Tu café es en 1 h' (with in-app route), and 'Te presentaron a alguien'. No re-engagement nudges ('Hace días que no entras'). Show these settings in a native 'Avisos' screen with a clear why per type. During the meetup, after the reveal, the app says 'Guarda el móvil, disfruta' and dims, because protecting the real conversation is part of the value."
  },
  {
   "name": "Internalización: que Kith encaje con los valores del usuario (OIT)",
   "source": "selfdeterminationtheory.org/theory (opened): extrinsic motivation becomes more autonomous as it is internalised (identified, then integrated), and autonomy and relatedness support drive internalisation. METUX: highly autonomous extrinsic motivation is nearly as beneficial as intrinsic.",
   "rule_for_kith": "In onboarding, ask one value question ('¿Para qué quieres conocer gente?': aprender, ayudar, encontrar socio, cambiar de sector) and reuse that answer in later copy ('Esta semana, alguien que te ayuda a cambiar de sector'). Mirror the user's own 'regla' back to them on the proposal so the motivation reads as theirs ('Dijiste: solo gente que construye'). Networking framed as a personal value internalises better than networking framed as an app obligation."
  },
  {
   "name": "Aceptar el 'no' y el sentimiento negativo",
   "source": "Reeve 2009 and Reeve & Cheon 2021 (via search): acknowledging negative affect is one of the three manipulated autonomy-supportive conditions.",
   "rule_for_kith": "Cancelling (POST /quedadas/:id/cancelar) and 'nadie_encaja' weeks get warm, non-blaming copy: 'Pasa. Lo dejamos para otra' and 'Esta semana nadie encaja del todo. Prefiero no hacerte perder un café'. Show the next real step (date of next proposal) and nothing else. Never show guilt counters ('Has cancelado 2 veces'). After a 'no me sirvió' valoración, ask 'Qué faltó?' with chips, and say the engine will use it."
  },
  {
   "name": "Medir bienestar, no solo engagement (esfera Life)",
   "source": "Peters, Calvo & Ryan 2018 METUX (opened): a technology can satisfy needs in one sphere and frustrate them in another, which is how addictive designs emerge. Wellbeing claims must be measured at the Life sphere.",
   "rule_for_kith": "For the business pitch and the engine, use cafés that happened, the 'me sirvió' rate and help given in both directions as the north-star metrics, not DAU or session time. Add an optional monthly 2-question check-in ('Este mes, ¿Kith te ha acercado a alguien útil? / ¿Te ha quitado tiempo?'). This keeps the 'addictive' goal on the ethical side and is a credible answer to 'why people come back' for the judges."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Three levels, three jobs (Norman: visceral / behavioural / reflective)",
   "source": "Norman, Emotional Design (2004), https://en.wikipedia.org/wiki/Emotional_Design ; https://www.nngroup.com/videos/3-levels-emotional-processing/ (NN/g notes a product that wins affection can lose it by letting the user down, e.g. Nest)",
   "rule_for_kith": "Check every screen on all three levels before merging. Visceral: in the first second it shows one bright FondoKith colour field, one focal object (a face silhouette, the KithArtwork mark or a single number) and no more than one primary button. Behavioural: the main action finishes in at most 2 taps with an answer in under 100 ms (Haptics plus optimistic state), and nothing fails silently. Reflective: each flow ends with a line the user would repeat about themselves, such as 'Has ayudado a 3 personas este mes' or 'Tu red creció con Marta', never with a vanity metric. A screen that is beautiful but breaks behaviourally (for example a route that sends you to Google Maps, or an accept button with no feedback) fails the reflective level. Keep everything inside the app."
  },
  {
   "name": "Beauty is judged in ~50 ms and shapes perceived usability (aesthetic-usability effect)",
   "source": "Lindgaard et al. 2006, Behaviour & IT 25(2) https://tandfonline.com/doi/abs/10.1080/01449290500330448 ; Kurosu & Kashimura CHI'95 https://chi1995.chistatic.hosting.acm.org/proceedings/shortppr/mk_bdy.htm ; Tractinsky et al. 2000 https://mycourses.aalto.fi/pluginfile.php/1645430/mod_folder/content/0/Tractinsky%20%282000%29.pdf",
   "rule_for_kith": "Treat the first frame of every screen as the product. No spinner or blank state on first paint: render the demo or cached proposal right away and refresh it in the background (DEMO cache keeps this offline). Skeletons use the same glass shapes as the final card, so the 50 ms impression is already the final layout. Spend the most polish on the 4 first-frame screens: Welcome, weekly Propuesta, Quedada day/route, Reveal. A caveat from the review literature: beauty does not hide real usability failures over time, so this does not excuse broken functions."
  },
  {
   "name": "Processing fluency feels like beauty",
   "source": "Reber, Schwarz & Winkielman 2004, PSPR 8(4) 364-382 https://pages.ucsd.edu/~pwinkielman/reber-schwarz-winkielman-beauty-PSPR-2004.pdf ; https://en.wikipedia.org/wiki/Processing_fluency_theory_of_aesthetic_pleasure",
   "rule_for_kith": "Make everything easy to process. Strong figure-ground contrast (white type on Theme.accent/noche, never grey on blue). Symmetric, centred hero compositions. One type ramp only (kithDisplay for the one hero line, kithTexto for body), no more than 3 sizes per screen. Repeat the same card anatomy (avatar or silhouette, name, one 'te puede ayudar con…' line, one 'tú le puedes ayudar con…' line) on Propuesta, Quedada, Tus kith and Presentaciones, so each new screen is pre-learned (repetition and prototypicality add fluency). Copy goes up to 12 words per line, one idea per sentence, with the verb first: 'Acepta el café', 'Ve hacia Marta'. Priming: name the next screen before the user reaches it ('Ahora, dónde quedáis') so it arrives already expected."
  },
  {
   "name": "Unity in variety and MAYA: familiar skeleton, one surprising detail",
   "source": "Hekkert 2006 'Design aesthetics: principles of pleasure in design' https://pure.tudelft.nl/ws/portalfiles/portal/54686438/Hekkert_P._Design_aesthetics_principles_of_pleasure_in_design.pdf ; Berghman & Hekkert 2017 https://repub.eur.nl/pub/99004 (unity-in-variety has the strongest effect)",
   "rule_for_kith": "Each screen gets a strict shared system (unity): the same glass, radius, spacing and blue. It also gets exactly ONE element of variety that is new or alive (variety, 'most advanced yet acceptable'): a metaball fusion when two people accept, the compass needle made from the Kith 'i' drop, the route line drawn in Theme.accent with a gentle pulse on MapKit. Use native iOS patterns (sheets, swipe-back, MapKit, EventKit) so it stays acceptable, and put the brand only in the skin. Never invent a gesture where a system one exists."
  },
  {
   "name": "Maximum effect for minimum means",
   "source": "Hekkert 2006 (principle 1), same PDF; Apple HIG Motion https://developer.apple.com/design/human-interface-guidelines/motion",
   "rule_for_kith": "One hero moment per flow, not confetti everywhere. The budget: a single spring (about 0.35 s, low bounce) plus one Haptics.success at the true climax (mutual accept, reveal, a new kith added). Everything else stays at 0.2 s or less with opacity or scale only. Repeated actions (opening tabs, scrolling Tus kith) get no celebration, per the HIG: animate less for frequent interactions. Respect accessibilityReduceMotion by replacing the morph with a crossfade and keeping the haptic."
  },
  {
   "name": "Curves feel safe, sharp angles signal threat",
   "source": "Bar & Neta 2006, Psychological Science https://pubmed.ncbi.nlm.nih.gov/16913943/ ; Bar & Neta 2007 amygdala fMRI https://canlab.unl.edu/sites/unl.edu.cas.psychology.cognitive-and-affective-neuroscience/files/media/file/BarNetaNeuropsych2007.pdf ; Leder 2011 caveat https://journals.sagepub.com/doi/10.1068/p6845",
   "rule_for_kith": "Meeting a stranger is a mildly threatening situation, so remove all sharp geometry from it. Buttons are capsules, cards use continuous corners of 24 or more, and the route polyline uses round caps and joins with smoothed corners. Use the metaball or drop language for the proximity indicator, never radar spokes or crosshairs, and keep warning icons out of the encounter flow. Sharp or angular accents only on neutral data (dates, a chip)."
  },
  {
   "name": "Positive affect broadens thinking; stress narrows it",
   "source": "Norman 2002 'Emotion & Design: Attractive things work better' https://jnd.org/emotion-design-attractive-things-work-better/ ; review https://pmc.ncbi.nlm.nih.gov/articles/PMC4577531/",
   "rule_for_kith": "Use two modes. Relaxed screens (Propuesta, Tus kith, Presentaciones) can be playful and exploratory, with animated FondoKith and rich detail. Stress-moment screens (the day of the quedada: the route, 'llego tarde', finding the person) switch to focus mode: big type, a single number (metres, minutes), a high-contrast still background, no decoration, and primary actions reachable with the thumb. Norman: under stress the design must be usable without thinking. Add a calm 'Avisar: llego en 5 min' one-tap action inside the route view, so the anxious moment has an exit inside the app."
  },
  {
   "name": "Peak-end: design the climax and the last frame",
   "source": "Kahneman et al. 1993 https://ius.uzh.ch/dam/jcr:5ae9adc9-61ec-4174-b37c-4b752f36c23b/Kahnemann%20et%20al.%20-%20When%20More%20Pain%20is%20Preferred%20to%20Less%20(1993).pdf ; NN/g https://www.nngroup.com/articles/peak-end-rule/",
   "rule_for_kith": "The memory of a week in Kith is the peak (the reveal when you find each other) plus the end (what happens after the coffee). Peak: the reveal should be the most crafted moment in the app: proximity haptics that grow stronger as you approach (HapticsEncuentro), a metaball fusion, the name, then 'Ya os conocéis'. End: after the coffee comes a 10-second ritual: 'Qué tal con Marta?' with 3 big emoji-free choices, then 'Marta ya es tu kith' and the card flying into Tus kith, plus the teaser 'Tu próximo café llega el lunes'. Never end a flow on a form, a spinner or an error toast. If something fails, end on a warm recovery line and an undo."
  },
  {
   "name": "Anticipation is part of the pleasure (reflective level over time)",
   "source": "Norman 2004 reflective level (memory, self-image) https://en.wikipedia.org/wiki/Emotional_Design ; Desmet 2012 'Faces of product pleasure' (hope and anticipation among 25 positive emotions) https://ijdesign.org/index.php/IJDesign/article/view/1190",
   "rule_for_kith": "The weekly cadence is a feature, not a limit: a visible but honest countdown ('Tu kith de esta semana se está eligiendo · lunes 9:00'). Show a progressive, truthful hint of why the person was chosen, such as 'Alguien que ya ha escalado un equipo de 5 a 50', before the name. Use local native notifications (Recordatorios) at 3 real moments only: new proposal, the day before the quedada, 30 min before with the in-app route. No fake urgency, no 'quedan 2 plazas' and no expiring timers designed to cause FOMO."
  },
  {
   "name": "Fine-grained positive emotions, not generic 'delight'",
   "source": "Desmet 2012, IJDesign 6(2) https://ijdesign.org/index.php/IJDesign/article/view/1190 ; Desmet & Hekkert 2007 Framework of Product Experience https://ijdesign.org/index.php/IJDesign/article/view/66",
   "rule_for_kith": "Assign one target emotion per moment and design copy, motion and haptics for it. Proposal: curiosity/hope ('Alguien te puede abrir una puerta'). Mutual accept: joy plus a little pride ('Los dos habéis dicho sí'). Route: confidence and calm. Reveal: surprise and warmth. After the coffee: gratitude ('Dale las gracias a Marta' as a one-tap thank-you note sent inside the app). Presentaciones: admiration and generosity ('Has conectado a dos personas'). If a screen's target emotion can't be named, cut its decoration."
  },
  {
   "name": "Hedonic quality comes from fulfilling psychological needs (relatedness, competence, autonomy, stimulation, meaning)",
   "source": "Hassenzahl et al. 2010, Interacting with Computers https://academic.oup.com/iwc/article-pdf/24/1/25/1932587/iwc24-0025.pdf ; Sheldon et al. 2001 needs list",
   "rule_for_kith": "Each new feature must fill a named need, and the product must visibly get the credit (attribution moderates the effect). Relatedness: 'Tus kith' as a living garden of people with the shared moment and date. Competence: 'Lo que diste / lo que recibiste' ledger after each coffee. Autonomy: always 'Ahora no' with no guilt copy and a reason picker that teaches the engine. Meaning: a monthly reflective card 'Este mes ayudaste a 2 personas con contratación'. Stimulation: one fresh detail per week, such as the place card with the café photo and route. Pragmatic quality (it works) is the hygiene floor; this is what motivates."
  },
  {
   "name": "Hierarchy: functional > reliable > usable > pleasurable",
   "source": "Aarron Walter, Designing for Emotion (A Book Apart 2011) https://books.alistapart.com/products/designing-for-emotion ; https://vasilis.nl/research/2018/02/a-comparison-of-three-pyramids/",
   "rule_for_kith": "Polish order is fixed: (1) the route, compass, calendar, notifications and accept all work inside the app with DEMO fallback; (2) they never lose state (offline cache, retry, restore the quedada after a cold start); (3) every action is at most 2 taps with clear feedback; (4) only then add personality. A delight animation on a flow that can fail is a bug. Personality is a consistent voice: warm, short, 'tú', a tiny bit of wit only in empty states ('Aún no tienes kith. El lunes cambia eso.')."
  },
  {
   "name": "Cute and soft forms focus attention and invite care",
   "source": "Nittono et al. 2012, PLOS ONE 'The Power of Kawaii' https://pmc.ncbi.nlm.nih.gov/articles/PMC3458879",
   "rule_for_kith": "Use the soft drop or metaball mark as a small companion character in key waiting and finding moments: it gently breathes while the engine 'chooses' and leans toward the person on the compass. This raises focus and care exactly when the user needs it (finding someone). Keep it one ink, small and subtle, never a mascot that talks over the content."
  },
  {
   "name": "Mid-complexity natural motion calms (fractal fluency) within an optimal arousal band (Berlyne)",
   "source": "Taylor 2006, Leonardo https://is.muni.cz/el/phil/podzim2015/DU2727/Taylor_Reduction_Stress_Using_Fractal_Art_and_Architecture_2006.pdf ; Marin et al. 2016 Berlyne revisited https://pmc.ncbi.nlm.nih.gov/articles/PMC5095118",
   "rule_for_kith": "Make the FondoKith animated blue backgrounds organic, slow (cycles of 8 to 20 s), low-amplitude and mid-complexity, like water or clouds, never fast loops or high-frequency noise. Complexity and arousal are inverted-U: on content-heavy screens, cut background motion amplitude by half. Freeze it in focus mode (route/finding) and with Reduce Motion. Note that the 60% stress figure is a single-lab result: use it as inspiration, not as a claim in the pitch."
  },
  {
   "name": "Ethical engagement: value-driven return instead of compulsion",
   "source": "Hassenzahl 2010 (needs over hooks); Apple HIG Motion; App Store Review Guidelines (no manipulative patterns)",
   "rule_for_kith": "The return loop is real-world value: one person a week, a real coffee, a growing network. Forbidden: punishing streaks, fake scarcity, confirmshaming ('No, no quiero crecer'), infinite feeds, notification spam. Allowed and encouraged: an honest weekly ritual, visible progress (people met, introductions made, help given), social reward (thank-you notes, 'Marta te presentó a Luis'), anticipation (the Monday reveal), and gentle closure ('Ya está todo listo. Nos vemos el jueves.'). Closing the app should feel like finishing, not escaping."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "People underestimate how pleasant a conversation with a stranger will be (the misprediction is the real barrier)",
   "source": "Epley & Schroeder 2014, 'Mistakenly Seeking Solitude', JEP:General 143(5) (faculty.haas.berkeley.edu/jschroeder/Publications/Epley%26Schroeder2014.pdf; chicagobooth.edu press release). Commuters who expected talking to be worse rated it better than solitude in 9 experiments. Schroeder, Lyons & Epley 2022, 'Hello, stranger?', JEP:General 151(5) (pubmed 34618536): people dread STARTING the conversation because they expect the other person won't want to talk.",
   "rule_for_kith": "Fix the prediction before the coffee, not after. At the moment of accepting a proposal (MatchView / PropuestaKith) and on the morning of the quedada, show one short calibration line drawn from real data: 'Casi todo el mundo dice que fue mejor de lo que esperaba.' Once Kith has its own data, use the actual figure ('9 de cada 10 kiths repetirían'), computed server-side from post-coffee ratings and never invented. Because starting is the feared part, Kith removes it completely: both people are already committed (mutual accept), and the first line is supplied (see the opening-script rule). Copy never says 'no te preocupes'. It states the fact."
  },
  {
   "name": "Liking gap: after meeting, people think they were liked less than they actually were",
   "source": "Boothby, Cooney, Sandstrom & Clark 2018, 'The Liking Gap in Conversations', Psychological Science 29(11) (pubmed 30183512; bps.org.uk/research-digest/liking-gap). The gap held for 2- to 45-minute chats and for dorm mates over months, and it was larger in shyer people.",
   "rule_for_kith": "After the reveal, close the loop with a private, mutual-only signal. Each person privately answers 'Te gustaría volver a hablar con esta persona? Sí / Quizá más adelante'. Only when BOTH say Sí, show both: 'Los dos queréis repetir.' That is a confirmed social reward with no risk of exposed one-sided rejection. Never show a one-sided 'no'. Also add a 'Lo que se llevó de ti' card where the other person can optionally tap one thing that was useful (from their 'busca' list). It works because people underestimate their own impact. Keep it optional and never use it to rank people."
  },
  {
   "name": "Calibration by repeated graded practice (exposure) shrinks fear quickly and the effect lasts",
   "source": "Sandstrom, Boothby & Cooney 2022, 'Talking to strangers: a week-long intervention reduces psychological barriers to social connection', JESP 104356 (spsp.org Character & Context blog; sussex.figshare record). People expected others to be open about 40% of the time, but 87% of 1,336 conversations happened with the first person approached. Rejection worries fell day by day, confidence in starting, keeping up and ending conversations rose and lasted a week, and observers who only watched did not change. Masi, Chen, Hawkley & Cacioppo 2011 meta-analysis (PSPR; pmc PMC3865701): the most effective loneliness interventions target maladaptive social cognition, not just more chances to meet.",
   "rule_for_kith": "Build a gentle, opt-in 'Calentamiento' ladder in new files (ios/Kith/Features/Calentamiento/) for the days between accepting and the coffee. Each day offers one micro-mission of rising difficulty, lasting about 30 seconds: 1) read the shared question and choose your answer, 2) write one thing you could offer this person, 3) record a 10-second voice 'hola' for yourself (never sent), 4) the day before, read the route and the opening line. Show progress as a filling ring. Missing a day costs nothing: no streak resets and no 'perdiste'. Include one reframing card based on Masi: 'Tu cerebro sobreestima el rechazo. Los datos dicen otra cosa.' Doing beats watching, so each mission needs a small action, not just reading."
  },
  {
   "name": "Deep talk is wanted more than people think, and an escalating structure creates closeness",
   "source": "Kardas, Kumar & Epley 2021/22, 'Overly Shallow?', JPSP (APA press release apa.org/news/press/releases/2021/09/deep-conversations-strangers; news.utexas.edu). In 12 experiments with more than 1,800 people, deep conversations were less awkward and more connecting than predicted, and simply telling people this made them choose deeper questions. Aron et al. 1997, PSPB 23(4) (ggia.berkeley.edu 36 questions): closeness grows when self-disclosure escalates gradually and reciprocally.",
   "rule_for_kith": "Turn the single 'pregunta' in the contract into a three-step 'Escalera' shown in the encounter after the reveal: level 1 is light and easy to answer ('Qué te trajo a esta comunidad?'), level 2 is about the work and the 'busca/ofrece' overlap, and level 3 is deeper ('Qué decisión profesional te costó más y volverías a tomar?'). Unlock each step with a tap that both phones can see (via PeerLink), so the pace is mutual and nobody discloses alone. Above level 3, show: 'La mayoría quiere hablar más hondo de lo que cree.' Skipping is always allowed with 'Otra pregunta' (Aron: never more than you are comfortable with). The engine (server/agents) should generate all three, grounded in both profiles and passed through anonimato.ts."
  },
  {
   "name": "Scripts and if-then plans protect people from anxiety at the moment it peaks",
   "source": "West et al. 2014, 'Circumventing anxiety during interpersonal encounters ... an implementation intention approach' (tessawestlab, found via search; the PDF would not load because of a TLS error, so this is the abstract-level claim). If-then plans raised interest in continued contact by shielding people from anxiety's effects rather than removing the anxiety. Gollwitzer's 'If situation Z, then I will do Y' format, as described by Bieleke, Keller & Gollwitzer (PMC8149892).",
   "rule_for_kith": "Before the coffee, offer a 15-second 'Tu plan' screen with three pre-filled if-then cards the user can edit or accept with one tap: 'Si no sé qué decir → abro la Escalera', 'Si me pongo nervioso → pregunto por su proyecto', 'Si llego antes → pido y espero en la mesa de la ventana'. Store them locally and resurface the right card in context (on arrival, or after more than 20 seconds of silence detected only through a manual 'Me he quedado en blanco' button, never through the microphone). The button copy is a plan, not a pep talk."
  },
  {
   "name": "Turn attention outward: questions, especially follow-ups, make people liked, and self-focus feeds anxiety",
   "source": "Huang, Yeomans, Brooks, Minson & Gino 2017, 'It Doesn't Hurt to Ask', JPSP 113(3) (hks.harvard.edu; npr.org 2017/11/29): follow-up questions increase liking, people don't expect this, and responsiveness is the mechanism. Clark & Wells 1995 model; experiments summarized at pmc PMC2151931 / PMC7846721: self-focused attention and safety behaviours maintain social anxiety, and an outward focus with safety behaviours dropped lowers anxiety.",
   "rule_for_kith": "Everything shown during the encounter points at the OTHER person: their 'busca' and what you can offer them, never your own profile score. Add a small 'Pregunta de seguimiento' affordance under each Escalera question ('Y eso cómo lo...?', 'Qué pasó después?') with one generic follow-up stem. The pre-coffee tip reads 'Tu trabajo hoy: tener curiosidad', not 'Causa buena impresión'. During the encounter, avoid anything that invites rehearsal or self-monitoring, such as live timers, 'cómo lo estás haciendo' meters or ratings of yourself."
  },
  {
   "name": "Uncertainty fuels anticipatory anxiety, so make the unknowns known while keeping the person blind",
   "source": "Grupe & Nitschke 2013, 'Uncertainty and anticipation in anxiety', Nature Reviews Neuroscience 14(7) (PMC4276319): anxiety is an anticipatory response to uncertain threat, and uncertainty itself drives it.",
   "rule_for_kith": "Kith's blindness is deliberate, so remove every OTHER uncertainty. The quedada card must always show: exact place with an in-app MapKit preview and walking time, start time, and a fixed end time ('30 min, de 9:00 a 9:30'), how you'll find each other ('Te avisamos cuando esté a menos de 10 m'), what the other person already knows about you (the same anonymized fields), and the first question. Add a 'Qué va a pasar' three-step timeline (Llegas → Os encontráis → Revelado). Notifications go out at T-24h, T-2h and T-15m with what to do, never a vague 'tienes algo hoy'. Turn anticipation into something to look forward to ('Mañana conoces a alguien que...'), not dread."
  },
  {
   "name": "Conversations rarely end when people want, so give everyone a graceful, blameless exit",
   "source": "Mastroianni, Gilbert, Cooney & Wilson 2021, 'Do conversations end when people want them to?', PNAS (PMC7958231; news.harvard.edu Gazette 2021/03). About 2% ended when both wanted, people misjudge their partner's wish to leave, and fear of seeming rude keeps them talking. Sandstrom 2022: confidence in ENDING a conversation is one of the barriers.",
   "rule_for_kith": "Make the planned length part of the deal: 30 minutes by default, 15 or 45 selectable, agreed by both at confirmation. When the time is up, both phones show a soft haptic and 'Tiempo cumplido. Seguir o cerrar aquí?' with two equal-weight buttons, 'Seguimos un rato' and 'Cerramos genial'. 'Cerramos' must never look like the losing choice. Add a closing script: 'Me ha encantado. Te escribo por Kith.' Cancelling beforehand stays blameless and anonymous, as the contract already says ('no se dice quién'), and the copy is 'La quedada se ha movido' plus an offer to propose a new time, never 'X te ha cancelado'."
  },
  {
   "name": "Instrumental networking feels 'dirty', and reciprocity, learning and shared interests fix that",
   "source": "Casciaro, Gino & Kouchaki 2014, 'The Contaminating Effects of Building Instrumental Ties', ASQ (dash.harvard.edu; Kellogg Insight 'Networking Is a Dirty Business'): professional networking makes people feel morally dirty, especially people with less power, and so they network less. Casciaro, Gino & Kouchaki 2016, 'Learn to Love Networking', HBR 94(5): focus on learning, find common interests, think broadly about what you can give, and find a higher purpose.",
   "rule_for_kith": "Kith's 'help and be helped' framing is the evidence-based antidote, so make it visible everywhere. Each proposal leads with 'Puedes ayudarle con...' BEFORE 'Te puede ayudar con...'. Onboarding asks 'Qué puedes ofrecer?' with suggestions for juniors ('una mirada fresca', 'saber usar X', 'contactos en la uni') so people with less power see they have value. Avoid transactional words: never 'contactos', 'leads' or 'aprovechar', always 'kith', 'café', 'conocer'. After the coffee, the reward copy celebrates what you gave ('Le has abierto una puerta'), not only what you got."
  },
  {
   "name": "Familiarity breeds liking, so let people get warmly familiar without breaking anonymity",
   "source": "Reis, Maniaci, Caprariello, Eastwick & Finkel 2011, 'Familiarity does indeed promote attraction in live interaction', JPSP (sas.rochester.edu PDF; Kellogg listing), with the Norton et al. comment and the 2015 integrative paper on its limits.",
   "rule_for_kith": "Between acceptance and meeting, allow ONE optional, anonymized exchange: each person answers the level-1 question in writing (max 140 characters, filtered by anonimato.ts) and sees the other's answer the day before. This builds familiarity and something to talk about without revealing identity or creating a chat to manage. No free-form messaging before the reveal, because it adds pressure and risks safety."
  },
  {
   "name": "Safety cues lower threat appraisal: public places, a trusted contact, control",
   "source": "Tinder 'Share My Date' and the Noonlight panic/check-in features (wcpo.com coverage; techcrunch.com 2019/04/30 on women sharing location as reassurance); Pew figure in that coverage that about 1 in 10 women under 50 have received threats on dating apps. No systematic evidence of harm reduction was found, so present these as comfort and choice, not as guarantees.",
   "rule_for_kith": "The engine and the server only propose public, daytime, community venues (cafés or coworkings tied to the community), never homes or late slots, and the quedada card says so ('Sitio público, de día'). Add 'Compartir mi quedada' with the native share sheet: an in-app generated card with place, time and the fact that it's a Kith coffee, and no data about the other person. Add a discreet 'Necesito irme' in the encounter screen that ends it gracefully on both phones with a neutral message, plus 'Reportar' afterwards. Proximity data (NearbyInteraction) only exists in the meeting window and is deleted after, as the contract already does, and the copy states it ('Tu ubicación solo se usa durante la quedada')."
  },
  {
   "name": "Loneliness is a real health issue, so value has to show up in the real world, not on screen time",
   "source": "U.S. Surgeon General Advisory 2023, 'Our Epidemic of Loneliness and Isolation' (hhs.gov PDF; npr.org 2023/05/02): loneliness raises the risk of early death (about 26%), and the advisory recommends cultivating a culture of connection and protecting time for in-person relationships.",
   "rule_for_kith": "Measure success by people meeting and coming back, not by minutes in the app. Daily engagement surfaces like the Calentamiento ladder, the Escalera and Tus kith should each be finishable in under 2 minutes and end with a clear 'Listo por hoy'. The weekly rhythm (one person a week) is the product, so make its arrival a moment: 'Tu kith de la semana llega el lunes', with a real reveal animation and haptics. There is no infinite feed. Introductions (presentaciones) are the long-term loop, framed as 'Conecta a dos personas que deberían conocerse', which is helping, the most rewarding social act."
  },
  {
   "name": "Celebrate courage, not outcome, so exposure keeps happening",
   "source": "Synthesis of Sandstrom et al. 2022 (gains come from repeated doing, and missions earned points) and Clark & Wells (attending to feared outcomes maintains anxiety).",
   "rule_for_kith": "Reward the brave act at the moment it happens: tapping 'Acepto', arriving, and the reveal each earn a distinct haptic plus a one-line celebration ('Has dicho sí a algo nuevo'). Keep a private 'Valentía' timeline in Tus kith ('3 cafés con desconocidos este trimestre') that grows and never decays. Never show a 'match quality' or 'how it went' score to the user. A coffee that felt so-so still counts fully, because showing up is the win."
  },
  {
   "name": "Ethical guardrail: reduce fear with honest data, never manufacture it",
   "source": "Masi et al. 2011 (correcting distorted social beliefs is what works). Casciaro 2014 (authenticity matters). App Store Review Guidelines and the founder's ethical brief.",
   "rule_for_kith": "Every reassuring statistic shown in the app must be either a cited study ('En un estudio, el 87%...') or Kith's own real aggregate. No fake 'alguien te está esperando' pressure, no confirmshaming on decline ('Ahora no' is neutral and equal in size to 'Acepto'), and no guilt notifications after a cancellation. Declining a proposal shows: 'Perfecto, el lunes te proponemos otra persona.'"
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "North star: compelling through value, not compulsion (tool vs. persuasive product)",
   "source": "CHT 'Persuasive technology' page (humanetech.com/youth/persuasive-technology), which separates tools that serve your goals from products that pull you toward the company's goals; CHT draft Humane Product Principles 1, 2 and 8 (humanetech.substack.com/p/draft-humane-product-principles): 'metrics-informed but values-driven', 'go beyond surface-level engagement'",
   "rule_for_kith": "Kith's success metric is coffees that happen and become ties (accepted -> met -> revealed -> still in Tus kith 30 days later), never minutes in the app or opens per day. Every 'addictive' idea must pass one test: does it bring a real meeting or a real tie closer? If not, cut it. Kith should feel like Hinge's 'designed to be deleted' idea applied to networking: the app wins when you put the phone down and go to the coffee."
  },
  {
   "name": "No infinite feed: one person a week is the hook",
   "source": "CHT on infinite scroll ('no natural stopping point'); proposed EU Digital Fairness Act Art. 17 on 'uninterrupted content consumption' (Pinsent Masons, 17 Nov 2026); deceptive.design 'Addictive design'",
   "rule_for_kith": "Never build a scrollable feed of people, swipe stacks or 'see more matches'. The weekly proposal is one card with a clear end state, 'Ya está. Tu próximo kith llega el lunes.', plus a countdown to the real drop time. The pull comes from anticipation, not endless scrolling. Every screen has a natural stopping point and a calm 'done' state with KithArtwork and FondoKith."
  },
  {
   "name": "Real anticipation, never fake urgency or scarcity",
   "source": "deceptive.design types 'Fake urgency' and 'Fake scarcity'; EU DFA consultation list: countdown timers that are not real (Osborne Clarke); Apple 2.3.1 / 1.1.6 on misleading or false features",
   "rule_for_kith": "Countdowns are allowed only for real events: the weekly drop, the meetup time, or the response window if the engine really has one. Never show invented 'Solo quedan 2 plazas', '12 personas mirando tu perfil' or 'Expira en 5 min' when nothing expires. If a proposal does expire, say the real reason and what happens next: 'Si no respondes antes del jueves, Kith buscará a otra persona para ti y para ella.'"
  },
  {
   "name": "Symmetric choices: no confirmshaming, no visual traps",
   "source": "DSA Art. 25(1) and 25(3) ('giving more prominence to certain choices'); deceptive.design 'Confirmshaming', 'Visual interference', 'Preselection'; EU DFA list 'Leading presentation'",
   "rule_for_kith": "The weekly proposal gets 'Me apetece' and 'Esta vez no' as two equal kithGlass buttons with the same size and tap target, and the decline stays fully readable. Decline copy is neutral and kind, 'Vale, te buscamos a otra persona', never 'No, prefiero no crecer'. Declining asks for an optional one-tap reason that improves the engine, then confirms with Haptics.light, never a 'warning' haptic. Opt-ins (notifications, location, calendar) are never pre-ticked."
  },
  {
   "name": "Ask once, accept the answer (no nagging)",
   "source": "DSA Art. 25(3)(b): 'repeatedly requesting that the recipient... make a choice where that choice has already been made... pop-ups'; Apple 5.1.1(iv): do not 'manipulate, trick, or force people to consent'; EU DFA 'Nagging'",
   "rule_for_kith": "Ask for each permission (notifications, location while using, calendar, contacts) in context, once, with a short Kith priming card that explains the benefit ('Para avisarte cuando tu kith esté a 50 m'). If the user says no, never show the modal again. Offer the feature as a quiet inline row in Yo/Ajustes, and only re-suggest it when the user taps the feature that needs it. Never block onboarding behind a permission."
  },
  {
   "name": "Notifications are signal, not slot machines",
   "source": "Apple 4.5.4 (no promo push without explicit opt-in plus an in-app opt-out) and 4.5.3 (no unsolicited messages); EU DFA Art. 17 'notifications not triggered by... the consumer's interaction'; CHT on red badges mimicking danger signals; Apple UNNotification interruption levels (my general knowledge; the HIG page did not load)",
   "rule_for_kith": "Only send notifications for something that actually happened to you: new proposal (active), the other person accepted (active), meetup tomorrow and 1 h before (time-sensitive, the only use of .timeSensitive), 'Está cerca' during the meetup window (time-sensitive), a presentación received (active). No 'Te echamos de menos', no re-engagement pushes, no red badge counts for anything that does not need action. Give a per-type toggle screen and a weekly digest option. Cap at about 3 non-meetup pushes a week."
  },
  {
   "name": "Forgiving progress instead of punishing streaks",
   "source": "Barasch & Silverman, JCR 2023 (colorado.edu summary): broken streaks lead people to quit, and failure messages backfire; Duolingo blog: streak freeze or 'slack' is more motivating, and a lower bar raised 7-day streaks by 40%; EU DFA Art. 17 'incentivising engagement at regular times'",
   "rule_for_kith": "No daily streak and no 'you lost your streak' state. Track cumulative, non-losable progress: a 'Tu red' constellation that only grows (kiths met, presentaciones made, cities, sectors). If there is a rhythm metric, make it weekly and forgiving (a 'temporada' of 4 coffees with built-in pause weeks), let the user mark 'Semana de descanso' without losing anything, and after a gap welcome them back warmly ('Tu red sigue aquí. ¿Volvemos?'), never with loss framing."
  },
  {
   "name": "Variable reward only where it is real and earned",
   "source": "CHT on variable rewards and loot boxes ('random virtual rewards'); CHT draft principle 1, 'work in harmony with human cognitive biases rather than exploiting them'",
   "rule_for_kith": "The good surprises are real ones: the person behind the blind coffee (the reveal), why Kith matched you (the engine's reasoning from Nova and Claude), and what you have in common. Animate the reveal richly with a FondoKith bloom and Haptics.success, but never add random badges, loot, spins or 'mystery boosts'. Never hold back the match reason to drive return visits. The reveal happens when both meet in person (PeerLink tap); that is a real-world reward, not a manufactured one."
  },
  {
   "name": "Social reward without social pressure or fake people",
   "source": "CHT on social reciprocity (tags and alerts exploit 'we care what others think'); deceptive.design 'Fake social proof'; EU DFA Art. 17 'simulating interpersonal relations'",
   "rule_for_kith": "Show only true social facts: '23 personas de tu comunidad han tomado café esta semana' only if real (the DEMO=1 cache must be labelled as demo data). No read receipts or 'seen' pressure on proposals; the other person never sees that you opened and ignored it. No public counts of 'connections' to compete on. Thank-you notes after a coffee and presentación credits ('Gracias a ti, Ana conoció a Luis') are the social reward. The Kith/Claude voice must never pretend to be a person or a friend who 'misses' you."
  },
  {
   "name": "Intentional rhythm and calm ends (protect attention)",
   "source": "CHT draft principles 4 ('Foster intentionality') and 5 ('respect users' attention as a finite, valuable resource'); Peters, Calvo & Ryan 2018 (METUX, Frontiers in Psychology): engagement does not equal wellbeing, so support autonomy, competence and relatedness",
   "rule_for_kith": "Let users set their own cadence in onboarding and in Yo (1 coffee a week, every 2 weeks, monthly, pause) and the times and places they like. Respect it in the engine and in the push schedule. Support autonomy (choose cadence and why you are here), competence (prep card before the coffee: 3 questions to ask, what you can offer) and relatedness (follow-up after the coffee: a note, a presentación). End each loop with a closure screen, not a teaser."
  },
  {
   "name": "Easy exit equals easy entry",
   "source": "DSA Art. 25(3)(c): terminating must not be harder than subscribing; Apple 5.1.1(v): account deletion within the app; deceptive.design 'Hard to cancel', 'Obstruction'",
   "rule_for_kith": "In Yo/Ajustes, 'Pausar Kith', 'Salir de la comunidad' and 'Borrar mi cuenta' are each at most 2 taps away and work fully in-app (server endpoint plus local wipe). One plain confirmation with no guilt copy and no 'are you sure you want to lose your network?'. Offer pause as an equal option, not a trap. Show what gets deleted."
  },
  {
   "name": "Location and proximity: consent, minimum and time-boxed",
   "source": "Apple 5.1.5 ('only when directly relevant... notify and obtain consent'), 5.1.1(ii), 5.1.2(i), 2.5.4; Apple AirTag unwanted-tracking statement (2022): proactive alerts, accountability and safety resources",
   "rule_for_kith": "NearbyFinder, the compass and the in-app MapKit route only use location 'while using', and proximity sharing happens only within the meetup window (for example 30 min before to 60 min after) and only after both people accepted. Show a persistent pill, 'Compartiendo cercanía hasta las 11:30 · Parar', and stop it automatically. Share distance and bearing only, never raw coordinates or a live map dot of the other person before the reveal. Never send location to the server outside the window. Purpose strings in the Kith voice, specific to the feature."
  },
  {
   "name": "Safety for meeting strangers (UGC rules 1.2)",
   "source": "Apple 1.2: filter objectionable content, report offensive content with timely responses, block abusive users, published contact; AirTag statement: links to support resources",
   "rule_for_kith": "Every person surface (proposal, meetup, Tus kith, presentación) has a '…' menu with 'Bloquear' and 'Reportar', reachable within 2 taps and confirmed in one. Blocking silently removes them from your matching and stops proximity at once. Meetups default to public places suggested by Kith. A 'Ayuda' or safety row inside the meetup screen offers 'Cancelar la quedada' without blame and 'Compartir mi quedada' via share sheet. Free-text intros and notes get basic filtering."
  },
  {
   "name": "Contacts and presentaciones: individual, explicit and previewed",
   "source": "Apple 5.1.2(v): contact people from Contacts only 'at the explicit initiative of that user on an individualized basis', no Select All, show how the message will appear; 5.1.1(iii): prefer the out-of-process picker or share sheet; 5.1.2(iv)",
   "rule_for_kith": "Presentaciones go one person at a time, chosen by the user, with a full preview of the exact message both people will receive before 'Enviar'. Both sides must accept a presentación before contact details are exchanged (double opt-in). Use CNContactPicker or the share sheet, never full Contacts access, never 'Invita a todos', never upload the address book. Never reward invites with perks or unlocks (that is forced action)."
  },
  {
   "name": "Honest AI and transparent matching",
   "source": "CHT draft principle 9 ('Build Trust Through Transparency'); DSA Art. 25(1) ('free and informed decisions'); Apple 1.1.6 and 2.3.1 (no false features)",
   "rule_for_kith": "Each proposal shows a 'Por qué os juntamos' card with the real engine reasons (what each can give and get, using Nova Recruiter data) and a plain note that Kith uses AI. Add a '¿Por qué?' sheet explaining what data is used and how to correct it in Yo. Never invent compatibility percentages. If the engine falls back to demo or cache, label it ('Modo demo'). Users can edit or remove any onboarding answer and see the effect."
  },
  {
   "name": "No forced reviews or growth-for-access",
   "source": "Apple 3.2.2(x) (do not force rating, review or store actions to unlock functionality) and Section 3 intro (no incentivized reviews); deceptive.design 'Forced action'",
   "rule_for_kith": "Ask for an App Store rating only through SKStoreReviewController, at most after a successful reveal or a thank-you received (a real high point), never after a decline or failure, and never tied to unlocking anything. No 'invite 3 friends to unlock more kiths'."
  },
  {
   "name": "Peak-end delight is the ethical dopamine budget",
   "source": "Synthesis of CHT draft principles 1 and 8, the Barasch streak findings and the METUX competence and relatedness needs (design inference, not a single cited rule)",
   "rule_for_kith": "Put the polish where it marks real progress: the acceptance by both sides (mutual match bloom with Haptics.success), the found-you moment in NearbyFinder (rising haptic as distance falls, the compass locking on), the reveal, and the post-coffee 'Nuevo kith' card that grows your constellation. Keep neutral moments (decline, settings, pause) calm and fast. Never use celebratory effects to nudge a choice before the user makes it."
  }
 ]
}
```
---

## 

```json
{
 "principles": [
  {
   "name": "Fun is learning; boredom is when the pattern runs out (Koster)",
   "source": "Raph Koster, A Theory of Fun for Game Design (O'Reilly 2004/2013), via Shortform summary, Nick Montfort review (grandtextauto.soe.ucsc.edu/?p=656) and Koster's 'Theory of Fun 10 Years Later' (raphkoster.com)",
   "rule_for_kith": "Each weekly Kith must teach the user something new about their network, not just deliver a person. On the proposal card add one line 'Lo que vas a aprender' derived by the engine from the match rationale (server/agents output field, e.g. aprendes: 'cómo se monta un equipo de datos desde cero'). After the coffee, the 'Tus kith' card for that person keeps a single sentence 'Te enseñó…' that the user writes in 1 tap from 3 engine-suggested chips. Rotate the proposal's 'ángulo' (mentor, par, alguien a quien ayudas, otro sector) so the pattern never becomes predictable within 4 weeks; the engine should penalise repeating the same sector/role two weeks running."
  },
  {
   "name": "Juice = layered, proportional feedback on events that matter (Jonasson & Purho)",
   "source": "Martin Jonasson & Petri Purho, 'Juice it or lose it' (GDC Europe/Nordic Game 2012, gdcvault.com/play/1016789, YouTube Fy0aCDmgnxg); roblog.co.uk/2024/03/juicy-games",
   "rule_for_kith": "Build juice in layers on the 5 'verb' moments only: aceptar Kith, quedada confirmada, encontraros (PeerLink tap), revelado, nueva presentación aceptada. Each gets: (1) a spring on the control (existing SoftPressStyle 0.97 scale, bounce 0.2), (2) a visual echo (ring/metaball fusion in Theme.accent, ≤600 ms), (3) a matching Haptics.* event fired on the same frame, (4) copy that changes state ('Hecho' -> 'Quedáis el jueves'). Navigation, list scrolling, settings and chips get only layer 1 + Haptics.elegir. Never add particles to a screen that is not one of those 5 moments."
  },
  {
   "name": "There is an adequacy to juice: medium beats none and beats max",
   "source": "Pichlmair & Johansen, 'Designing Game Feel: A Survey' (arXiv 2011.09201) citing Kao's large-scale study; Kao, Ballou, Gerling, Breitsohl & Deterding, 'How does Juicy Game Feedback Motivate?' CHI 2024 (doi 10.1145/3613904.3642656, n=1,699) and summary at psych.substack.com/p/the-juicy-factor",
   "rule_for_kith": "Define 3 intensity tiers in one place (new file ios/Kith/Services/Celebracion.swift exposing enum Celebracion { case suave, media, grande }) and map every event to a tier: suave = tap/select, media = aceptar/confirmar quedada, grande = revelado and first presentación only. 'grande' may happen at most once per session-screen and never twice in a row; the second identical event in a week downgrades to 'media'. Respect accessibilityReduceMotion (fade only) and keep total celebration time ≤1.2 s so it never blocks the next action."
  },
  {
   "name": "Tie the biggest feedback to genuine success, and keep the user feeling competent",
   "source": "Kao et al. CHI 2024 (success-linked juice raised enjoyment and play time but excess lowered perceived competence); Ryan, Rigby & Przybylski 2006 'The Motivational Pull of Video Games' (Motivation and Emotion 30:347-363) and PENS (selfdeterminationtheory.org)",
   "rule_for_kith": "Celebrations credit the user's action, not luck: copy says what they did ('Has llegado. Os habéis encontrado en 2 min') rather than generic 'Genial!'. After the revelado show one concrete competence fact the app measured (minutos hasta encontraros, distancia andada en la ruta, preguntas que compartís). Never celebrate passive events (app opened, proposal arrived) with more than 'suave'."
  },
  {
   "name": "Autonomy, competence, relatedness are the real engine of pull (SDT/PENS)",
   "source": "Ryan, Rigby & Przybylski 2006; Przybylski, Rigby & Ryan 2010 'A Motivational Model of Video Game Engagement' (Review of General Psychology 14:154-166)",
   "rule_for_kith": "Every proposal card offers 3 equal-weight actions: 'Acepto', 'Otra semana' (snooze, no penalty) and 'No es para mí' (with 1-tap reason chip that feeds the engine). Never pre-select or visually shame the decline. Relatedness: after both accept, show 'Ella también ha dicho que sí' with the other person's blind avatar pulsing once (media tier) - mutual acceptance is the reward, not points."
  },
  {
   "name": "Interest curve: hook, rising peaks with rests, a finale bigger than anything before (Schell)",
   "source": "Jesse Schell, The Art of Game Design: A Book of Lenses, Lens of the Interest Curve (gamefroot gitbook lens 61; notesbylex.com/interest-curve; karlkapp.com)",
   "rule_for_kith": "Design the week as one interest curve: Monday hook (proposal reveal animation, 'Tu Kith de esta semana'), mid-week small peaks (accepted -> place picked -> 'mañana' reminder with route preview inside the app via MapKit), rest periods with no notifications, and the finale on the day: NearbyFinder heartbeat (LatidoEncuentro) rising to the revelado, which must be the single strongest moment in the whole app (only place allowed the 'grande' tier with metaball fusion + PatronAnillos.crecer). Nothing in onboarding or the network screen should out-celebrate the revelado."
  },
  {
   "name": "Anticipation is part of the reward: reveal progressively, never all at once",
   "source": "Schell, Lens of the Interest Curve and lens list (circa.cs.ualberta.ca summary of The Art of Game Design); Koster (patterns revealed too fast or too slow cause boredom, Shortform summary)",
   "rule_for_kith": "The blind proposal uncovers in steps tied to real progress: on proposal = rol + why you match; when both accept = sector + 1 shared interest; day before = first name initial and the 'pista' (what they'll wear/ask); on encounter = photo + name. Show the stages as a 4-dot track on the quedada card so the user sees what unlocks next ('Mañana sabrás su inicial'). Each unlock gets a 'suave' haptic and a 250 ms blur-to-sharp transition. Never gate unlocks behind extra app opens - they unlock by time/state and appear in a notification."
  },
  {
   "name": "Endowed progress: honest head start increases completion",
   "source": "Nunes & Drèze 2006, 'The Endowed Progress Effect' (Journal of Consumer Research; USC PDF; coglode.com, gamedeveloper.com psychology of games summaries: 34% vs 19% completion)",
   "rule_for_kith": "Onboarding answers are real progress, so show them as such: the profile-readiness ring starts at the share already earned ('Tu perfil está al 40 %: ya sabemos a qué te dedicas') rather than 0. The first network screen shows 'Tus kith' with the user's community already as the first ring, not an empty state. Only count things that truly improve matching; never inflate with fake progress."
  },
  {
   "name": "Collections motivate through clear structure and near-completion, and sour when the set keeps moving",
   "source": "Martin Reimann, Journal of Consumer Research study on collecting (Genshin Impact), news.arizona.edu 'Why do we collect?'; Jamie Madigan, Psychology of Games podcast ep. 27 and gamedeveloper.com analysis of item collecting",
   "rule_for_kith": "Make 'Tus kith' a finite, legible collection per season: a 'Temporada' of 12 weeks with 12 slots shown as glass tiles (kithGlass), each filled with the person's revealed avatar after the coffee. Secondary small sets with clear structure: 'Sectores que conoces' (e.g. 4/8), 'Has ayudado / te han ayudado' balance. Never add new slots to a season mid-way; empty slots read 'Próximo kith' not a lock icon. Completing a season gives a shareable season card (in-app ShareLink image) and a written reflection, not points."
  },
  {
   "name": "Visible persistence: let past actions leave traces (game-feel 'persistence' elements)",
   "source": "Pichlmair & Johansen, Designing Game Feel survey (arXiv 2011.09201): trails, decals, follow-through encode recent history",
   "rule_for_kith": "After each coffee, draw a thin line between the user and the new kith in the Red graph that stays brighter for 7 days then settles to the normal tone; the route walked to the quedada (MapKit polyline in Theme.accent) is saved and shown as a tiny thumbnail on that kith's card ('Os visteis en Café X'). Presentaciones the user made show a gentle linking arc in the network. These traces are the 'trophy shelf' - no badges needed."
  },
  {
   "name": "Support/streamlining: act on intent, forgive the user (coyote time for UX)",
   "source": "Pichlmair & Johansen survey (support domain: forgiveness windows, buffering, assisted aim)",
   "rule_for_kith": "Build forgiveness into every timing: quedada check-in window opens 15 min before and stays 20 min after; if PeerLink tap fails, the revelado still triggers when NearbyFinder distance ≤1.5 m for 3 s or by mutual 'Ya estoy aquí' buttons; route recalculates silently if the user goes off-path; late arrival shows 'Llegas en 4 min, se lo decimos' (sends status to the other) instead of an error. Every destructive action (cancelar quedada) has 5 s undo toast."
  },
  {
   "name": "Streaks: reward continuity, never punish breaks",
   "source": "INSEAD Knowledge 'Consumer streaks are motivating - key is keeping them alive'; Barasch et al., CU Boulder 2023; Mobbin 'Streaks are about losing: a study of 859 streak designs'; Duolingo blog 'How Duolingo streak builds habit' (loss-aversion framing - to avoid)",
   "rule_for_kith": "No daily streak (the product rhythm is weekly and human). Use a 'Racha de cafés' counted in weeks attended, where 'Otra semana' (snooze) does not break it and a missed week becomes 'pausa' automatically with copy 'Seguimos cuando quieras'. Never show countdown timers or 'vas a perder tu racha' copy; no loss-framed notifications."
  },
  {
   "name": "Meaningful gamification: optional, user-controlled, value-based - not points/badges/leaderboards",
   "source": "Scott Nicholson, 'A User-Centered Theoretical Framework for Meaningful Gamification' (Meaningful Play 2012, mp2012_submission_79) and secondary summary in search; Kim & Werbach 2016 'More than just a game: ethical issues in gamification' (Ethics and Information Technology); Deterding 2014 'Eudaimonic Design' (cited)",
   "rule_for_kith": "No public leaderboards, no XP, no badges for app opens. All reward signals are about the relationship (encuentros, presentaciones que salieron bien, gracias recibidas). Add a 'Pausar Kith' switch in Yo that stops proposals and notifications with no friction. Notifications capped at 3 per week, each tied to a real state change (propuesta, aceptó, mañana/hoy). This also keeps App Store review and judges comfortable."
  },
  {
   "name": "Social mechanics run on reciprocity and graded trust (Koster)",
   "source": "Raph Koster, 'Social Mechanics: The Engines Behind Everything Multiplayer' (GDC Online 2010 / GDC 2011 slides, raphkoster.com) and 'The Trust Spectrum' (raphkoster.com 2018)",
   "rule_for_kith": "Escalate vulnerability gradually: blind proposal (low trust) -> mutual accept -> shared place -> in-person -> reveal -> optional presentaciones (high trust, vouching). Add a 'Gracias' action after a coffee (1 tap, optional 1-line note) that the other person receives as a warm card - reciprocity as the social reward. For presentaciones, the introducer gets a notification when the two meet ('Ana y Luis ya se han visto gracias a ti') - the strongest ethical dopamine loop in the product: you help, you see the effect."
  },
  {
   "name": "Variety and surprise inside a predictable frame",
   "source": "Kao et al. CHI 2024 (variability + success-linked feedback increased voluntary play time); Madigan on irregular reward schedules (Escapist interview) - used only for delight, never for gambling-like loops",
   "rule_for_kith": "Keep the schedule predictable (one Kith per week, same day) but vary the delight: the revelado background (FondoKith variant), the line of the 'por qué os juntamos' copy written by the engine, and an occasional 'dato curioso' you share (from onboarding overlap). Never randomise whether a reward arrives; never use loot-box style reveals, spins or paid unlocks."
  },
  {
   "name": "Haptics are a language: consistent, synchronous with visuals, never the only channel",
   "source": "Existing ios/Kith/Theme/Haptics.swift tiers (ambiente < toque < confirmación < sello) and HapticsEncuentro LatidoEncuentro; Apple HIG 'Playing haptics' (page did not render; principle applied from general HIG knowledge, not quoted)",
   "rule_for_kith": "Keep one meaning per pattern app-wide: Haptics.elegir only for selection, confirmar for commits, sello only for the quedada being locked, PatronAnillos.crecer only for revelado, LatidoEncuentro only in NearbyFinder. New features (MapKit route arrival, compass alignment) reuse these: arriving within 30 m of the place = one 'confirmar'; compass needle aligned within ±10° = one 'elegir' (not continuous). Every haptic pairs with a visible change in the same frame and a VoiceOver announcement."
  },
  {
   "name": "Peak and end: design the last moment of each flow",
   "source": "Schell interest curve (finale must exceed prior peaks); game-feel 'follow-through' (Pichlmair & Johansen)",
   "rule_for_kith": "Every flow ends on a forward-looking card, not a dismiss: after revelado -> 'Guardar en tus kith' + 'Escríbele las gracias luego'; after a coffee day -> 'Tu próximo Kith llega el lunes' with a soft preview of the season grid filling one tile (media tier animation of the tile flipping). This gives the 'I want to come back' feeling from anticipation of real value, not from fear of missing out."
  }
 ]
}
```
---

## 

EL CURSO: playbook de diseño conductual para Kith (versión 1)

PRINCIPIO RECTOR
Kith hace que quieras el café, no la app. Medimos lo que la gente disfruta, no las veces que abre la app (Berridge). Métrica principal: cafés que se tomaron de verdad y porcentaje de "me sirvió". Métricas secundarias: presentaciones que acabaron en café y gracias enviadas. Si una mecánica solo sube las aperturas, se quita. El motor registra `cafe_realizado` y `valoracion` por match, y la demo enseña lo que gusta cada match al lado de las aperturas por semana.

SIETE REGLAS TRANSVERSALES (por orden de prioridad)
1. El ritmo es fijo y en silencio, la sorpresa va en el contenido. La propuesta llega siempre el lunes a las 9:00 (hora de Madrid). Lo predecible da confianza. Lo que sorprende es quién es la otra persona y por qué (Schultz, Fiorillo).
2. Nada de recompensas aleatorias en el bucle principal. Sin "buscar otra vez", sin reroll, sin pull-to-refresh en propuestas, sin bonus al azar. Abrir más veces la app no cambia nada.
3. Toda promesa rota tiene un aterrizaje suave y un sustituto. Que falte algo que esperabas duele más de lo que alegra recibirlo. Nunca se enseña un "rechazado" ni una lista vacía.
4. Celebramos los actos reales, nunca el uso. Sin puntos, sin XP, sin rachas, sin rankings. Los contadores son acumulados y nunca bajan ("7 cafés · 5 personas · 2 presentaciones").
5. Un "no" siempre es digno. Aceptar y declinar pesan lo mismo y el copy no culpa a nadie. Nadie se entera nunca de que el otro dijo que no.
6. Cada pantalla tiene una sola acción principal y cada sesión tiene un final. Un único botón Theme.accent relleno por pantalla. Siempre se termina en un cierre ("Todo listo. Nos vemos el lunes."), nunca en un vacío.
7. Respuesta en menos de 100 ms y en local. Primero cambia el estado y suena el háptico, y después va la red. Interfaz optimista solo para lo que depende de ti. El match mutuo y el reveal se enseñan solo cuando el servidor los confirma.

POR MOMENTO

Abrir la app (home)
- Arriba, una sola tarjeta de "siguiente paso", ordenada por la máquina de estados: onboarding → propuesta → elegir hora → día del café → gracias/valorar → presentar. Ejemplos: "Falta elegir hora con Marta", "Mañana, café a las 18:30 · Ver ruta".
- Si no hay nada que hacer: tarjeta de anticipación con un anillo FondoKith que se va llenando y el texto "Tu próximo kith llega el lunes a las 9:00". La pantalla se acaba ahí: sin feed, sin scroll infinito, sin catálogo de personas.
- Nunca: badges rojos, "te echamos de menos", contadores que se quedan cortos.

Onboarding
- La barra de progreso empieza por encima de cero, y solo con datos reales ("Ya tienes 2 de 6": nombre o foto, perfil de Nova).
- Las preguntas más rápidas van al final (chips, no texto libre), para que el cierre vaya más rápido.
- Una pregunta de valor: "¿Para qué quieres conocer gente?" (aprender, ayudar, socio, cambiar de sector). Esa respuesta se reutiliza luego en el copy.
- Una necesidad concreta: "Esta semana me vendría bien…". El motor la usa para el matching.
- Al terminar, espejo: "Dijiste que buscas a alguien que haya levantado una seed. Te hemos escuchado."
- Nunca pedir permisos en el primer arranque.

Esperando el match
- La espera tiene un nombre: "Kith está buscando a tu persona. El lunes la tienes."
- Si `nadie_encaja=true`: pantalla cálida que normaliza la situación: "Esta semana nadie encaja del todo. Prefiero no hacerte perder un café." Debajo, progreso real de la comunidad y la fecha de la próxima propuesta. Ofrecer una alternativa de verdad (repasar a tus kith o hacer una presentación).
- Si el motor va tarde: "Tu kith llega en un rato". Nunca quedarse en silencio. El modo demo/cache entrega siempre a tiempo.

Propuesta semanal
- Una sola tarjeta, nunca un mazo. "Pocas y buenas."
- Orden de la tarjeta: (1) lo que dijo el usuario, citado; (2) `porque_para_ti` con un solapamiento concreto e inesperado (una cita `verificada` de citas[]); (3) los dos sentidos con el mismo peso: "Te puede ayudar con…" (teAporta) y "Tú le puedes ayudar con…" (leAportas); (4) la Ficha ciega (rol, nivel, sector, comunidad, una cita); (5) un chip de seguridad: "Los dos sois de Claude Community Madrid". El encaje 0-100 va un toque más abajo, como barra pequeña.
- Revelado en pasos (labor illusion) solo en este momento, 1,2-2 s, con pasos reales del motor: "Cruzando N perfiles → Nova encuentra 3 → Claude elige a quien tú también puedes ayudar". Se puede saltar a partir de la segunda vez. El motor añade `pasos`/`razones` al payload.
- Botones: "Me apetece" (accent, ancho completo, mantener pulsado 0,25 s con háptico que sube) y "Esta semana no" (kithGlass, misma altura). Al declinar: "Vale. Kith aprende de esto" y un chip de motivo opcional (no encaja / no tengo tiempo / ya la conozco). Un tercer enlace, "Ajustar lo que busco", abre el editor de busca/ofrece en vez de dejar un callejón sin salida.
- Nunca: carrusel, "más como esta", caducidad en rojo, pagar por revelar.

Aceptar y match mutuo (el pico de deseo)
- Es el mayor presupuesto visual y háptico de toda la app: "Los dos habéis dicho que sí", FondoKith(fondo: .match) y Haptics.success, con el hueco ya relleno (sitio y hora propuestos por Kith).
- Elegir sitio y hora: tres chips sugeridos por el motor y un mapa MapKit dentro de la app con los locales (GET /api/locales). La sugerencia viene preseleccionada y se puede cambiar.
- El permiso de notificaciones se pide aquí, en contexto: "¿Te aviso cuando Marta elija hora?"
- Calendario con la hoja de EventKit dentro de la app.
- Si el otro declina o cancela, nunca se dice. Se dice: "Esta semana no ha cuadrado. Kith ya está buscando a alguien para ti", y el motor vuelve a proponer en el momento.

Días antes del café (saborear la espera)
- Por defecto, el café cae entre 2 y 4 días después del match, no mañana.
- Tarjeta nueva "Antes del café" (Features/AntesDelCafe):
  a) "Piensa en esto": la pregunta compartida del motor.
  b) Una pista nueva cada día ("Le gusta hablar de…"). El avatar ciego se va enfocando: el lunes una forma, la víspera una silueta, en el tap la cara.
  c) Una pregunta para abrir, sacada de su experiencia real ("Pregúntale cómo levantó su primera ronda").
  d) "Qué te gustaría llevarte" (máx. 140 caracteres). Se enseña otra vez en el cierre.
  e) Respuesta privada al rompehielos. Las dos respuestas se revelan juntas en el tap.
  f) Un "pequeño regalo" opcional sugerido por Claude (un recurso para su necesidad), que se entrega después del reveal.
- La cuenta atrás nombra la experiencia: "En 2 días, café en Pez Tortilla". Nunca un temporizador que presione.
- Tranquilidad antes del primer café: "Casi todo el mundo cree que la charla irá peor de lo que luego va."
- Cancelar o reprogramar está a un toque: "Si no puedes, avisa a Marta: un toque y reprogramáis." Copy al cancelar: "Pasa. Lo dejamos para otra." Nunca se dice quién canceló.

El día
- Flujo guiado, una acción por pantalla: Ruta → Llegué → Buscar → Tap → Reveal ("Paso 2 de 4").
- La ruta es MapKit dentro de la app con nuestro estilo, y la brújula es NearbyFinder dentro de la app. Nunca Google Maps, Apple Maps ni Safari.
- Un ancla tranquila: "Estás a 4 min. Ella también va de camino." "Sitio público. Puedes cancelar sin dar explicaciones."
- El gradiente del día: confirmada → llegado → conectados, con un háptico un poco más fuerte en cada paso.
- Los botones desactivados explican por qué: "Se activa a 50 m".
- Plan B ahí mismo si falla Nearby: "Enséñale esta pantalla" (color o palabra compartida, código/QR en la app). Nada de banners rojos: tema noche y una acción para seguir.

Reveal (el pico que se recuerda)
- 1,2-1,5 s de desenfoque a nítido, patrón háptico que sube y un solo success fuerte al revelar del todo.
- Nombre y cara, el porqué del motor, un dato que no sabías ("Los dos pasasteis por Glovo") y las respuestas al rompehielos.
- Después: "Guarda el móvil, disfruta". La pantalla se atenúa. No se encadena nada automáticamente.

Después del café (el final)
- Unas 2 h después, o al volver a abrir: tarjeta de cierre "Qué te llevas de hoy", con el objetivo que escribió ("¿Lo conseguiste?": sí / en parte / no), un "¿Te ha servido?" con chips y un "Qué faltó" opcional.
- Gracias: borrador de Claude editable a partir de los chips de lo que ofrecía la otra persona. Botón "Enviar gracias". "Ahora no" vuelve una sola vez. Microcopy: "A Marta le va a hacer más ilusión de lo que crees." Se entrega en el momento, una por una, nunca agrupada. Servidor: POST /api/gracias, guardado en el cache de la demo.
- Una nota privada: "Una cosa que te llevas de esta persona". Se entrega solo si los dos respondieron servido=true.
- Feedback informativo, nunca una nota: "Le ayudaste con pricing. Eso es justo lo que Bruno buscaba."
- Siguiente paso concreto: "Guarda su contacto" o "Preséntale a alguien". Nunca terminar en un formulario, un error o una lista.

Red (Tus kith)
- Constelación finita que crece, con una meta por temporada: "Tu primer círculo: 5 kith". El anillo se celebra al completarlo y luego se ofrece otra meta opcional.
- Cada ficha lleva su línea de tiempo: "Os conocisteis · Os disteis las gracias · Presentó a Bruno".
- "Tu huella": lo que has dado, confirmado por otros, y las cadenas que has empezado (Ana → Bruno → Carla). Sin puntuación.
- Competencia: "Ahora conoces a alguien de legal, diseño y ventas."
- "Contarle algo bueno": una línea de novedad con respuestas activo-constructivas de un toque ("¡Enhorabuena! Cuéntame cómo").
- Con 0-2 kith nunca se enseña el número: se enseña el siguiente paso ("Tu primer café es el jueves").
- La lista tiene final: "Estás al día."

Presentaciones
- Se enmarcan como "un favor de 5 minutos" (2 toques). Para quien presenta siempre son opcionales: "¿Te apetece presentarles?"
- Doble consentimiento visible: la persona presentada ve primero quién la avala ("Ana cree que deberías conocer a Bruno"). Quien recibe nunca se entera de un no: "Ana lo ha intentado; ahora no era el momento."
- "Pedirle a Ana que te presente a Carla" con "A la gente le gusta que le pidan esto". Nunca peticiones en frío a desconocidos.
- Una sugerencia proactiva a la semana, sacada de tus kith cruzados con necesidades abiertas. Desaparece sin castigo.
- Cerrar el bucle de impacto: "Bruno y Carla quedaron el martes gracias a ti" con Haptics.success y el logo uniendo dos gotas.
- Límites en Yo: de 1 a 3 presentaciones por semana. Al llegar al límite: "Has dado mucho esta semana. Descansa." Nunca contadores de pendientes.

Notificaciones
- Solo eventos reales, enviados en el momento, con un tope de unas 4 a la semana fuera del día del café: propuesta (lunes 9:00), "Marta ha aceptado. Elegid sitio.", recordatorio (víspera y 45-60 min antes, con la ruta dentro de la app), "estás cerca", gracias recibidas, presentación que acabó en café.
- Nunca volver a avisar de una propuesta ya vista. Sin "te echamos de menos", sin promos sin opt-in, sin retener avisos para soltarlos en ráfaga.
- Pantalla "Avisos" con cada tipo activable por separado y un "para que" en cada uno.

Ritmo y pausa
- Control "Tu ritmo": semanal, cada dos semanas o pausa (1, 2 o 4 semanas). PUT /api/yo. Pausar no castiga nada.
- Al volver: "Bienvenido de vuelta. El lunes tienes kith."
- Si se enseña el ritmo, que perdone: "5 de las últimas 6 semanas". Nunca "racha perdida".
- Check-in mensual opcional: "¿Kith te ha acercado a alguien útil? / ¿Te ha quitado tiempo?"

BOTONES Y MICROINTERACCIÓN
- Principales: accent, ancho completo, escala 0,97 al pulsar, háptico light al tocar.
- Success o medium solo cuando el servidor confirma. Si falla: háptico suave de error y texto en línea. Nunca un success seguido de rollback.
- Escritura con interfaz optimista y cola persistente de reintentos (Services/ColaPendiente.swift), con reintento al volver a .active. Una sola línea no modal: "No se pudo guardar, lo reintento."
- Toques del usuario: timeout de unos 3 s más un reintento, y después cache de la demo. Hoy son 8 s ×2 + 600 ms, así que bajarlo.
- Indicadores que dicen qué está pasando ("Buscando a tu kith de la semana"). Spinner genérico, nunca.
- Confeti y hápticos fuertes solo para sorpresas reales: match mutuo, primer café, reveal, alguien que te presenta, gracias recibidas.

COPY
- Que cumpla al menos dos de tres: entender (citar sus palabras), validar (nombrar lo que aporta) y cuidar (sus límites: "a 6 min de ti, en tu franja de comida").
- Prohibido: "debes", "tienes que", "no te lo pierdas", "última oportunidad", "¡Nuevo match!", "Buen trabajo", estrellas o notas.
- Se invita: "¿Te apetece…?", "Cuando quieras".

LO QUE NUNCA SE HACE (veto absoluto)
Recompensas variables o rerolls. Pull-to-refresh en propuestas. Rachas que se rompen. Escasez falsa ("solo quedan X"). Contadores de demanda falsos ("23 vieron tu perfil"). Confirmshaming. Avisar de un rechazo o de quién canceló. Feeds infinitos o catálogos de personas. Puntos, XP o rankings. Pagar por revelar antes de tiempo. Pedir permisos en el arranque. Valoraciones obligatorias para desbloquear algo. Mandar al usuario fuera de la app. Prometer algo que el motor aún no ha asegurado.

Prueba para cada función nueva: ¿el usuario cierra la app más conectado que cuando la abrió, y eso lleva a un café o a una presentación mejores? Si no, se descarta.

GANCHOS PARA EL INTEGRADOR (archivos protegidos, no se tocan)
- Proposals/MatchView: pantalla "Los dos habéis dicho que sí", con el hueco relleno, y botón de mantener pulsado.
- Proposals (tarjeta): orden espejo → porqué → dos sentidos → Ficha. Botones con el mismo peso y "Ajustar lo que busco".
- Encounter: reveal en 1,2-1,5 s y cierre "Qué te llevas de hoy". Plan B de código en la app si falla Nearby.
- Meetups: montar AntesDelCafe y los accesos de un toque a la ruta y la brújula dentro de la app.
- Network/Me: "Tu huella", línea de tiempo, "Tu ritmo", "Avisos" y "Mis límites".

TRABAJO DE SERVIDOR Y MOTOR QUE SALE DE AQUÍ
- `pasos`/`razones` y 2-3 solapamientos concretos por propuesta (shared/api.md).
- Proponer de nuevo en el momento si el otro declina o cancela.
- Huecos por defecto a 2-4 días.
- POST /api/gracias.
- Pausa y ritmo en /api/yo.
- Señal interna de no-show, nunca pública.
- Test en test:motor: no hay rematch dentro de la misma semana.
- Registrar `cafe_realizado` y `valoracion`.
- Tope de notificaciones en Recordatorios.swift.

No he creado ni modificado ningún archivo. El playbook va entero en este mensaje.
---

## 

```json
{
 "features": [
  {
   "key": "ruta-en-app",
   "title": "Ruta andando dentro de Kith (sustituye «Cómo llegar» que hoy abre Apple Maps)",
   "why": "Hoy AccionesQuedada.comoLlegar (ios/Kith/Views/Meetups/MeetupComponents.swift:191) llama a MKMapItem.openInMaps: saca al usuario de la app en el momento más delicado (el día del café). El fundador lo pide explícitamente y el playbook lo marca como veto (\"Mandar al usuario fuera de la app\"). Es el paso 1 del flujo guiado del día (Ruta → Llegué → Buscar → Tap → Reveal) y el ancla tranquila \"Estás a 4 min\".",
   "how": "New ios/Kith/Services/RutaService.swift: @Observable final class RutaService: NSObject, CLLocationManagerDelegate (mismo patrón nonisolated delegate + MainActor.assumeIsolated que UbicacionEvento). Pide WhenInUse SOLO al abrir la ruta (nunca en arranque), kCLLocationAccuracyNearestTenMeters, distanceFilter 10. calcular(destino:) usa MKDirections.Request con transportType .walking, source MKMapItem.forCurrentLocation(); guarda route.polyline, expectedTravelTime, steps (instructions en es). Recalcula si te desvías >40 m de la polyline o cada 60 s, con throttle. Fallback offline / DEMO o simulador sin GPS: origen = ubicación fingida (coordenada fija a ~600 m de Nova House, igual que ubicacionDe del servidor), polyline recta origen→local y minutos con la misma fórmula del servidor (km*1.3*60/4.8) en new ios/Kith/Logic/Rumbo.swift (nonisolated enum, testeable: minutosAndando, rumbo(grados) entre coordenadas, distancia a polyline). New ios/Kith/Views/Ruta/RutaView.swift: fullScreen, Map(position:) con UserAnnotation, MapPolyline(route.polyline).stroke(Theme.accent, lineWidth 6, lineCap .round), Annotation del café con KithArtwork/gota en Theme.noche, .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll)), MapUserLocationButton y MapCompass dentro de .mapControls; cámara .userLocation(followsHeading: true, fallback: .rect(polyline.boundingMapRect)). Abajo una sola tarjeta kithGlass: \"Estás a 4 min de Pez Tortilla\" (kithDisplay), siguiente instrucción del step actual, ETA hora de llegada, copy calmante \"Sitio público. Puedes cancelar sin dar explicaciones.\" Botón principal único accent \"He llegado\" deshabilitado con razón \"Se activa a 50 m\" (Geocerca.metros ≤ 50, o siempre activo en DEMO); al pulsar llama al callback onLlegado (el mismo que ya usa la tarjeta). Haptics.light al cambiar de step, success solo cuando servidor confirma /llegado. Sin red no hay banner rojo: línea \"Ruta aproximada, sin conexión\". Tests: KithTests/RumboTests.swift (minutos coinciden con server/api/locales.ts, rumbo N/E/S/O, distancia a segmento).",
   "effort_hours": 2.5,
   "hooks_needed": "MeetupComponents.swift (protegido) línea ~405: en `comoLlegar` cambiar `Button { AccionesQuedada.comoLlegar(local) }` por `Button { ruta = true }` + `@State private var ruta = false` y `.fullScreenCover(isPresented: $ruta) { RutaView(quedada: quedada, local: local, onLlegado: onLlegado) }`; cambiar el texto a \"Ver ruta\". Opcional: borrar AccionesQuedada.comoLlegar (openInMaps) para que no quede ninguna salida a Apple Maps. Mismo hook en MeetupDetailView (confirmada).",
   "new_files": [
    "ios/Kith/Services/RutaService.swift",
    "ios/Kith/Logic/Rumbo.swift",
    "ios/Kith/Views/Ruta/RutaView.swift",
    "ios/KithTests/RumboTests.swift"
   ],
   "server_changes": "Ninguno obligatorio. ios/project.yml línea 49: ampliar NSLocationWhenInUseUsageDescription a \"Kith usa tu ubicación mientras tienes la app abierta para guiarte andando hasta el café y saber cuándo has llegado. No la guarda.\" (project.yml no está protegido)."
  },
  {
   "key": "brujula-al-cafe",
   "title": "Brújula al café: de la calle a la mesa sin mapa (GPS + rumbo, y relevo a NearbyFinder)",
   "why": "NearbyFinder (UWB) solo funciona a decenas de metros y solo con el otro ya en la sesión; entre «estoy a 300 m» y «está a 8 m» hay un hueco sin guía. El fundador pide la brújula dentro de la app. Una flecha que apunta al café (y luego a la persona) hace del trayecto un ritual continuo con el gradiente háptico del playbook (confirmada → llegado → conectados).",
   "how": "New ios/Kith/Services/RumboCafe.swift: @Observable wrapper de CLLocationManager con startUpdatingHeading (headingFilter 3, trueHeading si >=0 si no magneticHeading) + ubicación; expone grados = Rumbo.rumbo(desde: yo, hasta: local) - heading, metros y alineado (|grados| < 15). Pausa en background (scenePhase) y para en onDisappear. New ios/Kith/Views/Ruta/BrujulaCafe.swift: pantalla en Theme.noche reutilizando el lenguaje visual de la Brujula de EncounterFlowView (no se toca: se copia la forma Aguja como nonisolated Shape propia, ‘nonisolated struct AgujaCafe: Shape’), FondoKith detrás, texto grande en kithDato \"220 m\" y debajo \"hacia Pez Tortilla\". Haptics: tick selection cada vez que entra en alineado, pulso un poco más fuerte en umbrales 100 m / 50 m / 20 m (no repetitivo). Al bajar de 30 m y si quedada.otroLlegado o el finder tiene distancia, cambia sola a \"Ya estás. Ahora, a por tu kith\" con un único botón accent \"Buscar\" que dispara onBuscar (abre el EncounterFlowView existente). Toggle en RutaView entre \"Mapa\" y \"Brújula\" (Picker segmentado kithGlass) para que sea la misma pantalla. Simulador/DEMO: heading simulado con un Timer suave y metros decrecientes desde minutos_a para que se vea en directo. Si la brújula necesita calibración (locationManagerShouldDisplayHeadingCalibration) devolver true y texto \"Mueve el iPhone en forma de 8\".",
   "effort_hours": 2,
   "hooks_needed": "Ninguno adicional si va dentro de RutaView (feature ruta-en-app). Si se quiere acceso directo: en MeetupComponents `case .llegado` añadir un botón secundario \"Brújula al café\" que presente BrujulaCafe(quedada:, onBuscar: onLlegado).",
   "new_files": [
    "ios/Kith/Services/RumboCafe.swift",
    "ios/Kith/Views/Ruta/BrujulaCafe.swift"
   ],
   "server_changes": "Ninguno."
  },
  {
   "key": "de-camino-mutuo",
   "title": "«Ella también va de camino»: ETA compartida sin compartir ubicación",
   "why": "El playbook pide el ancla \"Estás a 4 min. Ella también va de camino.\" Es la mayor fuente de ansiedad de un café a ciegas (¿vendrá?) y la anticipación más dopaminérgica legítima: valor real, sin dark patterns. Hoy el servidor solo sabe llegado_a/llegado_b. Compartir solo minutos (cubos de 1-2-5-10-15+) respeta privacidad y el anonimato (no se revela nombre ni posición).",
   "how": "Server (server/api/app.ts + db.ts): columnas quedadas.eta_a, eta_b (INTEGER minutos) y eta_ts_a/eta_ts_b; nueva ruta POST /api/quedadas/:id/en-camino {minutos} solo si estado confirmada y faltan <=2 h para la hora; redondea a cubos y caduca a los 10 min (si eta_ts viejo, no se devuelve). La vista de Quedada (línea ~329) añade otro_en_camino: boolean, otro_eta_min?: number. Personas del kit (esAuto): al recibir el primer en-camino, programar() simula al otro con eta = minutos_b del local decreciendo, igual que autoLlega; así DEMO/offline funciona. Test en server/api (api.test.ts o nuevo en-camino.test.ts): solo el par puede enviar, cubos, caducidad, no se expone fuera de la ventana. Contrato en shared/api.md. iOS: Models.swift Quedada + otroEnCamino/otroEtaMin (opcionales, decode tolerante); APIClient/KithService enCamino(quedada:minutos:) con la cola/timeout corto (fallo silencioso, sin error visible). RutaService publica minutos al servidor al arrancar la ruta y cada cambio de cubo (máx 1/min). RutaView/BrujulaCafe muestran chip kithGlass con dos gotas: \"Tú 4 min · Tu kith 6 min\" y si otro_llegado \"Ya está allí. Sin prisa.\" Nunca se dice si el otro no está de camino (no se muestra nada: regla 3/5).",
   "effort_hours": 2.5,
   "hooks_needed": "Ninguno en archivos protegidos (todo vive en RutaView/BrujulaCafe, Models, APIClient, KithService, server).",
   "new_files": [
    "server/api/en-camino.test.ts"
   ],
   "server_changes": "POST /api/quedadas/:id/en-camino {minutos}; Quedada += otro_en_camino, otro_eta_min; columnas eta_a/eta_b/eta_ts_a/eta_ts_b; simulación para personas del kit en programar(); documentado en shared/api.md."
  },
  {
   "key": "sitio-look-around",
   "title": "Elegir sitio en un mapa vivo con Look Around («así es la puerta»)",
   "why": "MapaLocales y MapaLocal hoy son mapas quietos (interactionModes: [], allowsHitTesting(false)): no se puede tocar un pin ni ver el sitio. El playbook pide en el match \"tres chips sugeridos y un mapa MapKit dentro de la app con los locales\", y en \"Antes del café\" reducir la incertidumbre. Ver la fachada con Look Around antes de ir quita ansiedad (sabes dónde entrar) y convierte el sitio en parte de la anticipación; además pone en valor a los locales patrocinados (modelo de negocio, 25 % de la nota) sin engañar.",
   "how": "New ios/Kith/Views/Ruta/SelectorLocales.swift: Map(position:, selection: $seleccion) interactivo con Annotation por Local (gota Theme.accent; el elegido en Theme.noche y algo mayor con spring; patrocinado con etiqueta discreta \"Sugerido por el local\" y su oferta), MapPolyline tenues desde ti y (aprox.) desde el punto medio, .mapStyle(.standard(pointsOfInterest: .excludingAll)). Tarjeta inferior kithGlass del seleccionado: nombre, barrio, \"a \\(minutos_a) min de ti · \\(minutos_b) de tu kith\" (copy de cuidado del playbook), LookAroundPreview(scene: $escena) cargada con MKLookAroundSceneRequest(coordinate:) en .task(id: seleccion) con cache por id; si nil (sin cobertura/sin red) cae a MapaLocal con elevation .realistic. Selección de pin con Haptics.selection. Expone init(locales:, elegido: Binding<String?>) para que el integrador lo use en el paso Sitio y hora. New ios/Kith/Views/Ruta/LocalDetalle.swift: vista compacta reutilizable \"El sitio\" (Look Around a pantalla completa con .lookAroundViewer(isPresented:) dentro de la app + botón \"Ver ruta\" que abre RutaView) para montarla en AntesDelCafe.",
   "effort_hours": 2,
   "hooks_needed": "MeetupDetailView.swift (protegido) línea ~108: sustituir `MapaLocales(locales: q.locales, elegido: localId)` por `SelectorLocales(locales: q.locales, elegido: $localId)` (frame altura 260, clipShape del tema). En la tarjeta de quedada confirmada / AntesDelCafe, añadir `LocalDetalle(local: local, quedada: q)`.",
   "new_files": [
    "ios/Kith/Views/Ruta/SelectorLocales.swift",
    "ios/Kith/Views/Ruta/LocalDetalle.swift"
   ],
   "server_changes": "Opcional: revisar coordenadas de server/api/locales.ts (el propio archivo avisa de que son aproximadas) para que Look Around caiga en la puerta correcta."
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "cancelar-reprogramar-un-toque",
   "title": "Cancelar o reprogramar en un toque, y Kith vuelve a proponer al momento",
   "why": "POST /api/quedadas/:id/cancelar ya existe en el servidor (server/api/app.ts:813) y en shared/api.md, pero no está en KithService ni en APIClient, así que hoy la app no puede cancelar un café. El playbook pide \"Si no puedes, avisa a Marta: un toque y reprogramáis\", el copy \"Pasa. Lo dejamos para otra.\", no decir nunca quién canceló y que el motor vuelva a proponer en el momento. Si no se puede cancelar, la gente simplemente no aparece (no-show), y eso es lo peor para la métrica principal (cafés que se toman de verdad).",
   "how": "iOS: (1) Services/APIClient.swift: añadir `func cancelar(quedada id: String) async throws -> Quedada { try await post(\"/api/quedadas/\\(esc(id))/cancelar\", [String:String]()) }` y declararlo en KithService con una implementación por defecto que lance un error. (2) Hoja nueva en Features/Reprogramar/ReprogramarSheet.swift sobre kithGlass y FondoKith(fondo: .noche) con dos acciones del mismo peso. a) \"Cambiar la hora\": 3 chips con los siguientes huecos de la disponibilidad común; se calculan con Logic/Franjas.swift (ya existe `candidatos(desde:)`, hay que exponer una versión pública que devuelva las 3 primeras fechas a 2-4 días o más). Llama al endpoint `proponer(quedada:localId:hora:)` que ya existe, con el mismo local. b) \"Esta vez no puedo\": se mantiene pulsado 0,25 s, Haptics.light y llama a cancelar(). Si el servidor confirma, pantalla de cierre \"Pasa. Lo dejamos para otra. Kith ya está buscando a alguien para ti.\" con Haptics.success suave. Si falla, texto en línea \"No se pudo guardar, lo reintento\" y reintento al volver a .active. No se dice nunca quién canceló: la otra persona, al refrescar, ve estado `cancelada` y la app enseña \"Esta semana no ha cuadrado\". (3) AppModel (Services, editable): `cancelarQuedada(_:)` quita la quedada de la lista local antes de que llegue la respuesta (es una decisión que depende solo de ti), cancela los recordatorios locales con Recordatorios.swift y vuelve a pedir propuestas.",
   "effort_hours": 2.5,
   "hooks_needed": "En Views/Meetups/MeetupDetailView.swift, debajo de la acción principal, añadir un enlace secundario: `Button(\"¿No puedes? Cámbialo en un toque\") { hojaReprogramar = true }.sheet(isPresented: $hojaReprogramar) { ReprogramarSheet(quedada: q) }` (tres líneas más el @State). En MeetupsView, una fila con estado .cancelada debería decir \"Esta semana no ha cuadrado\" y no \"Cancelada\".",
   "new_files": [
    "ios/Kith/Features/Reprogramar/ReprogramarSheet.swift",
    "ios/Kith/Features/Reprogramar/ReprogramarModelo.swift",
    "ios/KithTests/ReprogramarTests.swift"
   ],
   "server_changes": "server/api/app.ts, ruta cancelar: después del UPDATE, (a) `motor.registrarSenal({de: yo, a: otro, tipo: \"cancela\"})` como señal interna de no-show/cancelación que nunca se expone; hay que añadir \"cancela\" al tipo en server/agents/index.ts. (b) Volver a proponer en el momento a los dos: en segundo plano y sin bloquear la respuesta, `gastando(x, m => m.proponerPara(x))` para yo y para el otro, filtrando por compartenComunidad y excluyendo al par en la misma semana; en modo demo sale de la cache o del stub. (c) Test en api.test.ts: después de cancelar, GET /api/propuestas de los dos trae una propuesta nueva que no es el mismo par, y la respuesta de cancelar no contiene ningún campo que diga quién canceló. Test en test:motor: no hay rematch del mismo par dentro de la semana. Actualizar shared/api.md con la nota de que el motor vuelve a proponer."
  },
  {
   "key": "sitios-kith-mapkit",
   "title": "Sitios Kith: mapa de locales dentro de la app con minutos justos para los dos y la oferta del local aliado",
   "why": "GET /api/locales (app.ts:875) no se llama desde la app. Además, `Local.patrocinado`, `oferta`, `foto_url` y `minutos_a/minutos_b` se decodifican en Models.swift pero ninguna vista los usa (lo comprobé con grep: `patrocinado` solo aparece en Models). Con esto se cubren tres cosas. El playbook pide \"tres chips sugeridos por el motor y un mapa MapKit dentro de la app con los locales (GET /api/locales)\". El copy de cuidado pide \"a 6 min de ti, en tu franja de comida\". Y el 25 % de negocio gana una fuente de ingresos visible en la demo: locales aliados que pagan por aparecer primero y ofrecen algo al café de Kith.",
   "how": "Features/Sitios/SitiosKithView.swift: un `Map` de MapKit (iOS 17+) con anotaciones propias (gota KithArtwork en Theme.accent; el aliado lleva un anillo y la etiqueta \"Sitio aliado\"), estilo `.mapStyle(.standard(pointsOfInterest: .excludingAll, emphasis: .muted))` y tema noche. Debajo, un carrusel horizontal finito (máximo 5, que es lo que devuelve ordenarLocales) de tarjetas kithGlass con nombre, barrio, foto (AsyncImage de foto_url si la hay), la línea de justicia \"A 6 min de ti · a 8 de tu kith\" (minutos_a/minutos_b, que según server/api/locales.ts:56 son desde quien mira y desde el otro) y el chip de oferta (\"Café de bienvenida -20 %\") solo si existe. La sugerencia de Kith llega preseleccionada. Al tocar otra, se ve la ruta a pie en el propio mapa (MKDirections.Request con transportType .walking, MapPolyline con el trazo en accent) y \"Proponer aquí\" llama a `proponer(quedada:localId:hora:)` con la hora actual. Servicio: `func locales(quedada: String?) async throws -> [Local]` en APIClient/KithService (GET /api/locales?quedada=). Sin quedada, el mismo componente sirve de \"Tus sitios cerca\" en Yo. No hay ni un enlace a Apple Maps ni a Google Maps.",
   "effort_hours": 2.5,
   "hooks_needed": "En Views/Meetups/MeetupDetailView.swift, sustituir `MapaLocales(locales: q.locales, elegido: localId)` por `SitiosKithView(quedada: q, elegido: $localId)`, o añadir un botón \"Ver sitios en el mapa\" que lo abra en una hoja (una línea más el @State).",
   "new_files": [
    "ios/Kith/Features/Sitios/SitiosKithView.swift",
    "ios/Kith/Features/Sitios/TarjetaSitio.swift",
    "ios/Kith/Features/Sitios/RutaAPie.swift"
   ],
   "server_changes": "Opcional y pequeño: en server/api/locales.ts, comprobar que al menos 1-2 locales del kit de demo tienen `patrocinado: true` y una `oferta` realista, para que la demo enseñe el modelo de negocio. Añadir un test en api.test.ts: GET /api/locales?quedada= devuelve primero los patrocinados, y minutos_a cambia según quién lo pida (simetría). Hay que documentar en shared/api.md que minutos_a es \"desde quien mira\"."
  },
  {
   "key": "pulso-comunidad-anticipacion",
   "title": "Pulso de la comunidad: tarjeta de anticipación con datos reales y acumulados",
   "why": "El playbook pide que, cuando no hay nada que hacer o nadie_encaja=true, se enseñe una tarjeta de anticipación (\"Tu próximo kith llega el lunes a las 9:00\") con \"progreso real de la comunidad y la fecha de la próxima propuesta\", con contadores que nunca bajan. El servidor ya tiene GET /api/stats (altas por comunidad, ruta pública), pero la app no lo usa, y no hay ningún endpoint que dé cafés o presentaciones acumuladas. Esto llena el vacío sin feed ni scroll, y da validación social honesta: no son contadores de demanda falsos sobre ti, son actos reales de la comunidad.",
   "how": "Servidor: GET /api/pulso nuevo y autenticado → `{ comunidad: string, miembros: number, cafes_total: number, cafes_semana: number, presentaciones_cafe: number, proxima_propuesta: string /* ISO, próximo lunes 9:00 Europe/Madrid */, tus: { cafes: number, personas: number, presentaciones: number } }`. Son agregados con SQL sobre conexiones/presentaciones/usuarios filtrados por la primera comunidad del usuario, sin ningún id ni nombre. En modo demo, la red sembrada de R031 ya aporta números reales del kit (335 encuentros). iOS: Services/APIClient + KithService `pulso()`, Features/Pulso/AnticipacionCard.swift con un anillo dentro de FondoKith que se llena según lo que queda hasta proxima_propuesta (TimelineView cada minuto, sin segundos para no meter presión) y una frase acumulada (\"Esta semana, 23 cafés en Claude Community Madrid\" y \"Tú: 7 cafés · 5 personas · 2 presentaciones\"). Con menos de 3 kith no se enseña tu número, sino el siguiente paso. Termina con un cierre: \"Todo listo. Nos vemos el lunes.\" También sirve como cuerpo para nadie_encaja: \"Esta semana nadie encaja del todo. Prefiero no hacerte perder un café.\"",
   "effort_hours": 2,
   "hooks_needed": "En Views/Proposals/ProposalsView.swift, en la rama vacía o con nadieEncaja, mostrar `AnticipacionCard(nadieEncaja: semana.nadieEncaja)` (una línea). Si existe una home, ponerla como tarjeta de \"siguiente paso\" cuando no haya acción pendiente.",
   "new_files": [
    "ios/Kith/Features/Pulso/AnticipacionCard.swift",
    "ios/Kith/Features/Pulso/PulsoModelo.swift",
    "server/api/pulso.ts",
    "server/api/pulso.test.ts"
   ],
   "server_changes": "server/api/pulso.ts exporta `rutasPulso(db)`, con el mismo patrón que presentaciones.rutas, y se mete en el array de rutas de app.ts (una línea). La función proximoLunes9Madrid() usa Intl con timeZone 'Europe/Madrid'. Tests: los contadores no bajan después de cancelar una quedada; sin conexiones devuelve ceros, no un error; no sale ningún id de persona. Añadir la fila a la tabla de shared/api.md."
  },
  {
   "key": "ajustar-lo-que-busco",
   "title": "\"Ajustar lo que busco\": editor de busca/ofrece en 30 s que vuelve a proponer",
   "why": "El playbook pide que \"Esta semana no\" lleve a \"Ajustar lo que busco\" en vez de a un callejón sin salida, y que el onboarding recoja \"Esta semana me vendría bien…\". POST /api/perfil y POST /api/repaso existen, pero hoy solo se usan en el alta y en el repaso de Yo. No hay forma de cambiar busca/ofrece después del alta, y el `candidatos` que devuelve /api/perfil solo se enseña una vez, en EnvioView. Si la gente afina lo que busca, las propuestas son mejores y hay más \"me sirvió\".",
   "how": "Features/AjustarBusqueda/AjustarBusquedaSheet.swift: chips editables precargados con `app.usuario.busca/ofrece`. Se añaden escribiendo o con voz usando Services/Voice.swift, que ya existe, y se quitan con un toque. Lleva una línea de \"Esta semana me vendría bien…\" de 140 caracteres como máximo, que va por POST /api/repaso. Al guardar se llama a `perfil(rol:ciudad:busca:ofrece:regla:)` con el rol y la ciudad actuales. La respuesta trae `candidatos`, que se enseña con el odómetro ya hecho (o un Text con contentTransition(.numericText())) como \"Kith buscará entre 1.240 perfiles con esto\" y Haptics.success cuando el servidor confirma. Cierre: \"Te hemos escuchado. Tu próxima propuesta ya lo tiene en cuenta.\" Se valida en local con Model/Validacion.swift (sin URL, email ni teléfono) antes de enviar, para no gastar el límite de 6 por hora; si llega un 429, se enseña el texto del servidor en línea.",
   "effort_hours": 2,
   "hooks_needed": "En Views/Proposals/ProposalCard.swift o en ProposalsView, debajo de \"Esta semana no\": `Button(\"Ajustar lo que busco\") { ajustar = true }.sheet(isPresented: $ajustar) { AjustarBusquedaSheet() }`. En Views/Me/MeView.swift, una fila \"Lo que busco y ofrezco\" que abra la misma hoja.",
   "new_files": [
    "ios/Kith/Features/AjustarBusqueda/AjustarBusquedaSheet.swift",
    "ios/Kith/Features/AjustarBusqueda/ChipsEditables.swift"
   ],
   "server_changes": "Revisar en server/api/app.ts que POST /api/perfil, cuando lo llama un usuario que ya tiene perfil, invalida sus propuestas `pendiente` de la semana actual que no se han visto y llama a proponerPara(yo) en segundo plano, sin tocar las aceptadas ni los match. Añadir un test en api.test.ts (cambiar busca no borra un match ni una quedada viva) y una nota en shared/api.md: \"/api/perfil también sirve para editar después del alta\"."
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "widget-proximo-kith",
   "title": "Widget \"Tu próximo kith\" (pantalla de inicio y bloqueo)",
   "why": "El playbook pide que la espera tenga nombre y se saboree ('Tu próximo kith llega el lunes a las 9:00', 'En 2 días, café en Pez Tortilla') sin feeds ni badges. Un widget da esa anticipación sin abrir la app ni empujar aperturas: es la tarjeta de 'siguiente paso' de la home, en la pantalla de inicio. Al tocarlo te lleva dentro de Kith al punto exacto (quedada o ruta), nunca fuera. Para el jurado es una integración nativa muy visible en la demo y el vídeo.",
   "how": "1) project.yml: target nuevo `KithWidgets` (type: app-extension, platform iOS, sources ios/KithWidgets, PRODUCT_BUNDLE_IDENTIFIER $(KITH_BUNDLE_ID).widgets, Info.plist con NSExtension > NSExtensionPointIdentifier com.apple.widgetkit-extension). Va embebido en Kith (dependencies: - target: KithWidgets, embed: true). Las dos entitlements llevan `com.apple.security.application-groups: [group.$(KITH_BUNDLE_ID)]`. En Debug, Automatic signing crea el grupo sola; el perfil manual de Release ('kith appstore') hay que regenerarlo con App Groups más un perfil para .widgets, y eso se anota. 2) Archivo compartido ios/Shared/ProximoKith.swift, en los dos targets: `nonisolated struct ProximoKith: Codable, Sendable { enum Fase { anticipacion, propuesta, eligiendo, confirmada, hoy, cerca } ; fase; titulo; detalle; fecha: Date?; local: String?; quedadaId: String?; proximaPropuesta: Date }`, con load/save en `UserDefaults(suiteName: \"group.\" + bundle)`. Nunca lleva nombre ni datos de la otra persona (anonimato): solo el local, la hora y la fase. 3) ios/Kith/Services/ProximoKithStore.swift: `func actualizar(quedadas:[Quedada], propuestas: PropuestasSemana?)` aplica la máquina de estados del playbook (eligiendo > confirmada más próxima > propuesta pendiente > anticipación con el siguiente lunes 9:00 Europe/Madrid), guarda y llama a `WidgetCenter.shared.reloadAllTimelines()`. Se llama desde Recordatorios.sincronizar (que es un Service, así que no toca archivos protegidos). También desde AppModel.reprobarServidor(recargar:) al volver a .active, que hace un fetch ligero de quedadas() y propuestas(). 4) ios/KithWidgets/KithWidgets.swift: `@main WidgetBundle`, un `StaticConfiguration` con familias systemSmall, systemMedium, accessoryRectangular, accessoryCircular e accessoryInline. TimelineProvider con entradas por fase: la cuenta atrás es un texto que nombra la experiencia, con `Text(fecha, style: .relative)` solo para 'hoy'. El anillo de anticipación es un Gauge que se llena de lunes a lunes. Fondo `containerBackground` con degradado azul y tipografía Allo: los .ttf se añaden al target del widget con UIAppFonts. Logo KithArtwork en una tinta, a partir de una copia del SVG en un asset catalog del widget. 5) `widgetURL(URL(string: \"kith://quedada/Q123\"))` o `kith://hoy`; el router está en la feature de avisos con acciones. 6) Test en KithTests/ProximoKithTests.swift: prioridad de fases y siguiente lunes 9:00 en Madrid, también en domingo y en lunes a las 9:01.",
   "effort_hours": 2.5,
   "new_files": [
    "ios/KithWidgets/KithWidgets.swift",
    "ios/KithWidgets/ProximoKithWidget.swift",
    "ios/KithWidgets/Info.plist",
    "ios/KithWidgets/KithWidgets.entitlements",
    "ios/KithWidgets/Assets.xcassets",
    "ios/Shared/ProximoKith.swift",
    "ios/Kith/Services/ProximoKithStore.swift",
    "ios/KithTests/ProximoKithTests.swift"
   ],
   "hooks_needed": "Sin hooks en archivos protegidos: el snapshot se refresca desde Recordatorios.sincronizar y AppModel.reprobarServidor (Services). Lo que necesita el integrador: (a) project.yml, añadir el target KithWidgets, el embed en Kith, ios/Shared en los dos targets y application-groups en Kith.entitlements; (b) CFBundleURLTypes con el esquema `kith` en Info.plist (properties de project.yml); (c) para que el toque del widget navegue, una línea en KithApp.swift sobre RootView: `.onOpenURL { EnlacesKith.abrir($0, en: app) }`. Esa línea es la misma que necesita la feature de avisos con acciones.",
   "server_changes": "Ninguno. Opcional: que GET /api/propuestas devuelva `proxima: ISO` con la fecha de la siguiente propuesta, para no calcular el lunes en el cliente."
  },
  {
   "key": "live-activity-dia-del-cafe",
   "title": "Live Activity del día del café (Dynamic Island y pantalla de bloqueo)",
   "why": "El día del café es el momento de más tensión y el playbook lo quiere guiado y tranquilo: 'Ruta → Llegué → Buscar → Tap', 'Estás a 4 min. Ella también va de camino', y un gradiente confirmada → llegado → conectados. Una Live Activity mantiene ese paso a la vista con el móvil bloqueado y por el camino, sin que tengas que reabrir la app, y cada toque vuelve a la ruta o a la brújula dentro de Kith. Se termina sola al conectar ('Guarda el móvil, disfruta'): la sesión tiene un final.",
   "how": "Reutiliza el target KithWidgets de la feature anterior: hace falta para ActivityKit. 1) project.yml: añadir `NSSupportsLiveActivities: true` en las properties de Info.plist de Kith. 2) ios/Shared/CafeActividad.swift: `nonisolated struct CafeAtributos: ActivityAttributes { let quedadaId: String; let local: String; let hora: Date; struct ContentState: Codable, Hashable { var paso: Int /*1 ruta,2 llegué,3 buscar,4 juntos*/; var otroLlegado: Bool; var texto: String } }`. Sin nombre de la otra persona: es a ciegas. 3) ios/Kith/Services/CafeEnVivo.swift (MainActor): `func sincronizar(_ q: Quedada)` hace esto: si q.estado == .confirmada y faltan ≤ 90 min, `Activity.request(attributes:content:pushType: nil)` con staleDate = hora + 2 h. Con estado .llegado o otroLlegado, `activity.update` y paso 2 o 3, con texto 'Ya está allí' o 'Va de camino'. Con .conectados o .cancelada, `activity.end(dismissalPolicy: .after(+15 min))` y el texto 'Guarda el móvil, disfruta' (si es cancelada: 'Lo dejamos para otra'). Es idempotente por quedadaId (busca en Activity<CafeAtributos>.activities). Lo llaman Recordatorios.sincronizar y, de paso, el sondeo de 2 s de Buscar, que ya pasa por Services/Encounter.swift: update solo si cambia el estado. Todo en local, sin APNs. 4) ios/KithWidgets/CafeLiveActivity.swift: `ActivityConfiguration(for: CafeAtributos.self)`. Lock screen: barra de 4 pasos con el actual en Theme accent, 'Café en {local} · {hora}' y `Text(timerInterval:)` solo como hora de llegada, nunca como presión. Dynamic Island compact: logo y minutos; expanded: pasos y dos `Link`s, `kith://quedada/ID/ruta` y `kith://quedada/ID/buscar`. 5) Plan B sin red: el estado se actualiza solo con la app abierta, así que la actividad dice la hora y el sitio, que no caducan. 6) Test: el mapeo estado→ContentState en una función pura `CafeEnVivo.contenido(para:ahora:) -> ContentState?`, probada en KithTests.",
   "effort_hours": 2,
   "new_files": [
    "ios/Shared/CafeActividad.swift",
    "ios/Kith/Services/CafeEnVivo.swift",
    "ios/KithWidgets/CafeLiveActivity.swift",
    "ios/KithTests/CafeEnVivoTests.swift"
   ],
   "hooks_needed": "project.yml: NSSupportsLiveActivities: true en Info.plist de Kith y CafeLiveActivity añadido al WidgetBundle (archivo nuevo, no protegido). Los Links `kith://quedada/ID/ruta|buscar` necesitan la línea `.onOpenURL` de KithApp.swift (es la misma de las otras features) y que el router abra la quedada (app.quedadaAbierta = id; app.selectedTab = .quedadas). Para el subdestino ruta/buscar, MeetupDetailView (protegido) tiene que leer una propiedad nueva `app.destinoQuedada: DestinoQuedada?` (.ruta/.buscar) en su .onAppear y presentar la vista de ruta o NearbyFinder. Son unas 3 líneas que pone el integrador.",
   "server_changes": "Ninguno (todo en local con ActivityKit y pushType nil)."
  },
  {
   "key": "avisos-con-acciones-y-enlaces",
   "title": "Avisos con acciones, router de enlaces kith:// y pantalla \"Avisos\"",
   "why": "Hoy solo hay un recordatorio 1 h antes, el toque abre la app en la pestaña que sea y el permiso se pide al confirmar. El playbook pide avisos solo de eventos reales: propuesta del lunes a las 9:00 (y nunca otra vez si ya la viste), víspera, 45-60 min antes con la ruta dentro de la app, un tope de unas 4 a la semana fuera del día del café y una pantalla 'Avisos' en la que cada tipo se activa por separado con su 'para qué'. Con acciones en la notificación ('Ver ruta', 'Reprogramar') el toque te deja dentro de Kith en la pantalla exacta, sin pasar por Apple Maps. El mismo router sirve para el widget, la Live Activity y Siri.",
   "how": "1) ios/Kith/Services/EnlacesKith.swift: `enum DestinoKith { hoy, propuesta, quedada(id, sub: .detalle/.ruta/.buscar/.reprogramar), red, presentaciones }`, `static func parse(URL) -> DestinoKith?` (esquema kith://) y `static func abrir(_:en app: AppModel)`, que pone selectedTab, quedadaAbierta, cambiarQuedada (ya existe: sirve para reprogramar) y la propiedad nueva `destinoQuedada`, añadida en AppModel.swift (Services). 2) Recordatorios.swift (Service, nuestro): pasa de un aviso a un plan de avisos. `static func plan(quedadas:, propuestaPendiente:, vistaPropuesta:, ahora:, prefs:) -> [AvisoQuedada]` incluye: víspera a las 20:00 ('Mañana, café en {local} a las {hora}'), 50 min antes ('Sales en un rato. La ruta está en Kith'), lunes 9:00 Madrid ('Tu kith de esta semana ya está aquí') solo si no hay propuesta vista esta semana, y se borra en cuanto GET /api/propuestas la devuelve con la vista abierta. Hay un tope de 4 a la semana (ISO week) fuera del día del café, por orden de prioridad. AvisoQuedada gana `categoria` y `enlace`, que van en userInfo. Las categorías se registran en `UNUserNotificationCenter.setNotificationCategories`: KITH_CAFE con 'Ver ruta' (.foreground) y 'Reprogramar' (.foreground), KITH_PROPUESTA con 'Ver' (.foreground). El permiso deja de pedirse en sincronizar: hay un `func pedirPermisoEnContexto()` que llama la pantalla de match ('¿Te aviso cuando Marta elija hora?'). 3) AvisosDelegate.swift (App/, no está en la lista de protegidos): se añade `userNotificationCenter(_:didReceive:)`, que lee userInfo['enlace'] y lo publica en un `EnlacesKith.pendiente` @MainActor, que RootView consume. Si no hay hook, AppModel.arrancar/reprobarServidor lo consume al pasar a .active, así que funciona sin tocar KithApp. 4) ios/Kith/Features/Avisos/AvisosView.swift: lista de toggles (Tu kith del lunes, Víspera, Antes de salir, Gracias recibidas, Presentaciones) con el 'para qué' de cada uno en kithTexto y fondo kithGlass. Se guarda en UserDefaults `kith.avisos.*` y se resincroniza al cambiar. Si el permiso está denegado, una línea en tono noche y un botón 'Abrir Ajustes': es la única salida permitida y la pide el sistema. 5) Tests en RecordatoriosTests: tope de 4, no repetir la propuesta vista, víspera a las 20:00 Madrid y nada con menos de 5 min.",
   "effort_hours": 2.5,
   "new_files": [
    "ios/Kith/Services/EnlacesKith.swift",
    "ios/Kith/Features/Avisos/AvisosView.swift",
    "ios/KithTests/EnlacesKithTests.swift"
   ],
   "hooks_needed": "(a) KithApp.swift, en RootView: `.onOpenURL { EnlacesKith.abrir($0, en: app) }` (1 línea). (b) MeView (protegido): una fila `NavigationLink(\"Avisos\") { AvisosView() }`. (c) MatchView (protegido): `await Recordatorios.shared.pedirPermisoEnContexto()` detrás del texto '¿Te aviso cuando elija hora?' (1 línea). (d) MeetupDetailView (protegido) lee `app.destinoQuedada` en su .onAppear para abrir ruta, brújula o reprogramar (unas 3 líneas). (e) project.yml: CFBundleURLTypes con CFBundleURLSchemes [kith].",
   "server_changes": "Ninguno imprescindible. Opcional: en GET /api/propuestas, `vista_en: ISO` por propuesta para no volver a avisar en otro dispositivo."
  },
  {
   "key": "siri-app-intents",
   "title": "Siri y Atajos: \"¿Cuándo es mi café?\", \"Llévame a mi café\", \"Busca a mi kith\"",
   "why": "De camino, con las manos ocupadas, preguntar a Siri por tu café y que te abra la ruta de Kith (no la de Apple Maps) es justo 'todo dentro de la app'. Las App Intents además salen en Spotlight y en la app Atajos sin configurar nada, y sirven de acción del botón de Acción del iPhone ('Busca a mi kith' abre la brújula NearbyFinder). Siri responde con un snippet de la marca y sin abrir la app cuando solo quieres saber la hora: valor real, no aperturas.",
   "how": "Va en el target de la app, sin extensión (iOS 17, AppIntents). 1) ios/Kith/Features/Siri/KithIntents.swift: (a) `ProximoCafeIntent: AppIntent` (openAppWhenRun false) lee ProximoKith del App Group, o de UserDefaults si aún no está el widget, y devuelve `.result(dialog: IntentDialog(\"Tu café es mañana a las 18:30 en Pez Tortilla\"), view: ProximoCafeSnippet())`, con texto de anticipación si no hay café ('Tu próximo kith llega el lunes a las 9:00'). (b) `IrAMiCafeIntent` (openAppWhenRun true, @MainActor perform) hace `EnlacesKith.pendiente = .quedada(id, .ruta)` y abre la ruta MapKit dentro de Kith. (c) `BuscarMiKithIntent` hace lo mismo con .buscar y solo existe si hay una quedada hoy: si no, contesta 'Hoy no tienes café. El próximo es el jueves'. (d) Opcional `ProponerOtraHoraIntent` → .reprogramar ('Pasa. Lo dejamos para otra'). 2) `KithAtajos: AppShortcutsProvider` con frases en español que incluyen `\\(.applicationName)`: '¿Cuándo es mi café en \\(.applicationName)?', 'Llévame a mi café con \\(.applicationName)', 'Busca a mi kith en \\(.applicationName)'. shortcutTileColor .blue e iconos SF. 3) ProximoCafeSnippet.swift: una vista pequeña con degradado azul, Allo, local, hora y el anillo de anticipación (comparte componentes con el widget a través de ios/Shared). 4) Donaciones: `IntentDonationManager` al confirmar quedada, desde Recordatorios.sincronizar, para que Siri lo sugiera la víspera. 5) Tests en KithTests: el texto del diálogo para cada fase de ProximoKith (función pura `KithIntents.dialogo(para:)`). 6) La App Shortcuts preview en Atajos se puede enseñar en la demo en directo sin red, porque lee el snapshot local.",
   "effort_hours": 2,
   "new_files": [
    "ios/Kith/Features/Siri/KithIntents.swift",
    "ios/Kith/Features/Siri/KithAtajos.swift",
    "ios/Kith/Features/Siri/ProximoCafeSnippet.swift",
    "ios/KithTests/KithIntentsTests.swift"
   ],
   "hooks_needed": "Ninguno en archivos protegidos si EnlacesKith.pendiente se consume en AppModel al pasar a .active (es la feature de avisos). Para navegar al instante con la app ya abierta, conviene la misma línea `.onOpenURL`/observador en KithApp.swift. Depende de ios/Shared/ProximoKith.swift (feature del widget). Si esa feature no entra, KithIntents lee directamente un UserDefaults estándar escrito por ProximoKithStore.",
   "server_changes": "Ninguno."
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "ritual-lunes",
   "title": "El lunes de Kith: ritual semanal fijo con anillo de anticipación y aviso único de las 9:00",
   "why": "Hoy la cita semanal existe solo como texto en Logic/Geocerca.swift (\"Nuevas el lunes · n días\"), y Recordatorios.swift solo avisa 1 h antes de un café confirmado. Nada convierte el lunes en un ritual. La regla 1 del playbook (ritmo fijo y predecible, la sorpresa va en el contenido) y la home de \"siguiente paso\" necesitan una sola fuente que diga qué toca ahora. Si no hay nada que hacer, la sesión debe acabar en una tarjeta de anticipación cálida en vez de en un vacío, y la propuesta tiene que avisar el lunes a las 9:00 una sola vez, nunca otra vez si ya se vio.",
   "how": "1) Logic/SiguientePaso.swift: una función pura nonisolated `siguientePaso(usuario:, propuestas: PropuestasRespuesta, quedadas: [Quedada], red: [Conexion], ahora: Date, zona: Europe/Madrid) -> Paso`. Es un enum con prioridad fija: .propuestaNueva(Propuesta) > .elegirHora(Quedada) (estado propuesta/eligiendo, yo_acepto false) > .hoyCafe(Quedada) (confirmada, mismo día) > .antesDelCafe(Quedada, dias) > .cerrarCafe(Conexion) (servido == nil y cuando hace más de 2 h) > .nadieEncaja(proximoLunes) > .esperando(proximoLunes, fraccion). `fraccion` = tiempo transcurrido entre el lunes anterior a las 9:00 y el siguiente lunes a las 9:00 en Madrid. Es determinista: abrir la app más veces no cambia nada. 2) Features/Semana/TarjetaSiguientePaso.swift: una tarjeta kithGlass con un solo botón Theme.accent. Su variante .esperando dibuja un anillo de trazo (Circle().trim(0, fraccion)) sobre FondoKith(fondo: .propuestas) con \"Tu próximo kith llega el lunes a las 9:00\" y el cierre \"Todo listo. Nos vemos el lunes.\". La variante .nadieEncaja dice \"Esta semana nadie encaja del todo. Prefiero no hacerte perder un café.\" y ofrece \"Repasar tus kith\" / \"Hacer una presentación\" (cambia app.selectedTab). El copy de cada caso sale de un diccionario en el mismo archivo. 3) Services/AvisoLunes.swift: reutiliza el protocolo CentroAvisos de Recordatorios.swift y programa UN solo UNCalendarNotificationTrigger para el próximo lunes a las 9:00 (Europe/Madrid, repeats=false) con id `kith.lunes`. Se reprograma cada vez que se sincroniza. Si la propuesta de esa semana ya está vista (UserDefaults `kith.semanaVista = \"2026-W50\"`, que se escribe al mostrar la tarjeta .propuestaNueva), el aviso salta a la semana siguiente. No pide permiso por sí mismo: solo programa si ya está autorizado (el permiso se pide en el match, según el playbook). Respeta el ritmo y la pausa si existe la feature ritmo-temporada (campo `ritmo` de Usuario opcional). 4) KithTests/SiguientePasoTests.swift: el orden de prioridades, la fracción el domingo a las 23:00 y el lunes a las 9:01 (cambio de hora incluido), que con propuesta vista no se reprograma el aviso de esa semana y que el aviso nunca sale dos veces.",
   "effort_hours": 2.5,
   "hooks_needed": "Views/Proposals/ProposalsView.swift: al principio del ScrollView/VStack, `TarjetaSiguientePaso()` (1 línea; lee AppModel del entorno y recibe propuestas/quedadas por parámetro si ProposalsView ya las tiene cargadas: `TarjetaSiguientePaso(propuestas: respuesta, quedadas: quedadas)`). App/KithApp.swift: en el .onChange(of: scenePhase) == .active existente, `Task { await AvisoLunes.shared.sincronizar(app) }` (1 línea).",
   "new_files": [
    "ios/Kith/Logic/SiguientePaso.swift",
    "ios/Kith/Features/Semana/TarjetaSiguientePaso.swift",
    "ios/Kith/Services/AvisoLunes.swift",
    "ios/KithTests/SiguientePasoTests.swift"
   ],
   "server_changes": "Ninguno obligatorio. Opcional: GET /api/propuestas añade `proxima: ISO` (el lunes siguiente a las 9:00 en Madrid, calculado con enMadrid() de huecos.ts) para que el servidor y la app coincidan. Se documenta en shared/api.md como v1.5 opcional."
  },
  {
   "key": "antes-del-cafe",
   "title": "Antes del café: pistas diarias, avatar ciego que se enfoca, \"qué te gustaría llevarte\" y rompehielos sellado",
   "why": "Entre el match y el café hoy no pasa nada: la quedada solo trae `pregunta` y una hora que Kith pone en la primera franja común, al menos 1 h después (huecos.ts horaParaQuedada), así que casi siempre cae mañana. El playbook pide saborear la espera: los cafés entre 2 y 4 días después, una pista nueva al día, la intención escrita que se recupera en el cierre y las respuestas al rompehielos reveladas juntas en el tap. Con eso la anticipación lleva a un café mejor en vez de a más aperturas vacías.",
   "how": "Servidor: 1) huecos.ts: añadir `minDias` a horaParaQuedada (por defecto 2, máximo 4). Busca la primera franja común en [ahora+2d, ahora+4d]. Si no hay, la de cualquiera de los dos en esa ventana. Si tampoco, ahora+2d a las 18:00. Las quedadas del agitar y las de presentación siguen como están. Los tests de huecos y de api.test se adaptan. 2) GET /api/quedadas/:id/previa → `{ dia: 0..3, pistas: string[], apertura: string, intencion?: string, mi_respuesta?: string, otra_respuesta?: string }`. Las pistas salen de forma determinista de los datos de la propuesta ya filtrados (te_aporta, citas verificadas del_otro, sector y nivel de la Ficha, porque_para_ti), pasan por anonimato.ts (textoVisible / el mismo filtro de prohibidos que verPropuesta) y se desbloquean una por día desde la creación de la quedada: `pistas.slice(0, dia+1)`. Nada de azar. `apertura` = la pregunta de la propuesta. `otra_respuesta` solo se manda cuando la conexión existe (después del tap). 3) POST /api/quedadas/:id/previa `{ intencion?: ≤140, respuesta?: ≤280 }`, limpiado con limpiar() como el repaso. Se guarda en una tabla nueva `previas (quedada_id, usuario, intencion, respuesta, PRIMARY KEY(quedada_id, usuario))` en db.ts. En demo, la persona del kit tiene una respuesta precargada de la caché (porque_para_el_otro recortado). iOS: Features/AntesDelCafe/AntesDelCafeView.swift con a) \"Piensa en esto\" (apertura), b) pistas reveladas con una transición suave, c) AvatarCiegoEnfoque: la imagen AvatarCiego con blur(radius: [18, 10, 4][min(dia,2)]) y escala, siempre sin cara hasta el tap, d) TextField de intención con contador de 140 caracteres, e) respuesta sellada (\"Se abre a la vez que la suya, en el tap\"), y la cuenta atrás con nombre \"En 2 días, café en <local>\" (Formato.fecha). Tranquilidad: \"Casi todo el mundo cree que la charla irá peor de lo que luego va.\" Guardado optimista con háptico light y reintento silencioso. Services/PreviaCafe.swift con el modelo Codable y las llamadas (extensión de APIClient en un archivo nuevo). La respuesta del otro se enseña en RevealView mediante una pequeña vista `RespuestasSelladas(quedadaId:)` expuesta para el integrador. Tests: server/api/previa.test.ts (anonimato: ninguna pista lleva nombre ni empresa; las pistas crecen por día; otra_respuesta oculta antes del tap) y la ventana de 2 a 4 días en huecos.",
   "effort_hours": 2.5,
   "hooks_needed": "Views/Meetups/MeetupDetailView.swift: cuando quedada.estado == .confirmada y faltan más de 2 h, insertar `AntesDelCafeView(quedada: quedada)` debajo del bloque de sitio y hora (1 línea). Views/Encounter/RevealView.swift: debajo del porqué, `RespuestasSelladas(quedadaId: conexion.quedadaId)` (1 línea).",
   "new_files": [
    "ios/Kith/Features/AntesDelCafe/AntesDelCafeView.swift",
    "ios/Kith/Features/AntesDelCafe/AvatarCiegoEnfoque.swift",
    "ios/Kith/Features/AntesDelCafe/RespuestasSelladas.swift",
    "ios/Kith/Services/PreviaCafe.swift",
    "server/api/previa.ts",
    "server/api/previa.test.ts"
   ],
   "server_changes": "huecos.ts horaParaQuedada con ventana de 2 a 4 días; tabla `previas` en db.ts; GET/POST /api/quedadas/:id/previa en app.ts (rutas que delegan en previa.ts); salida por el filtro de anonimato.ts; respuestas precargadas para el kit en el modo demo; documentado en shared/api.md v1.5."
  },
  {
   "key": "cierre-cafe",
   "title": "Qué te llevas de hoy: cierre del café con intención recuperada, ¿te sirvió?, gracias redactadas por Claude y señal cafe_realizado",
   "why": "Hoy el único cierre es POST /api/conexiones/:id/valoracion { servido }, un booleano. La métrica principal del playbook (cafés hechos de verdad y % de \"me sirvió\") y la secundaria (gracias enviadas) no se registran. No hay gracias, y la sesión del día termina en el reveal sin final. Un buen final (peak-end) es lo que hace volver a la semana siguiente por valor y no por compulsión.",
   "how": "Servidor: 1) db.ts: columnas nuevas en conexiones `cierre_a TEXT, cierre_b TEXT` (JSON {logrado: \"si\"|\"parte\"|\"no\", chips: string[], falto?: string}) y la tabla `gracias (id, conexion_id, de, a, texto, creada)`. 2) POST /api/conexiones/:id/cierre `{ logrado, servido, chips, falto? }`: guarda, llama a la ruta de valoracion existente para `servido` (motor.registrarSenal servido/no_servido) y marca cafe_realizado (la conexión existe gracias al tap). Devuelve Conexion con `cierre` y `feedback`: una frase informativa construida con le_aportas de la propuesta original y los chips del otro si ya respondió (\"Le ayudaste con pricing. Eso es justo lo que buscaba.\"). 3) GET /api/conexiones/:id/gracias/borrador → `{ texto }`: plantilla determinista con te_aporta y los chips. Con ANTHROPIC_API_KEY y sin DEMO, una sola llamada corta a Claude por el cliente del motor con fallback a la plantilla, así que offline siempre funciona. 4) POST /api/gracias `{ conexion_id, texto ≤400 }` limpiado con limpiar(), uno por conexión y persona (409 si se repite). GET /api/red añade a cada Conexion `gracias_recibida?: string` y `cierre_pendiente: boolean`. iOS: Features/Cierre/CierreCafeView.swift, una hoja en pasos de una acción cada uno: (1) recupera la intención de previas (\"Querías llevarte: … ¿Lo conseguiste?\" con sí / en parte / no), (2) \"¿Te ha servido?\" con chips (te_aporta de la propuesta + \"otra cosa\") y un \"Qué faltó\" opcional, (3) gracias: TextEditor con el borrador, \"Enviar gracias\" en accent, \"Ahora no\" que vuelve una sola vez (UserDefaults `kith.graciasPospuesta.<id>`) y el microcopy \"Le va a hacer más ilusión de lo que crees.\", (4) final: el feedback del servidor + \"Preséntale a alguien\" (navega a Presentaciones) y el cierre \"Todo listo. Nos vemos el lunes.\". Haptics.success solo cuando el servidor confirma el envío. Features/Cierre/GraciasRecibidaView.swift: tarjeta para quien recibe, que se entrega una a una. Services/CierreCafe.swift: llamadas y la regla `necesitaCierre(conexion, ahora)` (más de 2 h desde `cuando`, cierre_pendiente y origen quedada/presentacion). Tests: server/api/cierre.test.ts (las gracias no se envían dos veces, se limpian, el feedback solo aparece si el otro respondió, la señal llega al motor) y KithTests/CierreTests (regla de las 2 h, \"Ahora no\" una sola vez).",
   "effort_hours": 2.5,
   "hooks_needed": "App/KithApp.swift (o la vista raíz de pestañas): `.modifier(CierrePendienteHost())`. Es un ViewModifier nuevo en Features/Cierre que, al volver a .active, mira GET /api/red y presenta la hoja de la primera conexión con cierre pendiente (1 línea). Views/Network/NetworkView.swift: en la ficha de cada kith, `GraciasRecibidaView(conexion:)` si trae gracias_recibida (1 línea).",
   "new_files": [
    "ios/Kith/Features/Cierre/CierreCafeView.swift",
    "ios/Kith/Features/Cierre/GraciasRecibidaView.swift",
    "ios/Kith/Features/Cierre/CierrePendienteHost.swift",
    "ios/Kith/Services/CierreCafe.swift",
    "ios/KithTests/CierreTests.swift",
    "server/api/cierre.ts",
    "server/api/cierre.test.ts"
   ],
   "server_changes": "Columnas cierre_a/cierre_b y tabla gracias en db.ts; POST /api/conexiones/:id/cierre, GET /api/conexiones/:id/gracias/borrador, POST /api/gracias; GET /api/red con gracias_recibida y cierre_pendiente; en la demo, la persona del kit devuelve las gracias a los 3 s (como CARLA_ACEPTA_MS) para enseñarlo en directo; shared/api.md v1.5."
  },
  {
   "key": "ritmo-temporada",
   "title": "Tu ritmo y tu temporada: pausa sin castigo, progreso que solo suma y semanas que perdonan",
   "why": "PUT /api/yo hoy solo acepta disponibilidad: no hay forma de pedir menos cafés ni de pausar, y el reparto (app.ts, los `llenos` de proponerSemana) propone a todo el mundo cada semana, así que la única salida de quien está saturado es dejar la app. El progreso no se ve en ningún sitio sin puntos. El playbook pide \"Tu ritmo\" (semanal, cada dos semanas o pausa de 1, 2 o 4 semanas), \"Bienvenido de vuelta\", contadores acumulados que nunca bajan, una meta finita por temporada (\"Tu primer círculo: 5 kith\") y un ritmo que perdona (\"5 de las últimas 6 semanas\").",
   "how": "Servidor: 1) db.ts: en usuarios, `ritmo TEXT DEFAULT 'semanal'` y `pausa_hasta INTEGER`. 2) PUT /api/yo acepta además `{ ritmo?: \"semanal\"|\"quincenal\", pausa_semanas?: 0|1|2|4 }` y Usuario devuelve `ritmo` y `pausa_hasta?`. 3) Reparto: en proponerSemana / generación perezosa de GET /api/propuestas (app.ts ~l.394-399), excluir a quien tiene pausa_hasta > ahora, y en quincenal a quien tuvo propuesta la semana ISO anterior. Mientras tanto, GET /api/propuestas devuelve `{ propuestas: [], nadie_encaja: false, pausa_hasta }` para que la app no lo trate como \"nadie encaja\". 4) GET /api/progreso → `{ cafes, personas, presentaciones, gracias_enviadas, semanas_activas: { de: 5, sobre: 6 }, temporada: { meta: 5, llevas: n, completada: bool }, sectores: string[] }`. Todo son agregados de conexiones/presentaciones/gracias y nada decrece. Las semanas en pausa no cuentan en `sobre` (perdona). `sectores` = sectores distintos de tus kith revelados (\"Ahora conoces a alguien de legal, diseño y ventas\"). Test en server/api/ritmo.test.ts: el pausado no recibe propuestas ni rematch, en quincenal salta una semana, los contadores no bajan al cancelar y la pausa no cuenta como semana perdida. iOS: Features/Ritmo/TuRitmoView.swift (selector de tres opciones con el \"para qué\" de cada una; pausa con chips 1/2/4 y el copy \"Pausar no cambia nada de lo que tienes. Cuando vuelvas, Kith te tiene a alguien.\"; guardado optimista). Features/Ritmo/TuTemporadaView.swift: anillo de constelación con n de 5 gotas, celebración Haptics.success + FondoKith(fondo: .match) la primera vez que se completa (persistido para no repetirla) y después una meta opcional nueva. Con 0-2 kith no enseña números sino el siguiente paso (reutiliza SiguientePaso si existe). Línea de competencia con los sectores. Features/Ritmo/BienvenidaDeVuelta.swift: banner único \"Bienvenido de vuelta. El lunes tienes kith.\" cuando pausa_hasta ya pasó y no se ha mostrado. Services/Progreso.swift con el modelo y las llamadas.",
   "effort_hours": 2.5,
   "hooks_needed": "Views/Me/MeView.swift: una fila NavigationLink(\"Tu ritmo\") { TuRitmoView() } en la sección de ajustes (1 línea). Views/Network/NetworkView.swift: `TuTemporadaView()` como cabecera de la lista (1 línea). Views/Proposals/ProposalsView.swift: `BienvenidaDeVuelta()` arriba (1 línea), y si propuestas está vacía con pausa_hasta, no enseñar el estado nadie_encaja.",
   "new_files": [
    "ios/Kith/Features/Ritmo/TuRitmoView.swift",
    "ios/Kith/Features/Ritmo/TuTemporadaView.swift",
    "ios/Kith/Features/Ritmo/BienvenidaDeVuelta.swift",
    "ios/Kith/Services/Progreso.swift",
    "server/api/progreso.ts",
    "server/api/ritmo.test.ts"
   ],
   "server_changes": "Columnas ritmo/pausa_hasta en usuarios; PUT /api/yo ampliado; exclusión de pausados y quincenales en el reparto semanal y en la generación perezosa; GET /api/progreso con agregados que solo suman; Models.swift Usuario con `ritmo`/`pausaHasta` opcionales (Model es editable); shared/api.md v1.5. El modo demo sigue igual: las personas del kit son siempre semanales."
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "sala-en-vivo",
   "title": "La sala en vivo: un sí en el evento es un café ahí mismo, en 10 minutos",
   "why": "El servidor ya tiene check-in, geocerca, /api/eventos/:id/sala (3 fichas ciegas de quién te conviene en la sala) y agitar, pero la sala se queda a medias. Una ficha de la sala es una Propuesta con evento=E001, y al aceptarla responder() -> crearQuedada() -> kithPropone() le pone un local genérico de ordenarLocales y una hora en tu franja de días después (app.ts 413-437). Así que alguien que dice 'me apetece' a una persona que tiene a 20 m acaba citado el jueves en otro bar. Con este arreglo, en el evento se pasa de ver una ficha ciega a quedar ahí, buscaros con la brújula y hacer el tap en menos de 10 minutos. Es el momento más fuerte para la demo en directo de Builderbase y además es real (playbook: 'El día', una acción por pantalla y todo dentro de la app).",
   "how": "SERVIDOR (server/api/app.ts): en responder(), cuando los dos dicen que sí y f.evento es un id de evento (no 'presentacion'), se llama crearQuedada(f, { local: LOCAL_EVENTO.id, estado: 'confirmada' }) y se fija hora = ahora + 10 min redondeado a 5, igual que las quedadas del agitar. Si la otra persona es del kit (esAuto), autoAcepta en 3-5 s en vez del retraso normal y autoLlega cuando yo llego. Las propuestas de sala nunca cuentan en las 3 semanales: comprobar que el SELECT de POR_SEMANA filtra evento IS NULL. Si el usuario pasa, la ficha desaparece de la sala sin que se diga nada a nadie. Tests nuevos en server/api/sala.test.ts (DEMO=1): check-in -> sala -> responder acepta con una persona del kit -> la quedada nace 'confirmada', con local=LOCAL_EVENTO y hora a 10 min o menos; pasar no crea quedada; la sala no gasta las propuestas semanales. shared/api.md: una nota en la fila de /responder. iOS en archivos nuevos: ios/Kith/Features/Sala/SalaEnVivoView.swift, que recibe Evento y [Propuesta] y enseña una sola ficha cada vez (nunca un mazo) con Ficha, porque_para_ti y te_aporta/le_aportas con el mismo peso, 'Me apetece' (accent, mantener pulsado 0,25 s con Haptics que sube) y 'Ahora no' (kithGlass, misma altura). Cuando el servidor confirma el match: FondoKith(fondo: .match), Haptics.success y 'Los dos habéis dicho que sí. En 10 min, junto a la barra.', con un único botón 'Buscarla' que abre el flujo de encuentro existente (EncounterFlowView con quedada_id). Mientras la otra persona no responde: 'Esperando su sí. Sigue disfrutando del evento.' sin spinner; se consulta GET /api/quedadas cada 3 s como mucho 60 s y después: 'Esta vez no ha cuadrado. Te queda otra en la sala.' (nunca se dice que fue un rechazo). Cierre cuando no quedan fichas: 'Estás al día en la sala. Disfruta de la charla.' ios/Kith/Features/Sala/SalaModel.swift (@Observable): carga la sala, responde de forma optimista para lo que es mío y el match solo se enseña cuando el servidor lo confirma.",
   "effort_hours": 2.5,
   "hooks_needed": "En ios/Kith/Views/Event/EventView.swift (protegido): cambiar el bloque `if !sala.isEmpty { ... ForEach(sala.prefix(3)) { p in BlindRow ... } }` (unas líneas 54-60) por `if !sala.isEmpty { SalaEnVivoView(evento: evento, propuestas: sala) }`. No hace falta nada más: SalaEnVivoView abre el encuentro por su cuenta con app.",
   "new_files": [
    "ios/Kith/Features/Sala/SalaEnVivoView.swift",
    "ios/Kith/Features/Sala/SalaModel.swift",
    "server/api/sala.test.ts"
   ],
   "server_changes": "app.ts responder(): una rama para propuestas con evento (quedada 'confirmada' en LOCAL_EVENTO a +10 min y auto-aceptar rápido con el kit); que las propuestas de sala no cuenten en POR_SEMANA; nota en shared/api.md; sala.test.ts."
  },
  {
   "key": "pulso-comunidad",
   "title": "Pulso de la comunidad: lo que se mueve esta semana en Claude Community Madrid, finito y anónimo",
   "why": "El playbook pide 'progreso real de la comunidad' en la pantalla de nadie_encaja y en la tarjeta de espera ('Tu próximo kith llega el lunes'), pero no hay ninguna fuente que lo dé: /api/stats solo cuenta registros y la app no lo usa. Ver que otros se están tomando cafés de verdad es prueba social honesta y anticipación sin feed de personas. Además alimenta el pitch de negocio, porque es la métrica que se enseña a una comunidad o a un local patrocinador. Se cumple la regla de 'contadores que nunca bajan', sin nombres, sin rankings y con final.",
   "how": "SERVIDOR: archivo nuevo server/api/pulso.ts con export function pulso(db, yo): calcula sobre la comunidad principal del usuario (comunidadesDe) solo agregados: cafes_semana (conexiones de la semana ISO en curso entre dos miembros), cafes_total (acumulado, nunca baja), presentaciones_con_cafe (presentaciones aceptadas con con_cafe), servido_pct (servido_a/servido_b = 1 sobre los valorados) y temas: las 3 etiquetas te_aporta más repetidas en las propuestas en match de la semana, sacadas de etiquetas del motor o de las citas. También barrios: los 2 barrios de locales con más quedadas confirmadas. k-anonimato: cada número o tema con n<3 no sale, y nunca sale un id, un nombre ni un rol. En DEMO=1 se suma red-sembrada.json (335 encuentros con hace_semanas) para que haya datos sin red. La ruta GET /api/comunidad/pulso se registra en app.ts junto a /api/stats (2 líneas) y se pasa por el límite de 60/h. El tipo Pulso va en shared/api.md. Test server/api/pulso.test.ts: no se filtra ningún id ni nombre (se busca 'R0' y nombres del kit en el JSON), los valores <3 se ocultan, cafes_total no baja y con DEMO=1 hay datos. iOS: ios/Kith/Features/Pulso/PulsoAPI.swift (extension APIClient { func pulso() } y struct Pulso nonisolated Codable Sendable) y ios/Kith/Features/Pulso/PulsoComunidadView.swift, una tarjeta kithGlass: 'Esta semana en Claude Community Madrid', '23 cafés · 6 presentaciones', 'Se están ayudando con: pricing, fundraising, contratación', 'A 9 de cada 10 les sirvió', y la última línea siempre cierra: 'Tu próximo kith llega el lunes a las 9:00.' Los números entran animados con contentTransition(.numericText()) una sola vez por sesión. Sin botón principal (no compite con el CTA) y sin scroll. Si la carga falla, la tarjeta no aparece: nunca hay un estado de error.",
   "effort_hours": 2,
   "hooks_needed": "(1) ios/Kith/Views/Proposals/ProposalsView.swift: en el estado nadie_encaja y en la tarjeta de espera, añadir `PulsoComunidadView()` debajo del texto cálido (1 línea). (2) Opcional: en ios/Kith/Views/Network/NetworkView.swift, al final de la lista antes de 'Estás al día', `PulsoComunidadView(compacta: true)`.",
   "new_files": [
    "server/api/pulso.ts",
    "server/api/pulso.test.ts",
    "ios/Kith/Features/Pulso/PulsoAPI.swift",
    "ios/Kith/Features/Pulso/PulsoComunidadView.swift"
   ],
   "server_changes": "pulso.ts nuevo; registrar GET /api/comunidad/pulso en app.ts y en el limitador; tipo Pulso en shared/api.md; datos de la demo a partir de red-sembrada.json."
  },
  {
   "key": "lo-que-dejaste-en-la-sala",
   "title": "Lo que dejaste en la sala: lo que coincidió en el evento pasa a tu propuesta del lunes",
   "why": "Ahora el evento y el bucle semanal están separados. Las fichas de la sala que no llegaron a café (no hubo tiempo o la otra persona se fue) se pierden, y eso es justo la promesa rota que el playbook pide aterrizar. app.ts ya tiene juntosEnEvento(yo, otro) y la columna checkins, pero el motor no lo usa. Cerrar este bucle hace que ir a eventos de la comunidad mejore tus propuestas, sin recompensas aleatorias: es contenido mejor, no más aperturas.",
   "how": "SERVIDOR: en la ruta de propuestas semanales (precalcularPropuestas/proponerSemana en app.ts), antes del reparto se leen las propuestas con evento=<id> de las últimas 2 semanas en las que yo dije sí y la quedada no llegó a 'conectados' (o no hubo respuesta). Esos pares se pasan al motor como preferencia: añadir un parámetro opcional `preferidos?: Array<[string,string]>` en server/agents/reparto.ts que sume un bonus fijo (p. ej. +8 sobre 100) en la puntuación del par antes del reparto global, sin saltarse el filtro de comunidad ni el de 'ya os conocéis'. El porque_para_ti añade, mediante la plantilla del motor y pasando por anonimato.ts, 'Coincidisteis en la sala de Nova House y no os dio tiempo.' (solo si los dos hicieron check-in, sin nombres). Si el otro había pasado no hay bonus, porque nunca se reproponen rechazos. Tests: server/agents/reparto-preferidos.test.ts (npm run test:motor) comprueba que el bonus ordena pero no rompe la regla de un rematch como mucho por semana, y que un 'pasa' no se repropone. En server/api/sala.test.ts se añade el caso de que tras el evento la siguiente semana propone a esa persona primero. iOS: ios/Kith/Features/Sala/CierreEventoView.swift, la tarjeta de cierre del evento cuando ya no estás en la geocerca o al volver a abrir la app pasadas unas 2 h: 'Esta noche: 2 cafés en la sala.' / 'Una se quedó pendiente. La guardamos para tu lunes.' y un solo cierre 'Todo listo. Nos vemos el lunes.' Los datos salen de GET /api/red (origen 'evento') y de sala.",
   "effort_hours": 2.5,
   "hooks_needed": "En ios/Kith/Views/Event/EventView.swift: cuando `!app.estaEnEvento(evento)` y ya hubo check-in, enseñar `CierreEventoView(evento: evento)` en lugar del botón 'Estoy aquí' (1-2 líneas). Opcional: montarla también en la home por encima de la tarjeta de espera.",
   "new_files": [
    "ios/Kith/Features/Sala/CierreEventoView.swift",
    "server/agents/reparto-preferidos.test.ts"
   ],
   "server_changes": "reparto.ts: parámetro preferidos con bonus fijo; app.ts: reunir los pares de sala que quedaron pendientes y pasarlos a proponerSemana; frase del porqué anonimizada; tests del motor y de la API."
  },
  {
   "key": "proximos-eventos",
   "title": "Próximos encuentros de la comunidad con mapa y calendario dentro de la app",
   "why": "La tabla eventos solo sabe cuál es el 'actual'. No hay forma de ver el próximo encuentro de Claude Community Madrid ni de apuntarse, así que el modo evento solo funciona si ya estás dentro. Una lista corta de próximos eventos con 'Me apunto', un mapa MapKit con nuestro estilo, añadir al calendario con la hoja de EventKit dentro de la app y una pista honesta ('3 personas que encajan contigo van') da anticipación con fecha y lleva a más cafés reales. Además es un argumento de negocio: comunidades y venues pagan por llenar sus eventos con gente que encaja.",
   "how": "SERVIDOR: migración en db.ts con ALTER TABLE eventos ADD COLUMN inicio TEXT, fin TEXT, comunidad TEXT (idempotente, comprobando PRAGMA table_info) y una tabla nueva apuntados (evento, usuario, en, PK). Semilla de demo: 2 eventos futuros de claude-community-madrid (en Nova House y en otro local con lat/lon), con apuntados del kit. Archivo nuevo server/api/eventos.ts con GET /api/eventos (próximos de mis comunidades, como mucho 5, ordenados por inicio: { id, nombre, lugar, inicio, fin, lat, lon, apuntados, encajan?, yo_apuntado }) y POST/DELETE /api/eventos/:id/apuntarme. 'encajan' es el número de apuntados que están en el top del motor para mí (proponerSemana(apuntados) en caché por evento) y solo se enseña si es ≥3 (k-anonimato, sin fichas antes del evento). Al llegar el día, el evento con inicio <= ahora <= fin pasa a 'actual' y /api/eventos/actual sigue funcionando igual. Tests en server/api/eventos.test.ts. Se documenta en shared/api.md. iOS: ios/Kith/Features/Eventos/EventosAPI.swift (extension APIClient), ProximosEventosView.swift (lista finita kithGlass con fecha nombrada, 'Jueves 18 · Nova House', y como única acción 'Me apunto' en accent con un háptico light optimista; Haptics.success solo cuando el servidor confirma), EventoMapa.swift (Map de MapKit con un Annotation propio de la gota Kith, .mapStyle(.standard(pointsOfInterest: .excludingAll)) y la ruta a pie con MKDirections dibujada como MapPolyline en Theme.accent; nunca se abre Apple Maps) y CalendarioSheet.swift (UIViewControllerRepresentable de EKEventEditViewController con requestWriteOnlyAccessToEvents, pedido solo al tocar 'Añadir al calendario'). Copy: '¿Te apetece venir? Cuando quieras te desapuntas.' Al desapuntarse: 'Hecho. Otra vez será.'",
   "effort_hours": 2.5,
   "hooks_needed": "En ios/Kith/Views/Me/MeView.swift o en la pestaña Quedadas (ios/Kith/Views/Meetups/MeetupsView.swift), una sección `ProximosEventosView()` (1 línea), mejor en Quedadas debajo de las quedadas activas. Info.plist necesita NSCalendarsWriteOnlyAccessUsageDescription ('Para guardar el encuentro en tu calendario.') si aún no está (comprobarlo en ios/project.yml).",
   "new_files": [
    "server/api/eventos.ts",
    "server/api/eventos.test.ts",
    "ios/Kith/Features/Eventos/EventosAPI.swift",
    "ios/Kith/Features/Eventos/ProximosEventosView.swift",
    "ios/Kith/Features/Eventos/EventoMapa.swift",
    "ios/Kith/Features/Eventos/CalendarioSheet.swift"
   ],
   "server_changes": "db.ts: columnas inicio, fin y comunidad en eventos, tabla apuntados y semilla de demo; eventos.ts con GET /api/eventos y POST/DELETE /api/eventos/:id/apuntarme registrados en app.ts; 'actual' se calcula por fecha cuando existe; contrato en shared/api.md."
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "cancelar-con-cuidado",
   "title": "Cancelar o reprogramar con un toque, sin culpas (y Kith vuelve a buscar en el momento)",
   "why": "Hoy el servidor ya tiene POST /api/quedadas/:id/cancelar (los dos ven solo 'cancelada' y nunca se dice quién), pero la app iOS no puede llamarlo: KithService/APIClient no tienen cancelar y ninguna vista lo usa (git grep 'cancelar' en ios/Kith no da nada). Si no puedes ir, la única salida es no aparecer, que es lo peor para la confianza (un no-show). El playbook pide: 'Si no puedes, avisa a Marta: un toque y reprogramáis', 'Pasa. Lo dejamos para otra.', 'Esta semana no ha cuadrado. Kith ya está buscando a alguien para ti' y que el motor vuelva a proponer en el momento. Esto convierte una promesa rota en un aterrizaje suave con sustituto (regla 3) y da a la persona una salida digna sin dar explicaciones (regla 5, ancla de seguridad 'Puedes cancelar sin dar explicaciones').",
   "how": "SERVIDOR (server/api/cancelar.ts, módulo nuevo con el mismo patrón que montarPresentaciones: recibe deps {db, ahora, falla, quedadaDe, verQuedada, horaParaQuedada, precalcularPropuestas, registrarSenal} y devuelve rutas). (1) POST /api/quedadas/:id/reprogramar {}: solo si el estado es propuesta, confirmada o llegado. Pide a huecos.horaParaQuedada(dispA, dispB, ahora + 2 días) un hueco nuevo a 2-4 días que no sea la hora actual, elige el mismo local y pone estado='propuesta', propuesta_por='kith', acepta_a=acepta_b=0 y limpia llegadas y ni_*. Devuelve la Quedada (los dos ven 'Kith os propone otra hora', sin saber quién la movió). (2) Amplía el /cancelar actual (en app.ts, 3 líneas) para aceptar un {motivo?: 'no_puedo'|'no_me_encaja'|'incomodo'} opcional que se guarda en una tabla nueva cancelaciones(quedada_id, quien, motivo, en). Es una señal interna y nunca sale por la API. Llama a motor.registrarSenal({de: yo, a: otro, tipo: 'pasa'}) y, para la otra persona, a un rematch inmediato: borra la propuesta de esta semana de ese par del recuento POR_SEMANA (o pone estado 'caducada') y llama a precalcularPropuestas(otro), de modo que su GET /api/propuestas ya trae a alguien nuevo. Con DEMO=1 el stub o la caché entregan sin red. (3) shared/api.md: documentar /reprogramar, el motivo opcional y 'el otro recibe una propuesta nueva en el momento'. (4) Tests en server/api/cancelar.test.ts: la otra persona nunca ve el motivo ni quién canceló; reprogramar cae entre 2 y 4 días y dentro de las franjas; tras cancelar, el otro tiene una propuesta nueva esa misma semana; cancelar dos veces sigue siendo inocuo. iOS: Services/KithService+Cancelar.swift (extensión de protocolo con cancelar(quedada:motivo:) y reprogramar(quedada:), implementadas en APIClient con su mismo helper de request y modo sinServidor/demo local, que marca la quedada cancelada en memoria). Services/AppModelCancelar.swift: extensión de AppModel con cancelar(_:motivo:) y reprogramar(_:), con interfaz optimista (primero cambia el estado local y suena Haptics light, después va la red; si falla, se revierte con háptico de error y una línea 'No se pudo guardar, lo reintento'). Features/Cancelar/CancelarQuedadaSheet.swift: hoja .presentationDetents([.medium]) sobre FondoKith(fondo: .noche) con kithGlass y copy 'Si no puedes, no pasa nada'. Acción principal en accent: 'Mover a otro día' (reprogramar). Secundaria kithGlass de la misma altura: 'Cancelar este café'. Chips de motivo opcionales y privados ('No puedo ese día', 'No me encaja', 'Algo me incomoda', que abre el flujo de denuncia de la función bloquear-y-denunciar). Cierre: 'Pasa. Lo dejamos para otra.'. Features/Cancelar/AvisoNoCuadro.swift: tarjeta para quien NO canceló ('Esta semana no ha cuadrado. Kith ya está buscando a alguien para ti.' y botón 'Ver mi propuesta'), que se pinta cuando una quedada pasa a 'cancelada' en el refresco.",
   "hooks_needed": "Meetups/MeetupDetailView.swift (protegido): añadir un botón de texto 'No puedo ir' que haga .sheet { CancelarQuedadaSheet(quedada: q) }, y en la lista de MeetupsView mostrar AvisoNoCuadro(quedada:) para las quedadas con estado == .cancelada en vez de ocultarlas sin más. 2-3 líneas en cada archivo.",
   "server_changes": "Nuevo server/api/cancelar.ts (POST /api/quedadas/:id/reprogramar), motivo opcional y tabla cancelaciones en /cancelar (db.ts + 3 líneas en app.ts), rematch inmediato para la otra persona con precalcularPropuestas, señal 'pasa' al motor, shared/api.md y cancelar.test.ts.",
   "new_files": [
    "server/api/cancelar.ts",
    "server/api/cancelar.test.ts",
    "ios/Kith/Services/KithService+Cancelar.swift",
    "ios/Kith/Services/AppModelCancelar.swift",
    "ios/Kith/Features/Cancelar/CancelarQuedadaSheet.swift",
    "ios/Kith/Features/Cancelar/AvisoNoCuadro.swift"
   ],
   "effort_hours": 2.5
  },
  {
   "key": "bloquear-y-denunciar",
   "title": "Bloquear y denunciar de verdad: invisible para el otro, efectivo en el motor",
   "why": "La app ya ofrece el botón 'Bloquear y denunciar' (Views/Red/PresentacionPiezas.swift:236), pero PresentacionesEnRed.swift:104 solo responde 'Bloquear y denunciar llega en la próxima versión.' Es una promesa rota justo donde más importa, y un requisito de App Store para apps con encuentros entre usuarios (Guideline 1.2: hay que poder bloquear y denunciar). En una app de cafés a ciegas con desconocidos, saber que puedes cortar con alguien en silencio es lo que permite decir 'Me apetece' con tranquilidad.",
   "how": "SERVIDOR (server/api/seguridad.ts, módulo nuevo con el patrón Ruta[]): tablas en db.ts: bloqueos(de, a, en, PRIMARY KEY(de,a)) y denuncias(id, de, a, contexto, motivo, nota, en). POST /api/bloqueos {conexion_id | quedada_id | presentacion_id, denunciar?: boolean, motivo?: 'incomodo'|'no_se_presento'|'spam'|'otro', nota?: string ≤300 con limpiarTextoLibre}. El servidor resuelve quién es la otra persona a partir del contexto (el cliente nunca manda el id de una persona, así no se rompe el anonimato antes del reveal) y responde {ok: true}. Efectos: (a) cualquier quedada viva del par pasa a 'cancelada' con el mismo UPDATE que /cancelar, de modo que el otro solo ve 'cancelada'; (b) las propuestas pendientes del par quedan 'caducada'; (c) helper bloqueado(a,b) (en los dos sentidos) que se añade a excluir en asegurarSemana (app.ts:401, 1 línea), a la sala del evento, al emparejado de agitar y a la generación de presentaciones (presentaciones.ts: no sugerir ni presentar a nadie bloqueado por cualquiera de los dos); (d) GET /api/red esconde la conexión a quien bloquea; (e) motor.registrarSenal({tipo:'pasa'}). Nunca se notifica a la persona bloqueada. Las denuncias se ven en GET /api/stats (solo el total, para el panel de demo y moderación). Limitar POST /api/bloqueos a 20 por hora en limites.ts. Tests (seguridad.test.ts): tras bloquear no vuelve a salir esa persona en propuestas, sala ni presentaciones; la quedada del par queda cancelada y el otro no ve ninguna diferencia con una cancelación normal; la respuesta nunca incluye el id de la otra persona. iOS: Services/KithService+Seguridad.swift (bloquear(contexto:denunciar:motivo:nota:)) y Services/AppModelSeguridad.swift (bloquear(...) que quita al instante la conexión, quedada o presentación de los arrays locales; Haptics.medium solo cuando el servidor confirma). Features/Seguridad/BloquearSheet.swift: hoja sobre FondoKith(fondo: .noche) y kithGlass. Título: 'Lo que pase aquí queda entre tú y Kith'. Explica: 'No volverá a aparecer en tus propuestas. No le avisamos.' Toggle 'Contarnos qué pasó' con chips de motivo y nota opcional. Un único botón accent 'Bloquear'. Cierre: 'Hecho. Gracias por contárnoslo.' Features/Seguridad/MenuSeguridad.swift: un Menu reutilizable (ellipsis) con 'Bloquear y denunciar' para cualquier contexto (enum ContextoSeguridad {.conexion(id), .quedada(id), .presentacion(id)}).",
   "hooks_needed": "Red/PresentacionesEnRed.swift:104 (protegido): sustituir la línea 'app.errorMessage = \"Bloquear y denunciar llega en la próxima versión.\"' por 'bloqueando = .presentacion(p.id)' y '.sheet(item: $bloqueando) { BloquearSheet(contexto: $0) }'. Meetups/MeetupDetailView.swift y Network/NetworkView.swift (detalle de una conexión): añadir MenuSeguridad(contexto: .quedada(q.id)) / .conexion(c.id) en la toolbar, una línea cada uno.",
   "server_changes": "Nuevo server/api/seguridad.ts con POST /api/bloqueos, tablas bloqueos y denuncias, filtro bloqueado() en asegurarSemana, sala, agitar y presentaciones, GET /api/red filtrado, límite de ritmo, shared/api.md y seguridad.test.ts.",
   "new_files": [
    "server/api/seguridad.ts",
    "server/api/seguridad.test.ts",
    "ios/Kith/Services/KithService+Seguridad.swift",
    "ios/Kith/Services/AppModelSeguridad.swift",
    "ios/Kith/Features/Seguridad/BloquearSheet.swift",
    "ios/Kith/Features/Seguridad/MenuSeguridad.swift"
   ],
   "effort_hours": 2.5
  },
  {
   "key": "cafe-acompanado",
   "title": "Café acompañado: avisa a alguien de confianza y check-in 'Todo bien' después",
   "why": "Quedar a ciegas con alguien que no conoces genera una ansiedad que tumba muchos 'sí'. Un ritual tranquilo de seguridad, como el de las apps de citas, baja esa barrera: 'Le he dicho a Laura dónde estoy'. Encaja con el ancla del playbook ('Sitio público. Puedes cancelar sin dar explicaciones.') y con la tranquilidad de antes del primer café. Todo pasa dentro de la app (selector de contactos y redactor de mensajes nativos en una hoja) y en local, sin servidor, así que funciona en modo demo y sin red. No añade aperturas vacías: solo una notificación útil el día del café.",
   "how": "Todo en iOS y sin cambios de servidor. Services/CafeAcompanado.swift (@MainActor @Observable): guarda un contacto de confianza (nombre y teléfono) en Keychain con el helper Keychain.swift que ya existe y un toggle 'avisar en cada café' en UserDefaults. mensaje(para q: Quedada) -> String, ANTES del reveal y sin nombres: 'Hoy tomo un café de Kith con una persona de <q.otro.rol> a las <hora> en <local.nombre>, <local.barrio>. Te escribo al terminar.' (nunca nombre ni empresa del otro: respeta el filtro de anonimato). programarCheckIn(q): UNNotificationRequest local con disparo hora+75 min y categoría 'KITH_CHECKIN' con acciones 'Todo bien' y 'Avisar a <contacto>'. Respeta el tope de avisos: pide permiso a Recordatorios.swift o pasa por él si expone una cola, y si no, cuenta 1 aviso del día del café, que está fuera del tope semanal. Features/CafeAcompanado/ContactoConfianzaView.swift: CNContactPickerViewController envuelto en UIViewControllerRepresentable (dentro de la app, sin pedir permiso de Contactos porque el picker no lo necesita). Features/CafeAcompanado/AvisarContactoSheet.swift: MFMessageComposeViewController con representable (en la app) con el mensaje ya relleno. Si canSendText() es false, recurre a ShareLink. Copy: 'Que alguien sepa dónde estás'. Features/CafeAcompanado/TarjetaCafeAcompanado.swift: tarjeta kithGlass pequeña con 'Que alguien sepa dónde estás' y un botón 'Avisar a Laura'. Cuando ya se ha enviado: 'Laura sabe dónde estás' con un check. Features/CafeAcompanado/CheckInView.swift: pantalla a la que lleva la acción de la notificación, 'Todo bien' (Haptics.success suave y cierre 'Me alegro. ¿Qué te llevas de hoy?', que enlaza con la valoración) o 'Avisar a Laura' (abre el redactor con 'Ya he terminado, todo bien' o 'Llámame cuando puedas'). La respuesta a la acción de notificación se gestiona en una extensión nueva de AvisosDelegate (App/AvisosDelegate.swift no está protegido) que llama a CafeAcompanado.shared. Test en KithTests: mensaje() nunca contiene el nombre ni la empresa del otro, y el check-in se programa a hora+75 min.",
   "hooks_needed": "Meetups/MeetupDetailView.swift (protegido): insertar TarjetaCafeAcompanado(quedada: q) debajo de la tarjeta de sitio y hora cuando el estado es confirmada o llegado (1 línea). Me/MeView.swift: fila 'Contacto de confianza' que lleva a ContactoConfianzaView() (1-2 líneas). KithApp.swift: registrar la categoría de notificación con CafeAcompanado.registrarCategorias() al arrancar (1 línea; si AvisosDelegate ya registra categorías, se hace allí y no hace falta el hook).",
   "server_changes": "Ninguno: funciona offline y en DEMO=1.",
   "new_files": [
    "ios/Kith/Services/CafeAcompanado.swift",
    "ios/Kith/Features/CafeAcompanado/ContactoConfianzaView.swift",
    "ios/Kith/Features/CafeAcompanado/AvisarContactoSheet.swift",
    "ios/Kith/Features/CafeAcompanado/TarjetaCafeAcompanado.swift",
    "ios/Kith/Features/CafeAcompanado/CheckInView.swift",
    "ios/KithTests/CafeAcompanadoTests.swift"
   ],
   "effort_hours": 2
  },
  {
   "key": "sellos-de-confianza",
   "title": "Sellos de confianza reales: 'Verificado con Nova', comunidad en común y sitio público",
   "why": "Hoy los sellos de verificación solo se pintan en modo demo (contrato: 'La app pinta los sellos de verificación únicamente en ese modo'; ProposalCard.swift:242 'if demo'), y la Ficha no dice si la otra persona es real ni si está verificada. Sin embargo, el servidor ya sabe si alguien viene de Nova Recruiter (origen 'nova', usuarios.nova_importado) o si sus citas pasaron el verificador (verificada). El chip de seguridad del playbook ('Los dos sois de Claude Community Madrid') y una prueba de identidad son la forma más barata de que un desconocido se convierta en alguien con quien tomarías un café. Además deja la integración con Nova visible como capa de confianza, no como adorno, y eso suma en el MVP.",
   "how": "SERVIDOR: añadir a Ficha (que sale por el filtro de anonimato único de server/agents/anonimato.ts y app.ts) un campo nuevo de tipo booleano o enum, sin nada que identifique: confianza?: { verificado: 'nova' | 'perfil' | null, comunidad_comun?: string, conectados_en_comun?: number }. verificado='nova' si la persona viene de Nova Recruiter o tiene nova_importado=1. verificado='perfil' si es una persona del kit o un usuario real con la propuesta verificada=1. conectados_en_comun es el número de tus kith que también la conocen (con la tabla conexiones; solo se manda si es ≥1 y como número, nunca nombres). En Local, añadir publico: true (todos los locales de la tabla son cafés con horario) y abierto_a_esa_hora, calculado con las franjas de huecos.ts. Va en server/api/confianza.ts como función pura confianzaDe(db, yo, otro, propuesta) que se llama desde la función que construye la Ficha (1 línea en app.ts). Test (confianza.test.ts): el campo nunca filtra el id, el nombre ni la empresa, y anonimato.test.ts sigue en verde. shared/api.md v1.5. iOS: Model/Confianza.swift: struct Confianza: Codable, Sendable más extensión de Ficha (decodificado opcional, compatible con servidores viejos). Features/Confianza/ChipsConfianza.swift: fila de chips en kithGlass con iconografía de marca (el asset KithVerificado ya existe): 'Verificado con Nova', 'Los dos sois de Claude Community Madrid', '2 de tus kith la conocen', 'Sitio público · abierto a esa hora'. Tocar un chip abre Features/Confianza/ComoCuidamosView.swift, una hoja breve 'Así te cuidamos' (sitio público, nadie ve tu nombre antes del tap, cancelas sin explicaciones, bloquear en silencio), que también sirve como pantalla de confianza para el pitch. Sin escasez ni contadores falsos: solo hechos que el servidor ha verificado.",
   "hooks_needed": "Proposals/ProposalCard.swift (protegido): justo después de la Ficha ciega, añadir ChipsConfianza(ficha: propuesta.otro, local: nil) (1 línea) y quitar la condición 'demo' del sello cuando confianza.verificado != nil. Meetups/MeetupDetailView.swift: ChipsConfianza(ficha: q.otro, local: q.local) bajo el sitio y la hora (1 línea).",
   "server_changes": "Nuevo server/api/confianza.ts (confianzaDe), campo Ficha.confianza y Local.publico/abierto_a_esa_hora en la construcción de las vistas de app.ts (1-2 líneas), confianza.test.ts y shared/api.md v1.5.",
   "new_files": [
    "server/api/confianza.ts",
    "server/api/confianza.test.ts",
    "ios/Kith/Model/Confianza.swift",
    "ios/Kith/Features/Confianza/ChipsConfianza.swift",
    "ios/Kith/Features/Confianza/ComoCuidamosView.swift"
   ],
   "effort_hours": 2
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "voy-de-camino",
   "title": "\"Voy de camino\": the other person knows you're on the way (anonymous ETA, nothing that identifies you)",
   "why": "This is the playbook's calm anchor for the day: \"Estás a 4 min. Ella también va de camino.\" Today the only signal between the two people is a binary `llegado`, so the 30 minutes before a blind coffee are silent, which is when people feel most anxious and most likely to cancel. A shared, privacy-safe ETA builds anticipation and gives each person a social commitment. It never reveals identity or location: the server stores only a 5-minute ETA bucket. It's one tap, has a natural end (you arrive), and there's no feed.",
   "how": "SERVER (server/api/app.ts, db.ts, shared/api.md, api.test.ts):\n1) db.ts migration: `ALTER TABLE quedadas ADD COLUMN camino_a INTEGER` and `camino_b INTEGER` (epoch ms of the ETA, null = not on the way), wrapped in try/catch like the other additive columns.\n2) New route `[\"POST\", /^\\/api\\/quedadas\\/([^/]+)\\/en-camino$/]` with body `{ eta_min: number }`, an integer from 1 to 120 (anything else is 400). The quedada must be `confirmada` or `llegado` (409 otherwise). Store `Date.now() + round5(eta_min)*60000`. `eta_min: 0` or an `llegado` call clears it.\n3) verQuedada adds `otro_en_camino: boolean` and `otro_llega_en_min?: number` (rounded up to 5 min, null once past or once `otro_llegado`). `yo_en_camino` mirrors it for the caller.\n4) Cancel also nulls camino_a/b, so nobody learns who cancelled.\n5) Demo/auto persons: in the `llegado` handler and in `autoLlega`, when the other is `esAuto`, set their camino to now+6 min on the user's first en-camino call, so the anchor shows in the live demo offline.\n6) Contract rows in shared/api.md. Test: A posts en-camino 7 → B sees otro_en_camino true and otro_llega_en_min 10; after cancel both are false; 400 on eta 0.5/500/'x'.\nIOS (new files only):\n- Model: add `otroEnCamino: Bool?`, `otroLlegaEnMin: Int?`, `yoEnCamino: Bool?` to Quedada in Models.swift (Model is ours; optional so old caches decode). Add `enCamino(quedada:etaMin:)` to KithService protocol, APIClient and the demo service (the demo returns the quedada with otroEnCamino=true, otroLlegaEnMin=5).\n- ios/Kith/Services/RutaETA.swift: `func etaAndando(a local: Local, desde: CLLocationCoordinate2D) async -> TimeInterval?` using `MKDirections(request:).calculateETA()` with `.walking` transport. It falls back to haversine (Geocerca.metros) at 80 m/min when offline.\n- ios/Kith/Features/EnCamino/EnCaminoBoton.swift: `EnCaminoBoton(quedada:)` is a full-width accent button \"Voy de camino\". On tap it plays Haptics light at once and flips state optimistically to \"De camino · llegas en 8 min\", then POSTs. If the POST fails: soft error haptic and inline \"No se pudo avisar, lo reintento\". It's enabled from 90 min before the coffee; when disabled it explains why: \"Se activa 90 min antes\".\n- ios/Kith/Features/EnCamino/AnclaTranquila.swift: `AnclaTranquila(quedada:)` is one kithGlass line. Copy: \"Tu kith también va de camino · unos 10 min\", or \"Tu kith ya está allí\" when otroLlegado, plus the line \"Sitio público. Puedes cancelar sin dar explicaciones.\" It uses Font.kithTexto, Theme.accent only for the dot, and no hex colours.\n- Polling: while the view is visible and the quedada is today, re-fetch the quedada every 30 s (Task loop cancelled on disappear). No push needed.\n- KithTests/EnCaminoTests.swift: rounding and enabling-window logic in a nonisolated `EnCaminoLogic` enum.",
   "effort_hours": 2.5,
   "hooks_needed": "Meetups/MeetupComponents.swift (the action area for the `.confirmada` stage, around line 350 next to the \"He llegado\" button): add `EnCaminoBoton(quedada: q)` above it and `AnclaTranquila(quedada: q)` under the stage header. Encounter/EncounterFlowView.swift status line (around line 304): replace the \"Esperando a que llegue\" text with `AnclaTranquila.texto(q)`.",
   "server_changes": "db.ts: add columns camino_a/camino_b. app.ts: new POST /api/quedadas/:id/en-camino, verQuedada exposes otro_en_camino/otro_llega_en_min/yo_en_camino, cancel and llegado clear them, auto persons go 'en camino' in demo. shared/api.md: contract rows. api.test.ts: new test.",
   "new_files": [
    "ios/Kith/Services/RutaETA.swift",
    "ios/Kith/Features/EnCamino/EnCaminoBoton.swift",
    "ios/Kith/Features/EnCamino/AnclaTranquila.swift",
    "ios/Kith/Features/EnCamino/EnCaminoLogic.swift",
    "ios/KithTests/EnCaminoTests.swift"
   ]
  },
  {
   "key": "cafe-en-vivo-live-activity",
   "title": "\"Tu café\" on the Lock Screen and in the Dynamic Island (Live Activity)",
   "why": "The playbook says \"La cuenta atrás nombra la experiencia: 'En 2 días, café en Pez Tortilla'\", and it wants the day to be a guided gradient: confirmada → llegado → conectados, with each step a little stronger. A Live Activity is the iOS-native way to keep the coffee visible without opening the app, and it's the opposite of an engagement trap: it appears only on the day, shows real state only, and ends itself at the reveal. The countdown names the experience, not a pressure timer. It also makes the demo video and live pitch striking: the Dynamic Island shows \"Café a ciegas · 18:30 · Pez Tortilla\", then \"Tu kith va de camino\", then \"Los dos habéis llegado\".",
   "how": "PROJECT (ios/project.yml, not protected):\n- New target `KithWidgets` (type app-extension, platform iOS, sources KithWidgets + Kith/Features/CafeEnVivo/CafeAtributos.swift + Kith/Theme fonts by path reference). Add the Allo .ttf files to the extension's resources and to UIAppFonts in its Info.plist. Info plist: NSExtension.NSExtensionPointIdentifier = com.apple.widgetkit-extension. Bundle id $(KITH_BUNDLE_ID).widgets. Kith app depends on and embeds it.\n- Kith Info.plist: `NSSupportsLiveActivities: true`.\nSHARED (ios/Kith/Features/CafeEnVivo/CafeAtributos.swift, compiled into both targets): `nonisolated struct CafeAtributos: ActivityAttributes` with static `local: String`, `hora: Date`, `aCiegas: Bool`, plus `ContentState: Codable, Hashable` holding `fase: Fase` (.confirmada, .enCamino, .llegado, .losDos), `otroEnCamino: Bool` and `minutos: Int?`. No name, no photo: it respects anonymity before the reveal.\nAPP (ios/Kith/Features/CafeEnVivo/CafeEnVivo.swift): `@MainActor final class CafeEnVivo` with `static let shared` and `func sincronizar(_ quedadas: [Quedada])`.\n- It starts `Activity.request(attributes:content:pushType: nil)` for a confirmed quedada that is today and less than 3 h away, only if `ActivityAuthorizationInfo().areActivitiesEnabled`. It's idempotent: it looks in `Activity<CafeAtributos>.activities` by a quedada id stored in the attributes.\n- It updates the ContentState from yoLlegado/otroLlegado/otroEnCamino, with `staleDate = hora + 90 min`.\n- It ends with `.end(dismissalPolicy: .after(now+5min))` on conectados/cancelada (cancel content: \"Lo dejamos para otra\", never who cancelled), or 2 h after the time.\n- Wire-up: call it from wherever `Recordatorios.shared.sincronizar` is already called, which is in Services (AppModel), so no protected file is touched. Check AppModel and add the call next to it.\nWIDGET (ios/KithWidgets/CafeEnVivoWidget.swift + KithWidgetsBundle.swift): `ActivityConfiguration(for: CafeAtributos.self)`.\n- Lock screen: night background (Theme.noche equivalent defined as a named color in the extension asset catalog, not hex in views), the one-ink Kith logo, \"Café a ciegas · Pez Tortilla\", and `Text(hora, style: .relative)` (\"en 42 min\"), with a progress capsule of 4 steps using the accent colour.\n- Dynamic Island: compact leading is the Kith drop glyph, compact trailing is a `Text(timerInterval:)` countdown that turns into a checkmark on llegado. Expanded shows local, phase copy (\"Tu kith también va de camino\", \"Los dos habéis llegado. Abre Kith para encontraros\") and a `Link` deep link `kith://quedada/<id>/buscar`. Minimal is the glyph.\n- Deep link: add URL type `kith` in project.yml. Routing needs a hook (see hooks).\nTESTS: KithTests/CafeEnVivoTests.swift covers a pure `CafeEnVivoLogic.fase(de: Quedada, ahora:)` and the start/end window. The build must use `nonisolated` on the attributes structs.",
   "effort_hours": 2.5,
   "hooks_needed": "App/KithApp.swift: add `.onOpenURL { url in app.abrirDeepLink(url) }` on the root WindowGroup content. Implement `abrirDeepLink` in Services/AppModel.swift (ours): parse kith://quedada/<id>[/buscar] and set the existing selected-tab/quedada navigation state. If the integrator prefers zero hooks, the widget can omit the Link and tapping the activity just opens the app.",
   "server_changes": "None required. It reads the existing Quedada fields plus otro_en_camino if the 'voy-de-camino' feature lands; it degrades gracefully without it.",
   "new_files": [
    "ios/Kith/Features/CafeEnVivo/CafeAtributos.swift",
    "ios/Kith/Features/CafeEnVivo/CafeEnVivo.swift",
    "ios/Kith/Features/CafeEnVivo/CafeEnVivoLogic.swift",
    "ios/KithWidgets/KithWidgetsBundle.swift",
    "ios/KithWidgets/CafeEnVivoWidget.swift",
    "ios/KithWidgets/Info.plist",
    "ios/KithWidgets/Assets.xcassets",
    "ios/KithTests/CafeEnVivoTests.swift"
   ]
  },
  {
   "key": "llegada-automatica",
   "title": "Automatic arrival: \"Ya estás en Pez Tortilla\" without pressing anything (an opt-in, temporary geofence)",
   "why": "Today the user has to remember to open Kith and press \"He llegado\", and the NI token isn't exchanged until they do, so Buscar/the compass starts late. That is the weakest link of the live demo and of real use. Arrival detection triggers the strongest step of the day gradient (a medium haptic plus the Live Activity change) at the right moment. It's also the playbook rule \"Los botones desactivados explican por qué: 'Se activa a 50 m'\". Privacy: location is used only on-device, only between 'Voy de camino' and arrival, and never sent to the server. Only the boolean 'llegado' is sent, which already exists.",
   "how": "PERMISSION, in context, never at launch: the location permission is requested only when the user taps \"Voy de camino\" (or a secondary \"Avísame al llegar\" button), with the existing NSLocationWhenInUseUsageDescription extended to mention the coffee. It uses `CLBackgroundActivitySession` (iOS 17) plus `CLLocationUpdate.liveUpdates(.otherNavigation)`, which keeps when-in-use updates flowing in the background without asking for Always. project.yml: add `UIBackgroundModes: [location]`, and update the usage string to: \"Kith mira si has llegado al sitio de tu café o evento. No guarda ni comparte tu ubicación.\"\nLOGIC (ios/Kith/Logic/Llegada.swift, nonisolated, testable): `enum Llegada { static let radio: Double = 60; static func estado(distancia: Double?, precision: Double) -> Estado }` with the states `.lejos(min:)`, `.cerca` (<150 m) and `.llegaste` (<= max(60, precision)). It reuses `Geocerca.metros` (add an overload taking a `Local`). It has hysteresis: it needs 2 consecutive readings inside, so GPS jitter doesn't fire it.\nSERVICE (ios/Kith/Services/VigiaLlegada.swift): `@Observable final class VigiaLlegada` with `func empezar(quedada: Quedada, local: Local)`, `parar()`, and `private(set) var estado: Llegada.Estado` / `metros: Double?`.\n- It holds the CLBackgroundActivitySession and iterates liveUpdates in a Task, and stops by itself when it arrives, at hora+90 min, or on cancel.\n- On `.llegaste`: (1) Haptics.medium. (2) It calls `app.service.llegado(quedada:niToken: Encounter-less nil)`, the existing endpoint. The NI token is uploaded later by EncounterFlowView, as today, because `COALESCE` keeps it. (3) If backgrounded, a local notification \"Ya estás en Pez Tortilla. Abre Kith para encontraros\" with id `kith.llegada.<qid>`, sent through the existing `CentroAvisos` protocol so it's testable and respects the notification cap. (4) CafeEnVivo update.\n- On `.cerca` it posts nothing and only updates the UI: \"Estás a 2 min\".\n- It also feeds the ETA to the en-camino endpoint, throttled so it sends only when the 5-min bucket changes. That's at most about 6 calls per coffee.\nUI (ios/Kith/Features/Llegada/LlegadaEstado.swift): a small kithGlass chip, \"A 320 m · unos 4 min\", then \"Ya estás aquí\" with a check that springs in. It also offers a `BotonHeLlegado` wrapper exposing `deshabilitadoPorque: String?` (\"Se activa a 50 m\" when far and location is known; enabled when location is unknown or denied, so it never blocks anyone).\nRecordatorios.swift (ours): the reminder 45-60 min before already exists. Add a víspera reminder (the day before at 20:00, \"Mañana, café en X a las 18:30\"), count it towards the weekly cap, and add the UNNotificationCategory 'kith.cafe' with the action 'Voy de camino', which AvisosDelegate.swift (not protected) handles by calling the en-camino endpoint and starting VigiaLlegada without opening the app.\nDEMO: in DEMO mode with the simulator, `VigiaLlegada.simular()` interpolates the position to the local over 20 s, so the arrival moment can be shown live on stage.\nTESTS: KithTests/LlegadaTests.swift covers hysteresis, the radius-with-poor-precision case and the víspera scheduling in RecordatoriosTests style.",
   "effort_hours": 2.5,
   "hooks_needed": "Meetups/MeetupComponents.swift, `.confirmada` stage: show `LlegadaEstado(vigia:)` above the \"He llegado\" button and, optionally, `.disabled(vigia.deshabilitadoPorque != nil)` with the reason as a caption. Instances: hold one `VigiaLlegada` in AppModel (ours) so the protected view only reads `app.vigiaLlegada`.",
   "server_changes": "None strictly needed: it reuses POST /api/quedadas/:id/llegado. It optionally uses /en-camino from the 'voy-de-camino' feature for ETA updates.",
   "new_files": [
    "ios/Kith/Logic/Llegada.swift",
    "ios/Kith/Services/VigiaLlegada.swift",
    "ios/Kith/Features/Llegada/LlegadaEstado.swift",
    "ios/KithTests/LlegadaTests.swift"
   ]
  },
  {
   "key": "senal-compartida-plan-b",
   "title": "Plan B \"Enséñale esta pantalla\": a shared colour and word to find each other when Nearby fails",
   "why": "NearbyInteraction fails often in real life: the iPhone has no UWB, the other person denied the permission, the café is crowded, or one person is on an older phone. Today the fallback is a manual \"Estamos juntos\", which assumes you have already found each other. The playbook asks for exactly this: \"Plan B ahí mismo si falla Nearby: 'Enséñale esta pantalla' (color o palabra compartida, código/QR en la app). Nada de banners rojos: tema noche y una acción para seguir.\" It works with no network and no radio, so the live demo can never get stuck. It's also a delightful ritual, like holding up a sign at the airport, but blind and branded.",
   "how": "LOGIC (ios/Kith/Logic/SenalCompartida.swift, nonisolated, pure): `static func senal(quedadaId: String, fecha: String) -> (palabra: String, tono: Int)`. It hashes with SHA256 (CryptoKit) of `quedadaId + \"|\" + yyyy-MM-dd (Madrid)`, so both phones derive the same signal offline and it changes each day. `palabra` is picked from a curated list of about 64 warm, short Spanish words that are easy to say aloud (\"Almendra\", \"Faro\", \"Brisa\", \"Tortilla\"...). `tono` is an index into about 8 brand-safe hues defined in an asset catalog color set inside the feature folder, so there are no hex values in views. The quedada id is only known to the two participants, so a stranger can't predict it.\nVIEW (ios/Kith/Features/PlanB/SenalPantalla.swift): `SenalPantalla(quedada: Quedada, onJuntos: () -> Void)`, presented as a full-screen cover.\n- It shows the signal colour as an animated FondoKith-like gradient (Theme is only read, not edited), the word huge in Font.kithDisplay, the KithArtwork logo, and the copy \"Busca a alguien con esta misma pantalla\".\n- On appear it sets `UIScreen.main.brightness` to 1 and restores it on disappear, and sets `isIdleTimerDisabled = true`.\n- It has a single bottom action, \"Somos nosotros\" (accent, full width, hold 0.25 s with a rising haptic), which calls `onJuntos`. The integrator binds that to the existing `encounter.confirmTogether(allowed: true)`, which already goes through POST /api/tap with the quedada id, so the reveal stays server-confirmed.\n- A secondary line: \"Si no os encontráis, avisa: un toque y reprogramáis\". It links to the existing cancel flow, with no guilt copy.\n- Optional: a `ShakeMonitor` (existing service) to make both screens pulse in sync on shake, as a playful 'here I am'.\nTRIGGER LOGIC (ios/Kith/Features/PlanB/PlanBDecision.swift): `static func ofrecer(noUWB: Bool, permisoDenegado: Bool, segundosBuscando: TimeInterval, peerConectado: Bool) -> Bool`. It returns true when noUWB, when the permission was denied, or after 45 s of searching without distance, so the Plan B appears as a calm suggestion card (kithGlass): \"¿No aparece la flecha? Enséñale esta pantalla\".\nTESTS: KithTests/SenalCompartidaTests.swift checks the result is deterministic per id and date, different across ids and days, and that the word list has no duplicates, plus a truth table for PlanBDecision.",
   "effort_hours": 1.5,
   "hooks_needed": "Encounter/EncounterFlowView.swift (Buscar step): add `@State var planB = false`, show `if PlanBDecision.ofrecer(noUWB: encounter.noUWB, permisoDenegado: encounter.finder.permisoDenegado, segundosBuscando: t, peerConectado: encounter.link.isConnected) { PlanBSugerencia { planB = true } }`, and `.fullScreenCover(isPresented: $planB) { SenalPantalla(quedada: q) { encounter.confirmTogether(allowed: true) } }`. That's about 4 lines.",
   "server_changes": "None. It's fully offline and reuses the existing POST /api/tap with the quedada id for the confirmed reveal.",
   "new_files": [
    "ios/Kith/Logic/SenalCompartida.swift",
    "ios/Kith/Features/PlanB/SenalPantalla.swift",
    "ios/Kith/Features/PlanB/PlanBDecision.swift",
    "ios/Kith/Features/PlanB/PlanBSugerencia.swift",
    "ios/Kith/Features/PlanB/Senales.xcassets",
    "ios/KithTests/SenalCompartidaTests.swift"
   ]
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "rayos-x-del-motor",
   "title": "\"Así te eligió Kith\": revelado en pasos con el embudo real de Nova + Claude",
   "why": "Es el punto de la demo en vivo que más puntúa. El brief exige que Nova haga el matching central y no sea un adorno, y ahora mismo en el escenario solo se ve una tarjeta con un porqué y un encaje de 0 a 100. El motor ya calcula todo lo que falta enseñar: candidatos de la comunidad, pares que superan τ por los dos lados, criterios de Nova (rol 0,5 / sector 0,2 / nivel 0,15 / ubicación 0,15), las necesidades que cubre cada lado, la verificación de citas de Claude y la ronda del reparto. Este es el 'labor illusion' del playbook, en 1,2-2 s, montado solo con pasos reales del motor: 'Cruzando 200 perfiles → 37 encajan en los dos sentidos → Nova encuentra 3 con tu rol y sector → Claude elige a quien tú también puedes ayudar (cita verificada)'. En 10 segundos el jurado ve que Nova + Claude son el producto. Además, rellena el trabajo de servidor que pide el playbook (`pasos`/`razones` + 2-3 solapamientos concretos).",
   "how": "MOTOR (server/agents/explicar.ts, nuevo): `export function explicarPar(yo: string, otro: string, comunidadIds: string[]): Explicacion`. Usa crearComunidad (la misma fuente que configurarFuente), luego todosLosPares(com, ids) filtrado a los pares que contienen `yo` (eso da `pasan_tau`), ordenados por h. `nova_fuerte` = cuántos de esos tienen orientar(p,yo).va.nova.e >= 0.5. Para el par elegido: mutuo(A,B) y orientar. Devuelve { pasos: [{clave:'comunidad', n, texto:'Cruzando 200 perfiles de Nova'}, {clave:'tau', n, texto:'37 encajan en los dos sentidos'}, {clave:'nova', n, texto:'Nova encuentra 3 con el rol y el sector que buscas', criterios:{roles:[..2], sectores:[..2], fuente:'nova'|'reglas'}}, {clave:'claude', texto:'Claude comprueba las citas y elige a quien tú también puedes ayudar', verificada}], razones: { para_ti:{ s, cubiertas:[{busca:etiqueta, ofrece:etiqueta}] top 3, nova_motivos }, para_el_otro:{ igual }, armonica:h } }. ANONIMATO: se pasan nova_motivos y extras por un filtro: se quitan los que empiezan por 'empresa:' y el extra 'trabaja en una de tus empresas objetivo' (shared/api.md lo prohíbe antes del tap), y los textos libres se pasan por textoVisible/prohibidosDe de app.ts. Las etiquetas se traducen a nombre visible con la taxonomía de etiquetas.ts. Test en el motor (explicar.test.ts): los conteos son monótonos (comunidad >= tau >= nova >= 1), no sale ningún nombre ni empresa en todo el JSON (reutiliza los helpers de anonimato.test) y funciona con DEMO=1 sin red. SERVIDOR (server/api/app.ts): ruta GET /api/propuestas/:id/motor (solo participante; si no, 404). Memoiza el resultado por id de propuesta en un Map y responde en menos de 100 ms en demo. Se añade a shared/api.md (v1.5) como tipo `ExplicacionMotor`, y opcionalmente se adjuntan `pasos` en verPropuesta. iOS (nuevos): ios/Kith/Features/AsiTeEligio/ExplicacionMotor.swift (modelo Decodable nonisolated), un método de extensión `explicacion(propuesta:)` en un nuevo Services/KithServiceMotor.swift (APIClient GET; en el DemoService offline, un JSON fijo para el trío de la demo, para que funcione sin red), y AsiTeEligioView.swift. Esta vista enseña un embudo animado de 4 pasos sobre FondoKith(fondo: .propuestas): números que cuentan hacia abajo (contentTransition(.numericText())), un Haptics.light por paso y success solo al final, 1,2-2 s en total, que se puede saltar a partir de la segunda vez (AppStorage por semana). Debajo, una hoja expandible 'Por qué vosotros dos' con dos columnas del mismo peso (lo que te cubre / lo que le cubres) en chips kithGlass y los chips de criterios de Nova con el sello KithVerificado. Va todo con Font.kith y sin colores hex.",
   "effort_hours": 2.5,
   "hooks_needed": "Proposals/ProposalCard.swift (protegido): (1) antes de enseñar la tarjeta de la semana por primera vez, `.overlay { if !vistoEstaSemana { AsiTeEligioView(propuestaId: p.id, alTerminar: { vistoEstaSemana = true }) } }`; (2) un enlace pequeño bajo la barra de encaje, `Button(\"Así te eligió Kith\") { mostrar = true }.sheet(isPresented:$mostrar){ AsiTeEligioView(propuestaId: p.id, modo: .detalle) }`.",
   "new_files": [
    "server/agents/explicar.ts",
    "server/agents/explicar.test.ts",
    "ios/Kith/Features/AsiTeEligio/ExplicacionMotor.swift",
    "ios/Kith/Features/AsiTeEligio/AsiTeEligioView.swift",
    "ios/Kith/Services/KithServiceMotor.swift"
   ],
   "server_changes": "Nuevo GET /api/propuestas/:id/motor en server/api/app.ts (filtro de participante, memo, anonimato) + documentación v1.5 en shared/api.md; motor: explicarPar en server/agents/explicar.ts exportado desde index.ts; test en test:motor."
  },
  {
   "key": "lo-que-teniais-en-comun",
   "title": "Reveal con 'lo que no sabías': coincidencias reales de trayectoria cruzadas por Nova",
   "why": "El playbook marca el reveal como el pico que se recuerda y pide 'un dato que no sabías (Los dos pasasteis por Glovo)'. Ahora el reveal enseña nombre, foto y puesto. Con el historial laboral del kit (historial_laboral.json, empresas.json) y el encaje de Nova se pueden calcular coincidencias de verdad: misma empresa en algún momento, mismo sector, misma ciudad de origen, la necesidad que Nova cruzó. Esto solo se puede revelar después del tap, porque antes rompe el anonimato. En el escenario, los dos iPhone juntos sueltan a la vez 'Los dos pasasteis por Cabify' y queda visible el valor de los datos de Nova. Es barato y muy vistoso.",
   "how": "MOTOR (server/agents/en-comun.ts, nuevo): `export function enComun(a: Persona, b: Persona): string[]` (máximo 3, ordenadas por sorpresa). (1) Empresas compartidas en historial/empresaActual: 'Los dos pasasteis por X' (sorpresa máxima). (2) Mismo sector o área pero distinto rol: 'Los dos venís de fintech'. (3) La etiqueta cubierta principal en los dos sentidos, que sale de mutuo(): 'Tú buscabas pricing y es lo suyo'. (4) Un motivo de rol de encajeNova: 'Nova te buscaba alguien de Product Lead'. Nunca edad, universidad ni datos de contacto. Test: persona contra sí misma excluida, nombres de empresa presentes solo aquí, R031/R038 del trío de la demo devuelven al menos 1. SERVIDOR: en la ruta POST /api/tap, cuando estado = 'conectados', y en GET /api/red, se añade `en_comun?: string[]` a Conexion (campo opcional, compatible hacia atrás). Se calcula una vez y se guarda en una columna nueva `conexiones.en_comun TEXT` (ALTER TABLE con IF NOT EXISTS en db.ts, que admite migración simple). Se documenta en shared/api.md. Para usuarios reales U… sin historial se usan solo las coincidencias (3) y (4). iOS (nuevos): un campo opcional en Models.swift (`enComun: [String]?` con CodingKey en_comun; Model es nuestro) y ios/Kith/Features/EnComun/EnComunReveal.swift. Esta vista mete las líneas una a una (0,35 s de escalonado) después del desenfoque del reveal: chips kithGlass sobre Theme.noche, Haptics.light por línea y nada encadenado después ('Guarda el móvil, disfruta' sigue siendo el cierre). El DemoService offline rellena las coincidencias del trío.",
   "effort_hours": 1.5,
   "hooks_needed": "Encounter/RevealView.swift (protegido): justo después del bloque nombre/puesto, una línea: `if let c = conexion.enComun, !c.isEmpty { EnComunReveal(lineas: c) }`. Network (protegido, opcional): la misma vista en compacto dentro de la ficha de cada kith.",
   "new_files": [
    "server/agents/en-comun.ts",
    "server/agents/en-comun.test.ts",
    "ios/Kith/Features/EnComun/EnComunReveal.swift"
   ],
   "server_changes": "Conexion.en_comun opcional en POST /api/tap (conectados) y GET /api/red; columna conexiones.en_comun; shared/api.md v1.5."
  },
  {
   "key": "pulso-de-la-comunidad",
   "title": "Pulso de la comunidad: pantalla en vivo del motor para el proyector (y primer panel del gestor)",
   "why": "Ataca tres criterios a la vez. En el MVP, mientras los dos iPhone hacen la quedada, el proyector enseña la comunidad de Nova reaccionando en directo y anonimizada: 200 nodos, aristas de los pares que superan τ, las de la semana iluminadas, y un pulso cuando 'Dos personas de Producto y Legal acaban de decir que sí' o 'Café verificado con un tap'. En negocio, es la prueba que el gestor paga ('el panel cuenta encuentros verificados', diapositiva 4); ahora en el deck es solo una promesa de fase 2, y verlo funcionando lo vuelve creíble. En el pitch, cubre los huecos muertos de la demo. Además expone la métrica principal del playbook (cafés tomados de verdad y % de 'me sirvió'), no las aperturas.",
   "how": "SERVIDOR (server/api/pulso.ts, nuevo, montado desde app.ts como montarPresentaciones): (1) GET /api/comunidades/:id/pulso → { miembros, pares_validos, propuestas_semana, aceptadas, matches, cafes_verificados (taps conectados), servido_pct, presentaciones_que_acabaron_en_cafe, nodos:[{k: hash corto, area}], aristas:[{a,b,peso,estado:'posible'|'propuesta'|'match'|'cafe'}] }. Los nodos llevan un hash HMAC del id con salt de proceso y solo el área: ni nombres ni ids R…, así que no se pueden reidentificar. Los pares válidos salen de todosLosPares (memoizado 60 s). (2) GET /api/comunidades/:id/eventos?desde=ts → feed de eventos anónimos ('Producto + Legal: los dos dijeron que sí') a partir de una tabla en memoria que se llena con ganchos en responder/confirmar/tap/presentar (llamadas de una línea a pulso.registrar() dentro de app.ts, que es nuestro). (3) GET /pulso (text/html) con una página autocontenida, sin dependencias ni CDN, para que funcione offline: canvas con layout de fuerza simple (unos 150 líneas JS), marca Kith (azul #1193FF solo en CSS de la web, Allo copiada a web o fallback system-ui), contadores grandes que nunca bajan ('7 cafés · 5 personas · 2 presentaciones'), polling cada 1,5 s y una animación de arista que se enciende para cada evento. Acceso: abierto con atajosDemo; en modo real exige `?clave=` = KITH_CLAVE_GESTOR (env). Tests en server/api/pulso.test.ts: no aparece ningún 'R0' ni nombre en la respuesta, los contadores son monótonos y responde 404 sin clave fuera de la demo. Se documenta en shared/api.md y se añade a pitch/guion-demo.md como segunda pantalla (portátil de Antonio en el proyector, minuto 1:50 a 2:50). No toca iOS.",
   "effort_hours": 2.5,
   "hooks_needed": "Ninguno en archivos protegidos. Solo líneas pulso.registrar(...) en server/api/app.ts (archivo nuestro) en responder propuesta, confirmar quedada, tap conectados, presentar/responder presentación y valoración.",
   "new_files": [
    "server/api/pulso.ts",
    "server/api/pulso.test.ts",
    "server/api/pulso.html.ts"
   ],
   "server_changes": "GET /api/comunidades/:id/pulso, GET /api/comunidades/:id/eventos, GET /pulso (HTML); registro de eventos en memoria; KITH_CLAVE_GESTOR para el modo real; documentación en shared/api.md."
  },
  {
   "key": "preflight-escenario",
   "title": "Preflight de escenario: checklist en verde y director de la demo en un solo panel",
   "why": "La demo tiene que funcionar en directo (el vídeo no puntúa) y el guion depende de 2 iPhone, permisos ya aceptados, servidor en DEMO=1 con la base limpia, Multipeer viéndose, NI con luz, 'Adelantar 24 h' y 'Ver como Carla'. Ahora todo eso va repartido entre la terminal (npm run reset), una pulsación larga oculta en Yo y la memoria del equipo. Un panel único con un semáforo de cada requisito y los saltos del guion en orden quita el mayor riesgo para el 50 % del MVP: que algo falle delante del jurado. No es una función de usuario final: solo aparece con salud.atajos = true.",
   "how": "SERVIDOR: POST /api/demo/reiniciar (solo atajosDemo, si no 404). Hace lo mismo que npm run reset (vaciar propuestas/quedadas/conexiones/presentaciones/taps, resembrar red-sembrada) dentro del proceso, reutilizando la función de reset que use el script; si no existe, se extrae a server/api/reset.ts. Test: después de reiniciar, GET /api/red de R031 vuelve al estado sembrado. iOS (nuevos): ios/Kith/Features/Escenario/PreflightModel.swift (@Observable) comprueba en paralelo, cada una con timeout de 3 s: salud() → demo/atajos/motor real vs stub; permisos actuales sin pedirlos (CLLocationManager.authorizationStatus, UNUserNotificationCenter.notificationSettings, NISession.deviceCapabilities.supportsPreciseDistanceMeasurement, el estado de Bluetooth/Local Network inferido de PeerLink si expone peers; si no, que muestre 'abre Buscar una vez'); el otro iPhone visible por Multipeer (escucha kith-tap 5 s con PeerLink); la latencia del servidor (meta < 300 ms) y la batería > 30 %. ios/Kith/Features/Escenario/EscenarioView.swift: una lista de checks (KithGlass, punto Theme.accent o noche, sin rojo chillón y con una acción para arreglar cada uno) y debajo 'El guion', con los pasos del pitch/guion-demo.md como filas de un toque que llaman a métodos que ya existen: reiniciar base, demoPareja(R031,R038,match:false), adelantar(nil), verComo(.teP presentan), y entrarDemo para cambiar de persona. Cada fila enseña el minuto del guion. Un botón 'Ensayo cronometrado' arranca un cronómetro discreto en el panel (objetivo 4:45). Los métodos nuevos del servicio (reiniciarDemo) van en una extensión en un archivo nuevo, Services/KithServiceEscenario.swift, con implementación vacía en el DemoService offline.",
   "effort_hours": 2,
   "hooks_needed": "Me/MeView.swift (protegido): en el menú oculto de la pulsación larga sobre la versión, una fila `if salud.atajos { NavigationLink(\"Escenario\") { EscenarioView() } }`.",
   "new_files": [
    "server/api/reset.ts",
    "ios/Kith/Features/Escenario/PreflightModel.swift",
    "ios/Kith/Features/Escenario/EscenarioView.swift",
    "ios/Kith/Services/KithServiceEscenario.swift"
   ],
   "server_changes": "POST /api/demo/reiniciar (solo con DEMO=1/ATAJOS_DEMO=1) que reutiliza la lógica de npm run reset, con test; documentado en shared/api.md."
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "guion-del-cafe",
   "title": "Guion del café: agenda de 3 temas creada por Claude a partir de los dos perfiles",
   "why": "Hoy cada quedada solo trae una `pregunta` suelta (Quedada.pregunta). El miedo número uno antes de un café a ciegas es «¿de qué vamos a hablar?», y el playbook dice: «Casi todo el mundo cree que la charla irá peor de lo que luego va». Una agenda corta y concreta, apoyada en citas verificadas de los dos perfiles, quita esa ansiedad y hace que el café sirva de verdad, que es la métrica principal (`me sirvió`). Además da contenido para la tarjeta 'Antes del café' (pistas diarias y pregunta para abrir) sin tocar sus archivos. Pone a Claude en el centro del MVP, más allá del matching. Pasa la prueba del playbook: cierras la app con un café mejor preparado.",
   "how": "MOTOR: un archivo nuevo, server/agents/guion.ts, exporta `guionCafe(aId, bId, opts)` y devuelve `{ apertura: string, temas: {titulo, por_que, pregunta, cita?: {campo, texto}}[3], para_ti_ofrecer: string, cierre: string, pistas: string[3], duracion_min: 40, fuente: 'claude'|'plantilla' }`. Usa clienteClaude() + conPresupuesto('guion', ..., MODELO_TEXTO) (Haiku) con salida estructurada en zod (zod ya es dependencia). El prompt recibe los PerfilTexto de los dos (campos p09-p26), las citas del par en cache/textos.json y los porqués. Sigue las mismas reglas que los porqués: segunda persona, sin género, nada que identifique. Verificación: cada `cita.texto` tiene que estar literal en el campo del perfil (se reutiliza la lógica de verificarPar), y cada string pasa por `problemas(texto, identificables(a,b))` de anonimato.ts. Si algo falla, la plantilla se construye con etiquetas (te_aporta/le_aportas) y las citas verificadas que ya existen. Caché en cache/guiones.json con la clave clavePar(a,b) + hash de los dos perfiles. Se precalienta con un script nuevo, server/agents/precalentar-guiones.ts, para las parejas de la demo (R031/R038/R037 y las de cache/semana.json), y así DEMO=1 funciona sin red. Se exporta en index.ts. Test nuevo, server/agents/guion.test.ts: anonimato, citas literales, 3 temas y plantilla cuando hayClaude() es false. SERVIDOR: ruta nueva en app.ts, `GET /api/quedadas/:id/guion`. Usa quedadaDe(id, yo), gira el guion al punto de vista de `yo` y pasa cada texto por textoVisible/preguntaVisible con prohibidosDe(otro, yo) antes del tap. Con estado `conectados` puede devolver además `otro_nombre`. Se guarda en una columna nueva `guion TEXT` de quedadas (ALTER en db.ts), para que los dos vean el mismo guion y no se vuelva a pagar. Se documenta en shared/api.md como `type Guion`. iOS: Services/GuionCafe.swift (modelo Codable nonisolated `Guion` + `func guion(quedada:)`, que llama a APIClient con un request GET genérico, más una caché en disco en Application Support/guiones/<id>.json para usarlo sin red el día del café). Features/GuionCafe/GuionCafeView.swift es una hoja en tema noche (FondoKith(fondo:) + tarjetas kithGlass): apertura arriba y 3 temas en tarjetas que se marcan con un toque y Haptics.light («ya lo hablamos»; se guarda en local y alimenta la función 3). La cita aparece en Font.kithTexto entre comillas, y al final va «Tú puedes ofrecer…». Un solo botón accent: «Listo, me lo llevo». Mientras carga: «Claude está preparando vuestro café», sin spinner genérico. Copy sin 'debes' ni 'tienes que'.",
   "effort_hours": 2.5,
   "hooks_needed": "Views/Meetups/MeetupDetailView.swift, debajo de QuedadaHero (en las ramas de estado propuesta/confirmada, líneas 154 y 178): `GuionCafeEntrada(quedadaId: q.id)`, una fila kithGlass de una línea («Vuestro guion · 3 temas») que abre la hoja. Opcional en Features/AntesDelCafe, si otro equipo lo monta: leer `guion.pistas[dia]` y `guion.apertura`.",
   "server_changes": "server/agents/guion.ts (nuevo), server/agents/precalentar-guiones.ts (nuevo), server/agents/cache/guiones.json (nuevo, versionado para la demo), export en server/agents/index.ts, ruta GET /api/quedadas/:id/guion en server/api/app.ts, columna quedadas.guion en server/api/db.ts y type Guion en shared/api.md. Tests: server/agents/guion.test.ts y un caso en server/api/api.test.ts (anonimato antes del tap y DEMO=1 sin red).",
   "new_files": [
    "server/agents/guion.ts",
    "server/agents/guion.test.ts",
    "server/agents/precalentar-guiones.ts",
    "server/agents/cache/guiones.json",
    "ios/Kith/Services/GuionCafe.swift",
    "ios/Kith/Features/GuionCafe/GuionCafeView.swift",
    "ios/Kith/Features/GuionCafe/GuionCafeEntrada.swift",
    "ios/KithTests/GuionCafeTests.swift"
   ]
  },
  {
   "key": "rompehielos-a-ciegas",
   "title": "Rompehielos a ciegas: los dos responden en privado y las respuestas se revelan juntas en el tap",
   "why": "Es el punto (e) de 'Antes del café' en el playbook y hoy no existe. Convierte la espera en anticipación con valor real, porque ya sabes qué le contarás y te intriga qué dirá. Da al reveal un segundo pico que se recuerda («Los dos dijisteis lo mismo»), sin recompensas aleatorias ni rerolls. Además, la conversación empieza con contenido en vez de un silencio incómodo. Es barato y mayormente de servidor, así que es robusto para la demo en directo.",
   "how": "SERVIDOR: tabla nueva `rompehielos (quedada TEXT, usuario TEXT, respuesta TEXT, en INTEGER, PRIMARY KEY(quedada, usuario))` en db.ts. Nuevas rutas en app.ts: `PUT /api/quedadas/:id/rompehielos { respuesta }` guarda la respuesta pasada por limpiar(t, u) (limpiarTextoLibre, máximo 200 caracteres); se puede cambiar mientras la quedada no esté `conectados`. Si la respuesta queda vacía, 400 con «Prueba con algo más concreto». `GET /api/quedadas/:id/rompehielos` devuelve `{ pregunta: q.pregunta, mia?: string, otro_respondio: boolean, suya?: string }`. `suya` solo sale cuando estado === 'conectados'. Antes del tap, `otro_respondio` se queda en false aunque el otro haya respondido: así nadie se siente presionado ni hay contadores de demanda. Para la demo con una persona del kit: si `otro` es del kit, la respuesta del otro se genera con Claude (Haiku, conPresupuesto) desde su PerfilTexto, o sale de un cache/rompehielos.json precalentado. Si no, hay una plantilla con su p09_reto_profesional. Además, `Conexion` gana el opcional `rompehielos?: {pregunta, mia?, suya?}` en GET /api/red y en la respuesta del tap, para que RevealView lo pueda enseñar sin otra llamada. shared/api.md se actualiza. Tests en server/api/rompehielos.test.ts: la respuesta del otro no sale antes del tap, se limpia el texto libre, cancelar borra las respuestas y sale con conectados. iOS: Services/Rompehielos.swift (struct Codable nonisolated y llamadas), con escritura optimista y reintento al volver a .active, guardado en UserDefaults hasta que el servidor confirma. Features/Rompehielos/RompehielosCard.swift es una tarjeta kithGlass con la pregunta en kithDisplay, un TextField de 200 caracteres y el botón «Guardar mi respuesta» (accent; háptico success solo cuando confirma el servidor). Después enseña «Guardada. La veréis juntos al encontraros». Features/Rompehielos/RespuestasJuntas.swift es la pieza del reveal: dos columnas que se desenfocan a la vez (blur 12 a 0 en 1,2 s) con un Haptics.success al terminar.",
   "effort_hours": 2,
   "hooks_needed": "Views/Meetups/MeetupDetailView.swift: `RompehielosCard(quedadaId: q.id)` debajo del QuedadaHero cuando estado sea propuesta o confirmada. Views/Encounter/RevealView.swift: después del bloque `if let pregunta = conexion.pregunta` (línea 64), `if let r = conexion.rompehielos { RespuestasJuntas(rompehielos: r) }`. En Model/Models.swift (fuera de la lista protegida, así que lo cambia el ingeniero): añadir `var rompehielos: RompehielosRevelado?` a Conexion.",
   "server_changes": "Tabla rompehielos (db.ts), PUT/GET /api/quedadas/:id/rompehielos, campo opcional Conexion.rompehielos en /api/red y /api/tap, borrado al cancelar, cache/rompehielos.json para la demo, shared/api.md y server/api/rompehielos.test.ts.",
   "new_files": [
    "server/api/rompehielos.ts",
    "server/api/rompehielos.test.ts",
    "server/agents/cache/rompehielos.json",
    "ios/Kith/Services/Rompehielos.swift",
    "ios/Kith/Features/Rompehielos/RompehielosCard.swift",
    "ios/Kith/Features/Rompehielos/RespuestasJuntas.swift"
   ]
  },
  {
   "key": "que-te-llevas-resumen",
   "title": "Qué te llevas: resumen privado del café con Claude, siguientes pasos con recordatorio nativo y borrador de gracias",
   "why": "Hoy, después del café, solo hay un sí o no («¿Os ha servido?», RatingView). El playbook pide un cierre («Qué te llevas de hoy») que termine en un paso concreto, no en un formulario. Si dictas 20 segundos, Claude lo convierte en un resumen y en 1-3 siguientes pasos con fecha (recordatorio local dentro de la app, sin salir) más un borrador de gracias editable. Es útil de verdad: dentro de dos semanas te acuerdas de qué quedasteis. Alimenta las métricas principales (`cafe_realizado`, `valoracion`) y deja datos ricos para las presentaciones («Le ayudaste con pricing»). Es privado y nunca lo ve el otro.",
   "how": "MOTOR: server/agents/resumen.ts exporta `resumirCafe({ notas, temas_tocados, objetivo?, logrado?: 'si'|'en_parte'|'no', yo: PerfilTexto, otro: PerfilTexto, nombreOtro })`, que devuelve `{ resumen: string (≤280), pasos: {texto, cuando_dias?: number}[≤3], gracias: string (≤300, segunda persona, al otro por su nombre), aprendido: string[] (etiquetas ≤3 palabras) }`. Usa Haiku con conPresupuesto('resumen', …) y zod. La plantilla de respaldo, sin IA ni red, se construye con temas_tocados (los títulos del guion marcados en la función 1) + la primera frase de las notas + ofrece del otro. Copy de las gracias sin «Buen trabajo» ni estrellas. SERVIDOR: tabla `resumenes (conexion TEXT, usuario TEXT, json TEXT, en INTEGER, PK(conexion, usuario))`. `POST /api/conexiones/:id/resumen { notas (≤600, limpiarTextoLibre), temas_tocados: string[], logrado? }` devuelve el Resumen. Además registra `registrarSenal({de: yo, a: otro, tipo: logrado==='no' ? 'no_servido' : 'servido'})` y apunta `cafe_realizado=1` en la conexión (columna nueva). `GET /api/conexiones/:id/resumen` devuelve el guardado o 404. Solo lo ve su autor. Como ya es después del reveal, el nombre del otro está permitido. La quedada sigue siendo anónima para terceros. iOS: Features/QueTeLlevas/QueTeLlevasView.swift es una hoja en 3 pasos («Paso 1 de 3»). (1) «¿Lo conseguiste?» con chips sí / en parte / no y el objetivo si existe. (2) «Cuéntamelo en 20 segundos»: dictado con el Voice.swift existente (SFSpeechRecognizer es-ES, ya con permiso de la entrevista) o texto, con los temas del guion como chips premarcados. (3) Resultado: el resumen, los pasos como filas con un toggle «Recuérdamelo» y el borrador de gracias en un TextEditor. Los pasos se programan con UNUserNotificationCenter mediante un helper nuevo, Services/PasosSeguimiento.swift (identificador `kith.paso.<conexion>.<i>`, a las 9:00 del día +cuando_dias, máximo 3, respetando el tope semanal de avisos del playbook), y quedan dentro de la app, sin tocar Recordatorios. Si existe POST /api/gracias (otro scout), el botón «Enviar gracias» lo usa. Si no, «Guardar borrador». La hoja termina con «Todo listo. Nos vemos el lunes.», sin encadenar nada más. Mientras se genera: «Claude está ordenando lo que os llevasteis». Si falla la red, se guarda en cola local y se reintenta en .active, con la línea «No se pudo guardar, lo reintento».",
   "effort_hours": 2.5,
   "hooks_needed": "Views/Encounter/RevealView.swift, en RatingView (línea 175): al responder «Sí» o «No», presentar `.sheet { QueTeLlevasView(conexion: conexion) }`, o sustituir el par de botones por `QueTeLlevasEntrada(conexion:)`. Views/Network/NetworkView.swift, en ConnectionRow (línea 139): cuando `servido == nil` o no hay resumen, una fila «Qué te llevas de hoy» que abre la misma hoja; si ya hay resumen, enseñar `resumen` en el detalle de la ficha.",
   "server_changes": "server/agents/resumen.ts + export en index.ts + server/agents/resumen.test.ts (plantilla sin Claude, límites de longitud, sin datos de contacto); tabla resumenes y columna conexiones.cafe_realizado en db.ts; POST/GET /api/conexiones/:id/resumen en app.ts con registrarSenal; type Resumen en shared/api.md; cache/resumenes-demo.json con el café sembrado R031-R038 para la demo offline.",
   "new_files": [
    "server/agents/resumen.ts",
    "server/agents/resumen.test.ts",
    "server/agents/cache/resumenes-demo.json",
    "ios/Kith/Services/ResumenCafe.swift",
    "ios/Kith/Services/PasosSeguimiento.swift",
    "ios/Kith/Features/QueTeLlevas/QueTeLlevasView.swift",
    "ios/Kith/Features/QueTeLlevas/QueTeLlevasEntrada.swift",
    "ios/KithTests/PasosSeguimientoTests.swift"
   ]
  },
  {
   "key": "previa-en-voz",
   "title": "Tu previa en 30 segundos: briefing por voz mientras vas de camino, dentro de la app",
   "why": "El día del café vas andando con el móvil en el bolsillo. Leer en la calle es incómodo, y llegar sin acordarte de nada hace que la conversación empiece fría. Un briefing hablado de 30 s («Vas a conocer a alguien de producto en logística. Os une… Abre con…») aprovecha el trayecto, calma la ansiedad del primer café («Sitio público. Puedes cancelar sin dar explicaciones») y no te saca de la app: no hace falta ni mirar la pantalla. Reutiliza Voice.speak, que ya existe, y el guion de la función 1, así que el coste es bajo. En la demo en directo es memorable, porque el iPhone habla en el escenario.",
   "how": "No requiere servidor nuevo si existe la función 1. Sin ella, usa Quedada.pregunta + Ficha. iOS: Features/PreviaVoz/PreviaVoz.swift (clase @Observable) construye el texto con una función pura y testeable, `static func guionHablado(ficha: Ficha, local: Local?, hora: String?, guion: Guion?) -> [String]`. Son de 4 a 6 frases cortas, sin género («esta persona»), con el rol neutro, el local y los minutos (Local.minutos_a), el porqué, la apertura, un tema y el cierre tranquilizador «Sitio público. Si no te cuadra, cancelas sin dar explicaciones.». Las reproduce en cola con un AVSpeechSynthesizer propio (Voice.speak para el tiempo en curso, así que conviene uno propio con delegate para saber la frase actual y avanzar subtítulos), voz es-ES y AVAudioSession .playback con .duckOthers, para que suene con auriculares y por encima de la música. Features/PreviaVoz/PreviaVozBoton.swift es una pastilla kithGlass «Escuchar tu previa · 30 s» con un icono de onda animado (TimelineView) y subtítulos de la frase actual en Font.kithTexto sobre Theme.noche. Al terminar: Haptics.light y el texto «Listo. Disfruta el café.». Se puede pausar con un toque. No pide permisos, porque la síntesis no los necesita. Test en KithTests/PreviaVozTests.swift: guionHablado no incluye nombre ni empresa antes del tap, maneja local y guion nil, y cada frase tiene 25 palabras como mucho.",
   "effort_hours": 1.5,
   "hooks_needed": "Views/Meetups/MeetupDetailView.swift, en el estado confirmada (línea 178, junto a QuedadaHero): `PreviaVozBoton(quedada: q)`. Si otro scout monta Views/Ruta/ (ruta MapKit dentro de la app), lo ideal es añadirlo también como overlay inferior en esa pantalla de ruta, que es un archivo nuevo y no está protegido.",
   "server_changes": "Ninguno. Consume GET /api/quedadas/:id/guion de la función 1 si existe; si no, usa los campos actuales de Quedada.",
   "new_files": [
    "ios/Kith/Features/PreviaVoz/PreviaVoz.swift",
    "ios/Kith/Features/PreviaVoz/PreviaVozBoton.swift",
    "ios/KithTests/PreviaVozTests.swift"
   ]
  }
 ]
}
```
---

## 

```json
{
 "features": [
  {
   "key": "gracias",
   "title": "Gracias después del café (borrador editable, entrega uno a uno, y en la demo te contestan)",
   "why": "This is the playbook's post-coffee close ('Enviar gracias', POST /api/gracias), and on origin/main it does not exist at all: grep finds no gracias anywhere in ios, server/api or shared. Gratitude is the most honest social reward the product has. The sender gets the warm-glow of giving and the receiver gets a real, unexpected surprise, so confetti is justified there. It turns 'Tus kith' from a contact list into a relationship with a trace, and it gives the demo a second peak after the reveal (Ana sends thanks and a few seconds later receives Bruno's). It also feeds Tu huella (feature 2). There is no dark pattern in it: one thanks per coffee, never batched, 'Ahora no' shown once.",
   "how": "SERVER (new server/api/gracias.ts, mounted like montarPresentaciones):\n- Table, added in db.ts or via CREATE TABLE IF NOT EXISTS inside the module: gracias(id TEXT PK, conexion_id TEXT NOT NULL, de TEXT NOT NULL, para TEXT NOT NULL, texto TEXT NOT NULL, chips TEXT NOT NULL DEFAULT '[]', creada INTEGER NOT NULL, vista INTEGER NOT NULL DEFAULT 0, UNIQUE(conexion_id, de)). One thanks per person per coffee.\n- GET /api/gracias/borrador?conexion=C… returns { chips: string[], texto }. The chips are the te_aporta tags of that pair: join conexiones.quedada_id → quedadas.propuesta_id → propuestas, then run aportes() from aportes.ts, falling back to the other person's ofrece. The texto is a deterministic Spanish template built from the first name and the chips, e.g. 'Gracias por el café, Bruno. Me llevo lo de pricing y cómo plantear la ronda.' No Claude call, so it works offline with DEMO=1. When ANTHROPIC is available and not demo, Claude can optionally polish it (one call, capped by gasto.ts).\n- POST /api/gracias { conexion_id, texto, chips } returns Gracias. 403 if you are not a or b of the conexión, 409 if already sent. texto goes through limpiarTextoLibre and is capped at 280 chars; 400 if nothing is left. motor.registrarSenal({de, a, tipo:'gracias'}).\n- GET /api/gracias returns { recibidas: Gracias[], enviadas: Gracias[] }, where Gracias = { id, conexion_id, de: PersonaRevelada, texto, chips, creada, vista }. Revealing identity is safe because a conexión exists, so the tap already happened.\n- POST /api/gracias/:id/vista sets vista=1 for the receiver only.\n- DEMO/ATAJOS: when Ana (R031) thanks a kit person, use d.programar to insert a reciprocal thanks from that person 4 s later. The text is built from Ana's ofrece tags ('Gracias a ti, Ana. Lo de … me vino genial.'), the same pattern as Carla auto-accepting. GRACIAS_RESPUESTA_MS overrides the delay.\n- Tests in a new server/api/gracias.test.ts cover: one per conexión, 403 for a stranger, the cleaning, demo reciprocity with a fake clock, and that the borrador works with DEMO=1 offline. Document it in shared/api.md as v1.5 (type Gracias plus the 4 endpoints).\n\niOS (all new files):\n- ios/Kith/Features/Gracias/GraciasModelo.swift: nonisolated struct Gracias: Codable, Hashable, Identifiable, Sendable, plus BorradorGracias.\n- ios/Kith/Features/Gracias/GraciasAPI.swift: extension APIClient with borradorGracias(conexion:), enviarGracias(conexion:texto:chips:), gracias() and marcarVista(_:). It reuses the request helper; if that is private, add an internal wrapper in APIClient.swift, which is not protected. Also a protocol extension on KithService with throwing defaults so mocks compile.\n- ios/Kith/Features/Gracias/GraciasHoja.swift: a sheet over FondoKith(fondo: .red) with the chips (toggle with Haptics.selection), a TextEditor with the draft preloaded (max 280, live counter only past 240), the microcopy 'A Bruno le va a hacer más ilusión de lo que crees.', one primary button 'Enviar gracias' (Theme.accent, full width, scale 0.97) and 'Ahora no' as kithGlass text. The UI updates optimistically: the card closes with Haptics.light. Haptics.success fires only after the server confirms. On failure it shows the inline line 'No se pudo enviar, lo reintento.' 'Ahora no' stores the conexion_id in UserDefaults 'gracias.pospuesta'; the second time the prompt is not shown again.\n- ios/Kith/Features/Gracias/GraciasRecibida.swift: a fullScreenCover with FondoKith(fondo: .match), the sender's photo/name, the text in kithDisplay, the chips, one Haptics.success, and the close 'Guárdalo. Cuando quieras, contéstale con un café.' with a 'Cerrar' button. It calls marcarVista on appear.\n- ios/Kith/Features/Gracias/GraciasCentro.swift: an @Observable @MainActor class that polls GET /api/gracias on scenePhase .active and every 5 s while the sheet is open in demo. It exposes `pendiente: Gracias?`, the first unread received thanks, so they are shown one by one.\n- Tests in ios/KithTests/GraciasTests.swift: decoding, the 280-char trim, and that 'Ahora no' is shown only once.",
   "hooks_needed": "1) NetworkView.swift (Views/Network, protected): add `@State private var graciasPara: Conexion?` and `.sheet(item: $graciasPara) { GraciasHoja(conexion: $0) }`. In ConnectionRow, when `conexion.servido == true` and the thanks was not sent, show the secondary button 'Dar las gracias' that sets graciasPara. 2) RatingView (inside NetworkView): after valorar(servido: true) succeeds, set graciasPara = conexion instead of closing. 3) KithApp.swift or the root TabView (protected): `.environment(GraciasCentro.shared)` and `.fullScreenCover(item: $centro.pendiente) { GraciasRecibida(gracias: $0) }` so received thanks show up on any tab.",
   "new_files": [
    "server/api/gracias.ts",
    "server/api/gracias.test.ts",
    "ios/Kith/Features/Gracias/GraciasModelo.swift",
    "ios/Kith/Features/Gracias/GraciasAPI.swift",
    "ios/Kith/Features/Gracias/GraciasHoja.swift",
    "ios/Kith/Features/Gracias/GraciasRecibida.swift",
    "ios/Kith/Features/Gracias/GraciasCentro.swift",
    "ios/KithTests/GraciasTests.swift"
   ],
   "server_changes": "New module server/api/gracias.ts mounted in app.ts next to montarPresentaciones (spread its routes into `rutas`, a 2-line change). New table gracias. Demo auto-reply via programar. shared/api.md v1.5: type Gracias and GET /api/gracias/borrador, POST /api/gracias, GET /api/gracias, POST /api/gracias/:id/vista. Rate limit: 20/hora per user in limites.ts.",
   "effort_hours": 2.5
  },
  {
   "key": "huella",
   "title": "Tu huella y la línea de tiempo de cada kith (contadores acumulados, cadenas Ana → Bruno → Carla)",
   "why": "Today Tus kith shows '9 personas' and a flat list of rows (nombre, puesto, donde · día). The playbook asks for 'Tu huella' (what you gave, confirmed by others, and the chains you started), a timeline per card ('Os conocisteis · Os disteis las gracias · Presentó a Bruno'), competence ('Ahora conoces a alguien de legal, diseño y ventas') and a season goal ('Tu primer círculo: 5 kith'). This is progress and competence (Self-Determination Theory): counters only go up and there are no points or rankings. For the business pitch it is the surface that shows network value compounding. All the data already exists in conexiones, presentaciones and valoraciones (plus gracias if feature 1 lands), so this is mostly an aggregation.",
   "how": "SERVER (new server/api/huella.ts, montarHuella({db, revelada, falla})):\n- GET /api/huella returns:\n{ cafes: number (conexiones origen quedada|presentacion|evento|encuentro), personas: number (distinct others), presentaciones: number (presentaciones where presenta=yo AND estado='aceptada'), gracias_recibidas: number (0 if the gracias table is missing; check sqlite_master),\n  ambitos: string[] (distinct sector of the other users of my conexiones, up to 5, mapped to short labels: 'legal', 'diseño', 'ventas'…, taken from usuarios.sector or kit Persona sector),\n  meta: { nombre: 'Tu primer círculo', objetivo: 5|12|25 (next threshold above personas), actual: personas, completada_anterior?: string },\n  cadenas: [{ presentado: PersonaRevelada, a_quien: PersonaRevelada, cafe: boolean, cuando?: string }] (presentaciones by yo, aceptada; cafe=true if a conexion with origen='presentacion' exists between a_quien and presentado),\n  dado: [{ texto, conexion_id }] (te_aporta tags the OTHER person marked servido=true for me, e.g. 'Le ayudaste con pricing'),\n  lineas: { [conexion_id]: [{ tipo: 'conocisteis'|'os_sirvio'|'gracias'|'presento'|'te_presento', texto, en }] } }\n- Every count is cumulative, with no week window, so nothing can go down. No ranking and no comparison with others.\n- The seeded demo network for R031 (red-sembrada.json, about 9 conexiones) gives Ana a full huella offline. Tests in server/api/huella.test.ts with the demo seed: Ana gets more than 5 personas, a cadena appears after presentar plus responder(acepta, con_cafe) plus tap, and counts never go down after a cancelada.\n\niOS (new files):\n- ios/Kith/Features/Huella/HuellaModelo.swift: Codable structs (nonisolated, Sendable).\n- ios/Kith/Features/Huella/HuellaAPI.swift: an APIClient extension `huella()` and a KithService default.\n- ios/Kith/Features/Huella/HuellaTarjeta.swift: one card on kithGlass with 'Tu huella'. The counter line reads '7 cafés · 5 personas · 2 presentaciones' in Font.kithDato, using contentTransition(.numericText()) only when the value grows. The competence line reads 'Ahora conoces a alguien de legal, diseño y ventas'. The season ring is an animated trim circle in Theme.accent, labelled 'Tu primer círculo · 4 de 5'. When it completes for the first time (stored in UserDefaults 'huella.meta.<objetivo>'), it shows a one-time celebration with Haptics.success and offers the next goal as optional ('¿Otro círculo? 12 kith, sin prisa'). Chains render as three small avatars joined by a line, with 'Bruno y Carla quedaron gracias a ti' when cafe=true. With personas <= 2 the card shows the next step instead of numbers ('Tu primer café es el jueves', using app.quedadas) to respect the '0-2 nunca número' rule.\n- ios/Kith/Features/Huella/LineaKith.swift: a vertical timeline for one conexión (dots plus short lines: 'Os conocisteis en Pez Tortilla · 3 dic', 'Os disteis las gracias', 'Presentó a Bruno'), ending in the next action 'Preséntale a alguien' (opens PresentacionesHoja) or 'Guarda su contacto'. The contact is saved in-app with CNContactViewController(forNewContact:) wrapped in UIViewControllerRepresentable (ContactoNuevo.swift), so the user never leaves the app.\n- ios/Kith/Features/Huella/FichaKith.swift: a detail sheet (photo, puesto · empresa, donde/cuando, LineaKith, 'Contarle algo bueno' disabled) to replace the rating-only tap.\n- The list ends with 'Estás al día.' (FinDeLista view in the same folder).\n- Tests in KithTests/HuellaTests.swift: decoding, the threshold logic (next objective) and the 0-2 rule.",
   "hooks_needed": "NetworkView.swift (protected): 1) Replace the `Text(\"\\(conexiones.count) personas\")` line with `HuellaTarjeta()` (it loads its own data via app.intentar). 2) Make ConnectionRow's tap open `.sheet(item:) { FichaKith(conexion: $0) }` (keep the rating button inside the ficha). 3) After the ForEach, add `FinDeLista()` ('Estás al día.').",
   "new_files": [
    "server/api/huella.ts",
    "server/api/huella.test.ts",
    "ios/Kith/Features/Huella/HuellaModelo.swift",
    "ios/Kith/Features/Huella/HuellaAPI.swift",
    "ios/Kith/Features/Huella/HuellaTarjeta.swift",
    "ios/Kith/Features/Huella/LineaKith.swift",
    "ios/Kith/Features/Huella/FichaKith.swift",
    "ios/Kith/Features/Huella/ContactoNuevo.swift",
    "ios/KithTests/HuellaTests.swift"
   ],
   "server_changes": "New read-only module server/api/huella.ts with GET /api/huella, mounted in app.ts (2 lines). It reads conexiones, presentaciones, usuarios/kit sector, and gracias if present. shared/api.md v1.5: type Huella. No schema change.",
   "effort_hours": 2.5
  },
  {
   "key": "constelacion",
   "title": "Tu constelación: Tus kith como un jardín vivo y finito que crece con cada café",
   "why": "The playbook asks for 'Constelación finita que crece' in Red. Seeing your network as a growing, living shape uses the endowed-progress and IKEA effects: you built it, so it is yours. It is beautiful and calm, not a feed, and it gives the demo a striking visual (Ana's 9 seeded kith plus the chain to Carla drawn as a connected drop). Each node grows a little when something real happens: a coffee, a 'me sirvió', a thanks, a presentation. So the visual reward is tied only to real acts, never to opening the app.",
   "how": "iOS only. It uses GET /api/red, app.presentaciones and, optionally, GET /api/huella lineas.\n- ios/Kith/Features/Constelacion/ConstelacionLayout.swift: a pure, testable nonisolated struct. It places 'tú' at the centre and each kith on concentric rings by season (ring 1 = first 5, ring 2 = next 7…), with angle = stable hash(conexion.id) and a small jitter, so positions never shuffle between launches. Node radius = base + 2pt per real act (servido, gracias, presentó), capped. Edges: tú–kith always, and kith–kith for accepted presentation chains (presentado ↔ a_quien), drawn as a thin accent arc.\n- ios/Kith/Features/Constelacion/ConstelacionView.swift: a SwiftUI Canvas inside TimelineView(.animation(minimumInterval: 1/30, paused: reduceMotion)). Nodes breathe slowly (2-3% scale, 6 s period). The newest kith (cuando < 48 h) gets a one-time 'bloom' animation, stored in UserDefaults 'constelacion.visto', plus Haptics.soft. Blobs use the brand metaball look (alpha threshold plus blur filter, like the KithArtwork 'Se funden' drop) in Theme.accent on FondoKith(fondo: .red). Photos are clipped into nodes via resolved Images (AsyncImage cache). Tapping a node uses hit-testing on the layout to open FichaKith (feature 2) or a minimal card if huella is not merged. The empty ring slots of the current season are drawn as faint dotted circles ('Tu primer círculo: 3 de 5'), so the shape is visibly finite and completable. Completing the ring fires one Haptics.success and the line 'Círculo completo. Lo que viene, sin prisa.'\n- Accessibility: the Canvas is hidden from VoiceOver and replaced by an accessibilityElement listing 'Tus kith: Bruno, Carla…'. With reduceMotion everything is static.\n- ios/Kith/Features/Constelacion/ConstelacionCabecera.swift: a 220 pt tall compact header version for the top of Tus kith, with a toggle 'Ver como lista / constelación' persisted in @AppStorage.\n- Tests in KithTests/ConstelacionLayoutTests.swift: positions are deterministic, no overlap below the minimum distance for 25 nodes, and the ring capacities.",
   "hooks_needed": "NetworkView.swift (protected): insert `ConstelacionCabecera(conexiones: conexiones ?? [], presentaciones: app.presentaciones) { c in fichaPara = c }` just under the 'Tus kith' title, plus the `@State fichaPara: Conexion?` sheet if feature 2's FichaKith is not hooked already.",
   "new_files": [
    "ios/Kith/Features/Constelacion/ConstelacionLayout.swift",
    "ios/Kith/Features/Constelacion/ConstelacionView.swift",
    "ios/Kith/Features/Constelacion/ConstelacionCabecera.swift",
    "ios/KithTests/ConstelacionLayoutTests.swift"
   ],
   "server_changes": "None required. Optional: none beyond feature 2's /api/huella, which is used for node weights if available.",
   "effort_hours": 2.5
  },
  {
   "key": "impacto-presentacion",
   "title": "Cerrar el bucle de la presentación: 'Bruno y Carla quedaron gracias a ti', con límites de generosidad",
   "why": "Introductions are Kith's growth engine: each one is a new coffee nobody had to pay to acquire. That is the business slide. Today Ana presents Carla to Bruno, sees 'aceptada', and never learns whether it worked. The playbook asks for the impact loop ('Bruno y Carla quedaron el martes gracias a ti', Haptics.success, two drops merging) and for limits ('1-3 presentaciones por semana', 'Has dado mucho esta semana. Descansa.'). Learning that your favour mattered is the strongest reinforcer of prosocial behaviour, and it is true by construction because it only fires on a real tap. The limit protects people from burnout and shows the judges that the product is ethical.",
   "how": "SERVER (server/api/presentaciones.ts is ours to change):\n- In ver() for papel 'presentas' (and 'te_presentan'), add `cafe?: { cuando: string, donde: string }` when a conexion with origen='presentacion' exists between p.a_quien and p.presentado. This is a single SELECT on conexiones by pair. No anonymity issue: Ana already knows both of them.\n- Weekly limit: add a column `presentaciones_semana INTEGER` to usuarios (ALTER guarded with a PRAGMA table_info check in db.ts), default 3, accepted by PUT /api/yo { presentaciones_semana: 1..3 } and returned in Usuario. presentar() returns 429 { error: 'Has dado mucho esta semana. Descansa.' } once the user has made N presentations in the current ISO week. listar() then stops creating new 'sugerida' items for that user that week. Existing ones stay and disappear silently, with no pending counters.\n- Tests in presentaciones.test.ts: cafe appears after the direct quedada tap (Carla is from the kit and auto-taps, so it can be tested with the fake clock), the limit blocks the 4th presentation with N=3, PUT /api/yo validates the range. Update shared/api.md v1.5.\n\niOS (new files):\n- ios/Kith/Features/Impacto/ImpactoModelo.swift: `extension Presentacion { var cafe: CafePresentacion? }`. Presentacion lives in Model/Models.swift, which is not protected, so add `var cafe: CafePresentacion?` with a CodingKey there. Model is ours.\n- ios/Kith/Features/Impacto/ImpactoVigia.swift: an @Observable @MainActor class. After every app.cargarPresentaciones() it diffs the ids with cafe != nil against the set already celebrated in UserDefaults 'impacto.celebrado' and publishes `pendiente: Presentacion?` one at a time.\n- ios/Kith/Features/Impacto/ImpactoView.swift: a fullScreenCover on FondoKith(fondo: .match). The animation shows two drops (Canvas metaball, alpha threshold) drifting together over 1.2 s and fusing into the KithArtwork mark, with a rising haptic pattern (CHHapticEngine, reusing HapticsEncuentro if it exposes a ramp, otherwise a 3-step Haptics.light → medium → success). Copy: 'Bruno y Carla quedaron el martes en Pez Tortilla gracias a ti.' Then an informative line, 'Un favor de 5 minutos. Para ellos, un café.', and one button 'Cerrar' (no chaining).\n- ios/Kith/Features/Impacto/MisLimites.swift: a small Form row 'Presentaciones por semana: 1 · 2 · 3' (segmented, PUT /api/yo) with the caption 'Para que dar no te quite tiempo.'. When the server returns 429, PresentacionAcciones keeps its normal error path. The integrator can map the message, and the copy already comes from the server.\n- Demo: Ana presents Carla con café, Carla auto-accepts in 3 s, and Bruno taps 'Q…' with kit Carla, which creates the conexión. Ana's next cargarPresentaciones then triggers the celebration live on stage. Add the shortcut 'Simular café de Bruno y Carla' to the existing hidden demo menu, via a new POST /api/demo/cafe-presentacion that runs conectarEnBD for the pair and is 404 without DEMO/ATAJOS, so it works with a single iPhone.\n- Tests in KithTests/ImpactoTests.swift: decoding `cafe`, and celebrating once per id.",
   "hooks_needed": "1) KithApp.swift or the root (protected): `.environment(ImpactoVigia.shared)` and `.fullScreenCover(item: $vigia.pendiente) { ImpactoView(presentacion: $0) }`. 2) AppModelPresentaciones.cargarPresentaciones (Services, NOT protected, so we can add `ImpactoVigia.shared.revisar(presentaciones)` ourselves). 3) MeView.swift (protected): add the `MisLimites()` row in the settings section. 4) The hidden demo menu in MeView: add the button calling `app.simularCafePresentacion()`.",
   "new_files": [
    "ios/Kith/Features/Impacto/ImpactoModelo.swift",
    "ios/Kith/Features/Impacto/ImpactoVigia.swift",
    "ios/Kith/Features/Impacto/ImpactoView.swift",
    "ios/Kith/Features/Impacto/MisLimites.swift",
    "ios/KithTests/ImpactoTests.swift"
   ],
   "server_changes": "presentaciones.ts: a `cafe` field on Presentacion for presentas/te_presentan, a weekly limit with 429 and soft copy, plus POST /api/demo/cafe-presentacion (demo only). db.ts: a guarded ALTER adding usuarios.presentaciones_semana. app.ts PUT /api/yo accepts presentaciones_semana 1-3. shared/api.md v1.5.",
   "effort_hours": 2.5
  }
 ]
}
```
---

## 

```json
{
 "chosen": [
  {
   "key": "ruta-en-app",
   "title": "Ruta andando dentro de Kith (MapKit en nuestro estilo, sustituye openInMaps)",
   "spec": "BRANCH feat/ruta-en-app from origin/main.\nGOAL: the day-of-coffee route never leaves the app. Replaces AccionesQuedada.comoLlegar (ios/Kith/Views/Meetups/MeetupComponents.swift:191-194, MKMapItem.openInMaps), which is a playbook veto.\n\nFILES (all new except project.yml):\n1) ios/Kith/Logic/Rumbo.swift: `nonisolated enum Rumbo`, pure and testable.\n- `minutosAndando(metros:) -> Int` uses the same formula as server/api/locales.ts, km*1.3*60/4.8, rounded up, minimum 1. Read locales.ts and copy the exact constants.\n- `rumbo(desde:hasta:) -> Double` is the initial great-circle bearing in degrees 0-360. It takes (lat, lon) tuples or CLLocationCoordinate2D.\n- `distanciaAPolilinea(punto:, puntos:[CLLocationCoordinate2D]) -> Double` is the minimum distance from the point to the segments, using a local equirectangular projection in metres.\n- `delta(rumbo:heading:) -> Double` normalises to the range -180...180. The compass feature reuses it if merged, or keeps its own copy.\n- `origenDemo(para local: Local) -> CLLocationCoordinate2D` is a fixed point about 600 m south-west of the local, so the route still exists in the simulator, in DEMO and offline.\n- Reuse Geocerca.metros for the haversine distance. Do not edit Geocerca.\n2) ios/Kith/Services/RutaService.swift: `@MainActor @Observable final class RutaService: NSObject`, plus a nonisolated CLLocationManagerDelegate that uses MainActor.assumeIsolated, the same pattern as Services/UbicacionEvento.swift (read it first).\n- State: `posicion: CLLocationCoordinate2D?`, `ruta: MKRoute?`, `puntos: [CLLocationCoordinate2D]`, `minutos: Int`, `metros: Double`, `pasoActual: Int`, `instruccion: String?`, `aproximada: Bool` (true when the polyline is the straight-line fallback), `permisoDenegado: Bool`.\n- `empezar(local:)` asks for WhenInUse only here, never at launch. It sets kCLLocationAccuracyNearestTenMeters and distanceFilter 10, then calculates.\n- `calcular()` builds an MKDirections.Request with transportType .walking. Its source is the current position, or Rumbo.origenDemo when there is no fix after 3 s, in the simulator, when denied, or when `demo` is true. The destination is MKMapItem(placemark: MKPlacemark(coordinate: local)). Store the polyline points, expectedTravelTime and steps (skip steps with empty instructions).\n- If MKDirections fails (offline), use the straight polyline origin→local and set aproximada=true, with minutos from Rumbo.minutosAndando.\n- Recalculate when Rumbo.distanciaAPolilinea is over 40 m, at most once every 20 s, and otherwise every 60 s.\n- Move to the next step when you are within 15 m of the start of that step's polyline, and play Haptics light when the step changes.\n- `parar()` runs on disappear. Pause updates when scenePhase is not .active.\n- In DEMO, `simular()` interpolates the position from the demo origin to the local over about 25 s with a Timer, so the arrival can be shown on stage.\n3) ios/Kith/Views/Ruta/RutaView.swift: `RutaView(quedada: Quedada, local: Local, onLlegado: (() -> Void)?, onBrujula: (() -> Void)? = nil)`, presented as a fullScreenCover.\n- Use `Map(position: $camara)` with UserAnnotation (or a custom Annotation from the demo origin when simulating) and `MapPolyline(coordinates: puntos)`, stroked with Theme.accent, lineWidth 6 and StrokeStyle(lineCap: .round, lineJoin: .round). When aproximada is true, add dash [2,10].\n- The café is an `Annotation(local.nombre, coordinate:)`: a drop in Theme.noche with the KithArtwork mark in one ink. Add a soft pulsing halo, which is static with reduceMotion.\n- `.mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll, showsTraffic: false))`. `.mapControls { MapUserLocationButton(); MapCompass(); MapPitchToggle() }`.\n- Camera: `.userLocation(followsHeading: true, fallback: .rect(boundingRect of puntos, padded))`.\n- Top: a close button as a kithGlass circle with the xmark.\n- Bottom: ONE kithGlass card.\n  - Title in Font.kithDisplay: \"Estás a 4 min de \\(local.nombre)\", or \"Ya estás aquí\" under 50 m.\n  - The next instruction in Font.kithTexto.\n  - The arrival line: \"Llegas sobre las 18:26\" (Date.now + minutes, Formato if it exists).\n  - The calm line: \"Sitio público. Puedes cancelar sin dar explicaciones.\"\n  - When aproximada: \"Ruta aproximada, sin conexión\", in secondary text, never red.\n  - When onBrujula is non-nil, a secondary kithGlass button \"Brújula\" with the systemImage location.north.line.\n  - ONE primary full-width Theme.accent button \"He llegado\", scale 0.97 on press and Haptics light on tap. It is disabled while metros > 50 and the location is known and not demo, with the caption \"Se activa a 50 m\". It is enabled whenever the location is unknown or denied (never blocks) and always in DEMO.\n  - Tapping it calls onLlegado and dismisses. The success haptic is the existing flow's job, once the server confirms /llegado. Do not fire success here.\n- Copy: Spanish, \"tú\", no \"debes\".\n- Accessibility: the card is one accessibilityElement that reads \"A 4 minutos andando de Pez Tortilla. Siguiente: gira a la derecha…\". Announce step changes with AccessibilityNotification.Announcement. Support Dynamic Type in the card, and use no hex colours.\n4) ios/project.yml (not protected): set NSLocationWhenInUseUsageDescription to \"Kith usa tu ubicación mientras tienes la app abierta para guiarte andando hasta el café y saber cuándo has llegado. No la guarda.\"\n5) ios/KithTests/RumboTests.swift:\n- minutosAndando matches locales.ts for 0, 400 and 1200 m.\n- rumbo north is ~0, east ~90, south ~180 and west ~270.\n- distanciaAPolilinea is 0 on a segment and correct perpendicular to it.\n- delta wraps (350 vs 10 gives 20).\n- origenDemo is 500-700 m from the local.\n\nSERVER: none.\n\nHOOK FOR THE INTEGRATOR (protected file, do NOT edit it; report it):\n- In MeetupComponents.swift around line 403, `comoLlegar`: replace `Button { AccionesQuedada.comoLlegar(local) }` with `Button { ruta = true }`, add `@State private var ruta = false` and `.fullScreenCover(isPresented: $ruta) { RutaView(quedada: quedada, local: local, onLlegado: onLlegado) }`, and change the label to \"Ver ruta\".\n- Delete AccionesQuedada.comoLlegar so no openInMaps remains. Do the same in MeetupDetailView if it calls it.\n- After brujula-al-cafe merges, pass `onBrujula:` to present BrujulaCafe.\n\nVERIFY: build with the given xcodebuild command, run KithTests, and git grep openInMaps to list the remaining call sites in the report."
  },
  {
   "key": "brujula-al-cafe",
   "title": "Brújula al café: flecha GPS + rumbo hasta la puerta, y relevo a Buscar (NearbyFinder)",
   "spec": "BRANCH feat/brujula-cafe from origin/main. It is independent of ruta-en-app, so it does NOT depend on Logic/Rumbo.swift.\n\nFILES (new):\n1) ios/Kith/Logic/Orientacion.swift: `nonisolated enum Orientacion` with:\n- `rumbo(desde:hasta:)` (bearing) and `delta(rumbo:heading:)` (-180...180).\n- `alineado(delta:) -> Bool`, true when |delta| < 15.\n- `umbral(metros:) -> Umbral?` for crossing the 100/50/20 m bands, with hysteresis of 5 m so the same band never fires twice.\n- `texto(metros:) -> String`: \"1,2 km\", \"220 m\", or \"Ya estás\" under 30 m.\nUse Geocerca.metros for the distance.\n2) ios/Kith/Services/RumboCafe.swift: `@MainActor @Observable final class RumboCafe: NSObject` plus a nonisolated CLLocationManagerDelegate with MainActor.assumeIsolated, copying the UbicacionEvento pattern.\n- It runs startUpdatingHeading with headingFilter 3, using trueHeading when >= 0 and magneticHeading otherwise, plus location updates.\n- It exposes `grados` (the delta for the arrow), `metros`, `alineado`, `necesitaCalibrar`, and `estado` (.buscandoSenal / .guiando / .llegaste).\n- `locationManagerShouldDisplayHeadingCalibration` returns true and sets necesitaCalibrar.\n- It asks for WhenInUse only when the screen opens. It stops on disappear and pauses when the scene is not active.\n- DEMO, simulator or no heading: `simular(minutos:)` uses a Timer to swing the heading gently (sinusoid ±40° converging to 0) and makes the metres decrease from local.minutosA*80 to 0 over about 30 s. Reading the demo flag from AppModel (servidorDemo) is fine.\n3) ios/Kith/Views/Ruta/BrujulaCafe.swift: `BrujulaCafe(quedada: Quedada, local: Local, onBuscar: () -> Void)`, a fullScreenCover.\n- Theme.noche with FondoKith behind (reading the Theme is fine, do not edit it).\n- A big arrow made by its own `nonisolated struct AgujaCafe: Shape`: a drop-like pointer. Do not touch EncounterFlowView's Brujula; copy its visual language only. The arrow is rotated by `grados` with a spring animation (interpolatingSpring, no overshoot under reduceMotion), and it glows Theme.accent when alineado.\n- Below it: the distance in Font.kithDisplay (\"220 m\"), and \"hacia \\(local.nombre)\" in kithTexto.\n- When necesitaCalibrar: \"Mueve el iPhone en forma de 8\".\n- Haptics: Haptics selection each time the arrow enters alineado (not repeated while it stays aligned), and one Haptics light at 100 m, medium at 50 m and medium at 20 m, each band at most once. This is the day gradient getting a little stronger each step.\n- Under 30 m the screen changes to \"Ya estás. Ahora, a por tu kith\". If quedada.otroLlegado it adds \"Tu kith ya está dentro. Sin prisa.\" Then a single Theme.accent full-width button \"Buscar\" (scale 0.97) that calls onBuscar and dismisses.\n- Before 30 m there is no primary button, only a kithGlass close button. The disabled reason is shown as a caption: \"Buscar se activa al llegar\".\n- Accessibility: an accessibilityValue like \"220 metros, gira ligeramente a la izquierda\", built from delta buckets (recto, ligeramente a la izquierda/derecha, a la izquierda/derecha, detrás de ti). Announce it every 10 s at most. Hide the arrow image from VoiceOver.\n4) ios/KithTests/OrientacionTests.swift covers bearings for the 4 cardinals, delta wrap, alineado edges, umbral firing once per band with hysteresis, and the texto formatting.\n\nSERVER: none.\n\nHOOKS FOR THE INTEGRATOR (report only):\n(a) Once ruta-en-app is merged, pass `onBrujula: { brujula = true }` into RutaView and present BrujulaCafe from RutaView. RutaView is a new file and not protected, so the integrator can do this.\n(b) Optional in MeetupComponents.swift, case .confirmada/.llegado: a secondary kithGlass button \"Brújula al café\" presenting `BrujulaCafe(quedada: q, local: local, onBuscar: onLlegado ?? onAbrir)`.\n\nDEMO: it works in the simulator with no GPS through simular(), and needs no network."
  },
  {
   "key": "voy-de-camino",
   "title": "«Tu kith también va de camino»: ETA compartida anónima (cubos de 5 min) con ancla tranquila",
   "spec": "BRANCH feat/en-camino from origin/main.\n\nSERVER:\n1) server/api/db.ts adds two additive columns, using the same try/catch or PRAGMA guard the file already uses: quedadas.camino_a INTEGER and quedadas.camino_b INTEGER. Each holds the epoch ms of the ETA; null means not on the way.\n2) New module server/api/en-camino.ts exports `montarEnCamino(deps)`. Use the montarPresentaciones pattern: it receives {q/db, ahora, falla, quedadaDe, otroDe, esAuto, programar, verQuedada} and returns its routes. Mount it in app.ts next to montarPresentaciones with 2 lines.\n- Route POST /api/quedadas/:id/en-camino with body {eta_min}, an integer from 0 to 120. Anything else is 400 \"eta_min tiene que ser un número de 0 a 120.\"\n- The estado must be confirmada or llegado, otherwise 409.\n- It stores now + ceil5(eta_min)*60000. eta_min 0 clears it.\n- If the other user isAuto (a kit person) and has no camino yet, programar sets the other's camino to now+6 min. That way the DEMO shows the anchor offline.\n3) verQuedada adds `otro_en_camino: boolean` and `otro_llega_en_min?: number`.\n- otro_llega_en_min is rounded up to 5 and is null/false when past, when otro_llegado, or when cancelled. A 'camino' older than 2 h is ignored.\n- It also adds `yo_en_camino: boolean`.\n- Do this with a small helper exported from en-camino.ts that verQuedada calls (one line in app.ts).\n4) The llegado route clears the caller's camino, and cancelar nulls both. Add those to the existing UPDATE statements.\n5) shared/api.md gets contract rows (v1.5).\n6) New test server/api/en-camino.test.ts:\n- A posts 7, then B sees otro_en_camino true and otro_llega_en_min 10.\n- A stranger gets 403/404.\n- eta 0.5, 500 and 'x' give 400.\n- After cancel both are false.\n- After llegado it is cleared.\n- With a kit person and a fake clock, the auto camino appears.\n- It does not leak who cancelled.\nRun `npm test` in server/api.\n\nIOS:\n1) ios/Kith/Model/Models.swift (ours): add to Quedada `var otroEnCamino: Bool?`, `var otroLlegaEnMin: Int?` and `var yoEnCamino: Bool?`. They are optional, so old caches decode, and the snake_case mapping must follow KithJSON's strategy.\n2) ios/Kith/Features/EnCamino/EnCaminoAPI.swift: `extension KithService { func enCamino(quedada id: String, etaMin: Int) async throws -> Quedada }`, implemented by casting `self as? APIClient`. Otherwise it throws KithError.servidor(\"No disponible.\").\n- In APIClient.swift (ours), make `request`, `get`, `post` and `esc` internal by removing `private`. It is a one-word edit per line; other branches may make the same edit, and it merges cleanly.\n- Use a short timeout of 3 s: copy the client with timeout=3.\n3) ios/Kith/Features/EnCamino/EnCaminoLogic.swift: `nonisolated enum EnCaminoLogic` with:\n- `cubo(_ min: Int) -> Int` (ceil to 5).\n- `habilitado(hora: Date?, ahora: Date) -> Bool`, true from 90 min before to 60 min after.\n- `motivoDeshabilitado`, which returns \"Se activa 90 min antes\".\n- `texto(_ q: Quedada) -> String?`:\n  - when otroLlegado: \"Tu kith ya está allí. Sin prisa.\"\n  - when otroEnCamino: \"Tu kith también va de camino · unos 10 min\"\n  - otherwise nil. Never say that the other is NOT on the way (rules 3 and 5).\n4) ios/Kith/Features/EnCamino/EnCaminoBoton.swift: `EnCaminoBoton(quedada:)`, a full-width Theme.accent button \"Voy de camino\".\n- On tap: Haptics light immediately, then an optimistic switch to \"De camino · llegas en 8 min\", then the POST.\n- The ETA comes from MKDirections.calculateETA with .walking from the current location. Fall back to local.minutosA, and use minutosA in DEMO.\n- On failure: a soft error haptic and the inline line \"No se pudo avisar, lo reintento.\" It retries once after 5 s and again when the scene returns to active.\n- Haptics success only when the server confirms.\n- Disabled outside the window, with the reason shown as a caption.\n5) ios/Kith/Features/EnCamino/AnclaTranquila.swift: `AnclaTranquila(quedada:)`, one kithGlass row.\n- It shows two small drops (an accent dot for you, an outline for your kith) and EnCaminoLogic.texto, plus \"Sitio público. Puedes cancelar sin dar explicaciones.\"\n- While visible and the coffee is today, it polls app.service.quedada(id:) every 30 s. The Task is cancelled on disappear.\n- The first time otroEnCamino turns true it plays one Haptics light. When otroLlegado turns true it plays one medium.\n- `static func texto(_ q:)` is public for the integrator.\n- Accessibility: combine it into one element.\n6) ios/KithTests/EnCaminoTests.swift covers the cubo, the window edges, and the texto cases including nil.\n\nHOOKS FOR THE INTEGRATOR (report only):\n- MeetupComponents.swift, stage .confirmada (around line 355): `EnCaminoBoton(quedada: q)` above \"He llegado\", and `AnclaTranquila(quedada: q)` under the header.\n- EncounterFlowView status line (around line 304): use `AnclaTranquila.texto(q) ?? existing text`.\n- RutaView/BrujulaCafe (new files from the other features) can show AnclaTranquila in their card once merged.\n\nDEMO: with DEMO=1 and the kit person, the anchor appears about 1 retrasoKit after tapping, offline."
  },
  {
   "key": "senal-compartida-plan-b",
   "title": "Plan B «Enséñale esta pantalla»: color y palabra compartidos para encontraros si Nearby falla",
   "spec": "BRANCH feat/plan-b-senal from origin/main. Fully offline, no server changes.\n\nFILES (new):\n1) ios/Kith/Logic/SenalCompartida.swift: `nonisolated enum SenalCompartida` with `static func senal(quedadaId: String, dia: Date, zona: TimeZone = Europe/Madrid) -> (palabra: String, tono: Int)`.\n- It takes the SHA256 (CryptoKit) of \"\\(quedadaId)|yyyy-MM-dd\" in Madrid time. The first 2 bytes index `palabras` and the 3rd byte mod tonos.count gives `tono`.\n- `static let palabras: [String]` holds 64 warm, short, unique, easy-to-say Spanish words (Almendra, Faro, Brisa, Tortilla, Limón, Canela, Velero, Mandarina…). Avoid anything offensive or ambiguous.\n- `tonos = 8`.\n2) ios/Kith/Features/PlanB/Senales.xcassets: 8 color sets, SenalTono0…7. They are brand-safe hues around Nova blue plus warm complements, with dark variants. Colours live in the asset catalog, never as hex in views. Check that project.yml sources include the folder; Kith/ is globbed, so verify the asset catalog is picked up.\n3) ios/Kith/Features/PlanB/SenalPantalla.swift: `SenalPantalla(quedada: Quedada, onJuntos: @escaping () -> Void)`, a fullScreenCover.\n- The background is the tone colour as an animated slow gradient: a mesh of two shades of the tone, breathing, static under reduceMotion.\n- The KithArtwork logo in one ink, white.\n- The word huge in Font.kithDisplay (about 72 pt, minimumScaleFactor), with the copy \"Busca a alguien con esta misma pantalla\" and, small, \"Hoy vuestra palabra es la misma. Mañana cambia.\"\n- On appear: save UIScreen brightness and set it to 1, and set UIApplication.shared.isIdleTimerDisabled = true. Restore both on disappear. Reuse app.mantenerPantalla if it does that.\n- The single primary button \"Somos nosotros\" is Theme.accent, full width, and needs a 0.25 s hold. The hold has a rising haptic of 3 light ticks plus one medium on completion, then onJuntos is called.\n- A secondary line link: \"Si no os encontráis, cuando quieras lo dejáis para otra.\" It only dismisses; it never says anything that blames.\n- A close button in kithGlass.\n- Accessibility: the word is read with .accessibilityLabel(\"Vuestra palabra: Almendra\"), and the hold button also works with a plain VoiceOver activation (accessibilityAction).\n4) ios/Kith/Features/PlanB/PlanBDecision.swift: `nonisolated enum PlanBDecision { static func ofrecer(noUWB: Bool, permisoDenegado: Bool, segundosBuscando: TimeInterval, hayDistancia: Bool) -> Bool }`. It returns true if noUWB, if permisoDenegado, or if more than 45 s have passed without a distance.\n5) ios/Kith/Features/PlanB/PlanBSugerencia.swift: `PlanBSugerencia(accion:)`, a calm kithGlass card on the night theme with \"¿No aparece la flecha? Enséñale esta pantalla\" and a secondary button \"Enseñar pantalla\". It slides in with a soft spring and plays one Haptics light. It is never red.\n6) ios/KithTests/SenalCompartidaTests.swift:\n- Deterministic for the same id and day, and the same across timezones for the same Madrid day.\n- Differs across ids and across days in at least 95% of 200 samples.\n- No duplicate words, 64 entries, and the tono stays in range.\n- The truth table for PlanBDecision.\n\nHOOK FOR THE INTEGRATOR (EncounterFlowView, protected; report the exact lines):\n- `@State private var planB = false`.\n- In the Buscar step: `if PlanBDecision.ofrecer(noUWB: <encounter flag>, permisoDenegado: <finder flag>, segundosBuscando: t, hayDistancia: finder.distance != nil) { PlanBSugerencia { planB = true } }`.\n- `.fullScreenCover(isPresented: $planB) { SenalPantalla(quedada: q) { encounter.confirmTogether(allowed: true) } }`.\nThe builder must read Services/Encounter.swift and NearbyFinder.swift and report the real property names. The reveal stays server-confirmed through the existing POST /api/tap."
  },
  {
   "key": "gracias",
   "title": "Gracias después del café: borrador editable, entrega una a una, y en la demo te contestan",
   "spec": "BRANCH feat/gracias from origin/main. Nothing about thanks exists today.\n\nSERVER:\n1) New server/api/gracias.ts exports `montarGracias(deps)`, the same pattern as montarPresentaciones (read it). It is mounted in app.ts with 2 lines that spread its routes into `rutas`.\n- In its init: CREATE TABLE IF NOT EXISTS gracias(id TEXT PRIMARY KEY, conexion_id TEXT NOT NULL, de TEXT NOT NULL, para TEXT NOT NULL, texto TEXT NOT NULL, chips TEXT NOT NULL DEFAULT '[]', creada INTEGER NOT NULL, vista INTEGER NOT NULL DEFAULT 0, UNIQUE(conexion_id, de)).\n2) GET /api/gracias/borrador?conexion=ID returns {chips, texto}.\n- The chips are what the other person offered you. Follow conexiones.quedada_id → quedadas.propuesta_id → propuestas and use aportes.ts te_aporta. Fall back to the other user's ofrece, with at most 4 chips.\n- The texto is a deterministic template using the other's first name and the first 2 chips: \"Gracias por el café, Bruno. Me llevo lo de pricing y cómo plantear la ronda.\"\n- There is no Claude call when DEMO is set. Optionally, when ANTHROPIC is set and not in demo, polish it with one capped Haiku call through gasto.ts, falling back to the template. Skip this if time is short.\n3) POST /api/gracias {conexion_id, texto, chips} returns Gracias.\n- 403 if the caller is not part of the conexión, and 409 \"Ya le diste las gracias.\" if they already sent one.\n- texto goes through the existing free-text cleaner (limpiarTextoLibre/limpiar) and is capped at 280. 400 \"Escribe algo más concreto.\" if it ends up empty.\n- motor.registrarSenal({de, a, tipo:'gracias'}), if the motor accepts that type. If not, skip it and note that in the report.\n- Rate limit through limites.ts, 20 per hour.\n4) GET /api/gracias returns {recibidas, enviadas}, where Gracias = {id, conexion_id, de: PersonaRevelada, texto, chips, creada, vista}. Identity is safe because the conexión exists after the tap.\n5) POST /api/gracias/:id/vista sets vista=1, receiver only.\n6) DEMO: when the receiver isAuto (a kit person), programar inserts a reciprocal thanks after GRACIAS_RESPUESTA_MS (default 4000): \"Gracias a ti, Ana. Lo de <one of the sender's ofrece> me vino genial.\" This gives a live second peak.\n7) Add GET /api/red `gracias_enviada: boolean` per Conexion if it is cheap (a one-line join helper). Otherwise the iOS side derives it from GET /api/gracias.\n8) shared/api.md v1.5: the Gracias type and the 4 endpoints.\n9) server/api/gracias.test.ts covers one per conexión, 403 for a stranger, cleaning and the cap, the borrador working offline with DEMO=1, demo reciprocity with a fake clock, and vista for the receiver only.\n\nIOS (new files):\n- Features/Gracias/GraciasModelo.swift: nonisolated Codable Sendable structs Gracias and BorradorGracias.\n- Features/Gracias/GraciasAPI.swift: an `extension KithService` with borradorGracias, enviarGracias, gracias and marcarVista, implemented via `self as? APIClient`. It needs APIClient's request/get/post/esc made internal (remove `private`, the identical one-word edit other branches make).\n- Features/Gracias/GraciasHoja.swift: `GraciasHoja(conexion: Conexion)`, a sheet over FondoKith(fondo: .red).\n  - The title is \"Dale las gracias a Bruno\".\n  - The chips toggle with Haptics selection.\n  - A TextEditor preloaded with the draft, max 280, with a counter visible only past 240.\n  - The microcopy \"A Bruno le va a hacer más ilusión de lo que crees.\"\n  - One primary button \"Enviar gracias\" (Theme.accent, full width, scale 0.97), and \"Ahora no\" as kithGlass text.\n  - Sending is optimistic: Haptics light and the sheet closes. Haptics success fires only when the server confirms.\n  - On failure it reopens with the inline line \"No se pudo enviar, lo reintento.\"\n  - \"Ahora no\" stores the id in UserDefaults 'kith.gracias.pospuesta'. The second time, the prompt is not offered again.\n  - The end line is \"Todo listo. Nos vemos el lunes.\"\n- Features/Gracias/GraciasRecibida.swift: a fullScreenCover on FondoKith(fondo: .match).\n  - The sender's photo and name, the text in kithDisplay, the chips, and one Haptics success.\n  - The close line \"Guárdalo. Cuando quieras, contéstale con un café.\" and one button \"Cerrar\".\n  - It calls marcarVista on appear.\n- Features/Gracias/GraciasCentro.swift: `@MainActor @Observable final class GraciasCentro`, static shared.\n  - `revisar(app)` fetches GET /api/gracias and publishes `pendiente: Gracias?`, the first unread received thanks, so they are shown one by one, never batched.\n  - After the user sends a thanks in demo, it polls every 2 s for up to 10 s so the reply shows up live.\n  - `necesitaGracias(conexion)` is true when servido == true, nothing was sent, and it was not postponed twice.\n- Accessibility: the chips are toggles with traits and the received text is read in full.\n- KithTests/GraciasTests.swift covers decoding, the 280 trim, \"Ahora no\" shown only once, and pendiente ordering (oldest first).\n\nHOOKS FOR THE INTEGRATOR (report only):\n- NetworkView: `@State graciasPara: Conexion?` with `.sheet(item:) { GraciasHoja(conexion: $0) }`. A secondary \"Dar las gracias\" button in the row when GraciasCentro.shared.necesitaGracias(c). After RatingView valorar(servido: true) succeeds, set graciasPara.\n- At the root (KithApp, protected): `.fullScreenCover(item: $centro.pendiente) { GraciasRecibida(gracias: $0) }`, and call `GraciasCentro.shared.revisar` when the scene becomes active.\n- If AppModel (ours) has a scene-active refresh, call revisar there directly."
  },
  {
   "key": "cancelar-con-cuidado",
   "title": "Cancelar o reprogramar con un toque, sin culpas, y Kith vuelve a buscar en el momento",
   "spec": "BRANCH feat/cancelar-con-cuidado from origin/main. The server already has POST /api/quedadas/:id/cancelar (app.ts:813), but iOS cannot call it. The only exit today is a no-show.\n\nSERVER:\n1) New server/api/cancelar.ts exports `montarCancelar(deps)`, mounted in app.ts with 2 lines. It holds:\n- POST /api/quedadas/:id/reprogramar {}. It is allowed when the estado is propuesta, eligiendo or confirmada (otherwise 409). It resets local/hora and both acceptances to the elegir-sitio state, and recomputes the suggested hora with huecos.ts horaParaQuedada starting from tomorrow. Both sides see the same neutral state and nobody learns who asked. It returns verQuedada. A kit person re-proposes automatically via the existing kitPropone/programar path.\n- Extend the existing cancel. Keep the route in app.ts, but after the UPDATE call a new exported helper `reproponerTrasCancelar(yo, otro)` from cancelar.ts. It immediately tries to generate a new proposal for BOTH users for the current week, reusing the existing proposal-generation function (read app.ts around lines 394-430 and precalcular/insertarPropuesta). It excludes the just-cancelled pair and anyone they already have a proposal with this week, so there is no rematch. If nobody fits, it does nothing, and the app shows the warm 'nadie encaja' state.\n- Add an internal-only counter: a table `senales_internas(usuario, tipo, en)` with tipo 'cancela_tarde' when cancelling less than 2 h before the time. It is never exposed in any route.\n2) shared/api.md documents reprogramar and the re-propose behaviour.\n3) Tests in server/api/cancelar.test.ts:\n- Cancel leaves both seeing 'cancelada' with no who field.\n- After cancel, the caller gets a new proposal that is not with the same person.\n- reprogramar resets to the elegir state for both, and gives 409 when conectados.\n- The internal signal never appears in GET /api/quedadas or /api/red.\nAlso run `npm run test:motor` in server/agents to confirm there is no rematch within the same week. Add that test there if it is not covered.\n\nIOS:\n- Features/Cancelar/CancelarAPI.swift: an `extension KithService` with `cancelar(quedada:)` and `reprogramar(quedada:)` through `self as? APIClient`. It needs APIClient's request/get/post/esc made internal (the identical one-word edit).\n- Features/Cancelar/CancelarHoja.swift: `CancelarHoja(quedada: Quedada, onHecho: (Quedada) -> Void)`, a medium-detent sheet on kithGlass.\n  - The title is \"¿No te cuadra?\".\n  - Two options of EQUAL weight and height. \"Cambiar día u hora\" is the primary Theme.accent button and calls reprogramar. \"Lo dejamos para otra\" is a full-height kithGlass button and calls cancelar.\n  - The subtitle is \"Un toque y listo. No hace falta dar explicaciones.\"\n  - Responses are optimistic with Haptics light. After cancel, the landing screen (same sheet, second state) shows \"Pasa. Lo dejamos para otra.\" with the line \"Kith ya está buscando a alguien para ti.\" and one button \"Vale\".\n  - After reprogramar: \"Hecho. Elegid otro momento cuando queráis.\"\n  - On error: \"No se pudo guardar, lo reintento.\"\n  - Never \"rechazado\", never who cancelled.\n- Features/Cancelar/QuedadaCancelada.swift: `QuedadaCancelada(quedada:)`, the card the integrator shows instead of a raw 'cancelada'. It reads \"Esta semana no ha cuadrado. Kith ya está buscando a alguien para ti.\" with a soft FondoKith and a secondary action \"Ver tu semana\".\n- Accessibility: both buttons are reachable with clear labels and hints.\n- After success, call app reload helpers in AppModel (ours) to refresh quedadas and propuestas, and remove the local reminder through Recordatorios.shared.quitar([Recordatorios.identificador(id)]).\n- KithTests/CancelarTests.swift: a pure `nonisolated enum CancelarLogic { static func puedeCancelar(_ q) / puedeReprogramar(_ q) }` with a truth table by estado, and a check that the copy never contains 'rechaz'.\n\nHOOKS FOR THE INTEGRATOR (report only):\n- MeetupComponents/MeetupDetailView (protected): a secondary text button \"¿No puedes? Avisa con un toque\" on propuesta/confirmada states that presents `CancelarHoja`.\n- Render `QuedadaCancelada` for estado .cancelada.\n- RutaView (new file) can include the same link once merged.\n\nDEMO: with a kit person, the new proposal appears instantly from the precomputed cache, offline."
  },
  {
   "key": "ritual-lunes",
   "title": "El lunes de Kith: tarjeta «siguiente paso», anillo de anticipación y un único aviso de las 9:00",
   "spec": "BRANCH feat/ritual-lunes from origin/main. iOS only, plus an optional server field.\n\nFILES (new):\n1) ios/Kith/Logic/SiguientePaso.swift: a pure function in a `nonisolated enum SiguientePaso`: `static func calcular(usuario: Usuario?, propuestas: PropuestasSemana?, quedadas: [Quedada], red: [Conexion], ahora: Date, zona: TimeZone = Europe/Madrid) -> Paso`.\n- Paso is an enum with a fixed priority: .onboarding > .propuestaNueva(Propuesta) (pending, my answer nil) > .elegirHora(Quedada) (propuesta/eligiendo with my side still missing; read the Models fields) > .hoyCafe(Quedada) (confirmada, same Madrid day) > .antesDelCafe(Quedada, dias) > .cerrarCafe(Conexion) (servido == nil and cuando more than 2 h ago) > .nadieEncaja(proximo: Date) > .esperando(proximo: Date, fraccion: Double).\n- proximo is the next Monday at 9:00 in Madrid.\n- fraccion = (ahora - previous Monday 9:00) / (next - previous), DST-safe through Calendar with that timezone.\n- It is deterministic: opening the app more never changes it. There is no random content.\n- `texto(paso)` returns the title, subtitle and CTA label from a dictionary in the same file:\n  - \"Falta elegir hora con tu kith\"\n  - \"Hoy, café a las 18:30 · Ver ruta\"\n  - \"En 2 días, café en Pez Tortilla\"\n  - \"¿Qué te llevas de tu café?\"\n  - nadieEncaja: \"Esta semana nadie encaja del todo. Prefiero no hacerte perder un café.\"\n  - esperando: \"Tu próximo kith llega el lunes a las 9:00\", with the close \"Todo listo. Nos vemos el lunes.\"\n2) ios/Kith/Features/Semana/TarjetaSiguientePaso.swift: `TarjetaSiguientePaso(paso: Paso, accion: (Paso) -> Void)`, a kithGlass card with exactly one Theme.accent button (scale 0.97, Haptics light).\n- The .esperando variant draws a ring, Circle().trim(from: 0, to: fraccion), stroked Theme.accent over FondoKith(fondo: .propuestas). It animates to its value once on appear and is static under reduceMotion. The big text is \"Tu próximo kith llega el lunes a las 9:00\", then \"Todo listo. Nos vemos el lunes.\", with no button.\n- .nadieEncaja offers \"Repasar tus kith\" (primary) and \"Hacer una presentación\" (secondary text). The accion closure lets the integrator switch tabs.\n- There are no badges, no red, and no \"te echamos de menos\".\n- Accessibility: the ring reads \"Faltan 3 días para tu próximo kith\".\n3) ios/Kith/Services/AvisoLunes.swift: `@MainActor final class AvisoLunes`, static shared, reusing the CentroAvisos protocol from Recordatorios.swift (read it; inject it for tests).\n- `sincronizar(propuestaVista: Bool, ahora:)` schedules ONE UNCalendarNotificationTrigger, repeats=false, id 'kith.lunes', for the next Monday at 9:00 Madrid: \"Tu kith de esta semana ya está aquí.\"\n- When the current week's proposal was already seen (UserDefaults 'kith.semanaVista' = ISO yearWeek), it is skipped to the following Monday. It never re-notifies a proposal already seen.\n- It never requests permission. It schedules only if permission is already authorised (check permisoPendiente()).\n- `marcarVista(ahora:)` is called when .propuestaNueva is displayed.\n- Wire-up inside AppModel (ours): wherever propuestas load, call `AvisoLunes.shared.sincronizar(...)`. That makes it zero-hook.\n4) ios/KithTests/SiguientePasoTests.swift:\n- The priority order.\n- fraccion on Sunday at 23:00 is close to 0.99, on Monday at 9:01 it is close to 0, and across the late-October DST change.\n- A seen proposal moves the notice to next week.\n- The notice is scheduled at most once (with a fake CentroAvisos).\n- No permission request is made.\n\nSERVER (optional, small): GET /api/propuestas adds `proxima` (ISO, next Monday 9:00 Madrid, computed with enMadrid from huecos.ts), in shared/api.md v1.5. Models PropuestasSemana gains an optional `proxima: String?`. If present, iOS prefers it.\n\nHOOK FOR THE INTEGRATOR (ProposalsView, protected): at the top, `TarjetaSiguientePaso(paso: SiguientePaso.calcular(usuario: app.usuario, propuestas: respuesta, quedadas: app.quedadas, red: app.red, ahora: .now)) { paso in /* route: tab switch or sheet */ }`. Report the actual AppModel property names."
  },
  {
   "key": "guion-del-cafe",
   "title": "Guion del café: 3 temas de Claude con citas verificadas, para no llegar en blanco",
   "spec": "BRANCH feat/guion-cafe from origin/main.\n\nMOTOR (server/agents):\n1) New guion.ts exports `guionCafe(aId, bId, opts)`, which returns {apertura, temas: [{titulo, por_que, pregunta, cita?: {campo, texto}}] (exactly 3), para_ti_ofrecer, cierre, pistas: string[3], duracion_min: 40, fuente: 'claude'|'plantilla'}.\n- It uses the existing Claude client and budget wrapper (read how the porqués are generated: clienteClaude/conPresupuesto, MODELO_TEXTO Haiku), with structured output validated by zod.\n- The prompt gets both PerfilTexto (p09-p26), the pair's verified citas and the porqués. It writes in second person, with no gender and nothing identifying.\n- Verification:\n  - Each cita.texto must appear literally in the stated profile field. Reuse the verificarPar logic.\n  - Every string passes anonimato `problemas(texto, identificables(a,b))`.\n  - If anything fails, drop the cita or fall back to the template.\n- The template (no network) is built from te_aporta/le_aportas labels and the existing verified citas.\n- Cache it in cache/guiones.json, keyed by clavePar(a,b) plus a hash of both profiles.\n2) New precalentar-guiones.ts generates the cache for the demo pairs (R031/R038/R037 and the pairs in cache/semana.json). Commit cache/guiones.json (anonymised, no raw Nova data) so DEMO=1 works offline. Export it from index.ts.\n3) New guion.test.ts covers: exactly 3 temas, literal citas, anonymity, and the template path when hayClaude() is false. Run `npm --prefix server/agents ci` if deps are missing, then `npm run test:motor`.\n\nAPI (server/api):\n- db.ts adds the guarded column quedadas.guion TEXT.\n- New module guion-ruta.ts mounted in app.ts with 2 lines: GET /api/quedadas/:id/guion.\n  - It uses quedadaDe(id, yo).\n  - If guion is empty, it calls motor.guionCafe (or the cache), stores it, and returns it, so both people see the same script and it is never paid for twice.\n  - It rotates the content to yo's point of view when needed.\n  - Before the tap, every text passes textoVisible/preguntaVisible with prohibidosDe(otro, yo).\n  - The DEMO/stub motor must return the cached or template version. Add it to motor-stub.ts.\n- shared/api.md: type Guion.\n- A test in server/api (guion.test.ts) checks no name or company before the tap, works with DEMO=1 offline, and that the second call returns the same stored script.\n\nIOS (new files):\n- Services/GuionCafe.swift:\n  - The nonisolated Codable Guion model.\n  - `extension KithService { func guion(quedada:) }` through `self as? APIClient`. It needs APIClient's request/get/post/esc made internal (the identical one-word edit).\n  - A disk cache in Application Support/guiones/<id>.json, so it can be read offline on the day.\n  - Checked topics are stored in UserDefaults 'kith.guion.hablado.<id>'.\n- Features/GuionCafe/GuionCafeView.swift: a sheet on Theme.noche with FondoKith(fondo:) behind.\n  - While loading: \"Claude está preparando vuestro café\", with three placeholder cards shimmering. No generic spinner.\n  - Then: the apertura on top in kithDisplay, and 3 kithGlass topic cards (titulo, por_que, the pregunta in quotes, and the cita in kithTexto with the label \"Lo dijo tu kith\").\n  - Tapping a card marks it \"ya lo hablamos\" with Haptics light and a check.\n  - At the bottom: \"Tú puedes ofrecer: …\", the cierre line, and \"Casi todo el mundo cree que la charla irá peor de lo que luego va.\"\n  - One primary Theme.accent button: \"Listo, me lo llevo\".\n  - The copy never says 'debes' or 'tienes que'.\n  - Accessibility: each card is one element with a toggle trait.\n- Features/GuionCafe/GuionCafeEntrada.swift: `GuionCafeEntrada(quedadaId:)`, a one-line kithGlass row \"Vuestro guion · 3 temas\" with a chevron that opens the sheet. It prefetches on appear.\n- KithTests/GuionCafeTests.swift covers decoding (with and without cita), the disk cache round-trip, and the hablado persistence.\n\nHOOK FOR THE INTEGRATOR (MeetupDetailView, protected): `GuionCafeEntrada(quedadaId: q.id)` under QuedadaHero in the propuesta/confirmada branches (around lines 154 and 178). RutaView can also show it once merged."
  }
 ],
 "dropped": [
  "de-camino-mutuo: it duplicates voy-de-camino, and voy-de-camino has the more complete spec (clears on cancel and llegado, 5-min buckets).",
  "sitio-look-around: strong, but its main hook rewrites the protected MeetupDetailView map, and Look Around coverage in Madrid makes the live demo risky. Next batch.",
  "cafe-en-vivo-live-activity: a new widget extension target with fonts, asset catalog and signing is too risky for the build the night before a live demo.",
  "llegada-automatica: overlaps with ruta-en-app (the 'Se activa a 50 m' arrival) and voy-de-camino. Background location and UIBackgroundModes add review and permission risk.",
  "antes-del-cafe: valuable, but it changes huecos.ts (the 2-4 day window) and many existing tests. guion-del-cafe covers the 'no llegar en blanco' anticipation with less churn. Next batch.",
  "cierre-cafe: it collides with gracias on POST /api/gracias and the same tables. gracias was chosen as the cleaner, demo-able second peak.",
  "ritmo-temporada: it touches the weekly allocation logic in app.ts, which is risky the night before the demo. Next batch.",
  "huella: good for the business slide, but it needs three hooks in the protected NetworkView that the UI stream is restyling. Next batch.",
  "constelacion: visual polish over Red that depends on huella/FichaKith and the protected NetworkView.",
  "impacto-presentacion: it needs a root hook plus MeView hooks and a demo endpoint. Strong, but it comes after gracias.",
  "rompehielos-a-ciegas: it overlaps guion-del-cafe and needs RevealView hooks. Next batch.",
  "que-te-llevas-resumen: it depends on guion and gracias landing first, and adds Speech plus notifications scope.",
  "previa-en-voz: cheap and fun, but it depends on guion-del-cafe. A good follow-up once the guion merges (overlay in RutaView).",
  "Remaining proposals after cancelar-con-cuidado were truncated in the input and could not be evaluated."
 ]
}
```
---

## 

```json
{
 "bugs": [
  {
   "area": "Salir de la app: rutas",
   "file": "ios/Kith/Views/Meetups/MeetupComponents.swift",
   "severity": "alta",
   "repro": "Quedada en estado confirmada (hoy o cualquier día) -> tarjeta QuedadaHero -> pulsar «Cómo llegar» (líneas 403-409, acciones de .confirmada en 364-372).",
   "actual": "AccionesQuedada.comoLlegar (línea 191-195) hace MKMapItem.openInMaps(launchOptions: walking): Kith pasa a segundo plano y se abre Apple Maps. Es el único punto de toda la app que saca al usuario fuera (grep de openURL/Link(/UIApplication.open/SFSafari/ShareLink: 0 resultados más).",
   "expected": "Ruta a pie dentro de Kith con el estilo de la marca.",
   "fix_hint": "Archivo nuevo ios/Kith/Views/Ruta/RutaQuedadaView.swift: MKDirections.Request (transportType .walking, origen MKMapItem.forCurrentLocation(), destino local.lat/lon) -> Map { MapPolyline(route.polyline).stroke(Theme.accent, lineWidth: 6); Annotation del local con KithArtwork; UserAnnotation() } con .mapStyle(.standard(pointsOfInterest: .excludingAll)), cabecera kithGlass con minutos/distancia (route.expectedTravelTime, route.distance) y lista de route.steps. Necesita CLLocationManager (ya existe permiso WhenInUse). Hook que el integrador debe añadir (archivo protegido Views/Meetups): en MeetupComponents.swift sustituir `Button { AccionesQuedada.comoLlegar(local) }` por `Button { rutaAbierta = true }` + `.fullScreenCover(isPresented: $rutaAbierta) { RutaQuedadaView(local: local) }` y borrar comoLlegar/openInMaps."
  },
  {
   "area": "Brújula hacia el sitio",
   "file": "ios/Kith/Services/NearbyFinder.swift",
   "severity": "media",
   "repro": "grep -rn 'Heading|CLHeading|bearing' ios/Kith: 0 resultados. La «brújula» de EncounterFlowView (línea 334) sólo se mueve con NearbyInteraction (object.direction en NearbyFinder.swift:141-142), es decir, a <~10 m del otro iPhone y en iPhone 14+ con cámara.",
   "actual": "Mientras vas andando al café no hay ninguna brújula ni distancia: el único modo de orientarte es salir a Apple Maps. Sin UWB (iPhone <11, simulador) la aguja nunca apunta.",
   "expected": "Brújula Kith que apunta al local (rumbo GPS + CLHeading) mientras te acercas, y que pase a NearbyInteraction al llegar.",
   "fix_hint": "Nuevo ios/Kith/Services/BrujulaLocal.swift (CLLocationManager startUpdatingHeading + startUpdatingLocation; bearing = atan2 entre coordenadas, ángulo = bearing - trueHeading) y exponer `anguloAlLocal`/`metrosAlLocal`; reutilizarlo en RutaQuedadaView y, vía hook en EncounterFlowView (protegido), usarlo como fallback cuando encounter.distance == nil."
  },
  {
   "area": "Endpoint sin uso: cancelar quedada",
   "file": "ios/Kith/Services/APIClient.swift",
   "severity": "alta",
   "repro": "Servidor DEMO en :19107. POST /api/demo/entrar {persona_id:R037} -> POST /api/demo/pareja {a:R037,b:R002,match:true} -> quedada Q9e07fd4f8e. POST /api/quedadas/Q9e07fd4f8e/cancelar -> GET /api/quedadas devuelve 'Q9e07fd4f8e cancelada'. En iOS: grep 'cancelar' en Services/ y Views/ = 0.",
   "actual": "El servidor (app.ts:813) y el contrato (shared/api.md:113) permiten cancelar, pero la app no tiene ni método en APIClient ni botón. MeetupDetailView sí pinta el estado .cancelada (líneas 33-39), pero el usuario no puede llegar a él; si no puede ir, la otra persona se queda esperando.",
   "expected": "«No puedo ir» en la quedada (antes de conectados), con confirmación neutra y sin culpa.",
   "fix_hint": "Añadir a KithService/APIClient `func cancelar(quedada id: String) async throws -> Quedada { try await post(\"/api/quedadas/\\(esc(id))/cancelar\", Empty()) }` y tras ello `Recordatorios.shared.sincronizar(q)` (quita el aviso). Hook en MeetupDetailView (protegido): botón secundario «No puedo ir» en confirmed()/chooser()."
  },
  {
   "area": "Endpoint sin uso: disponibilidad",
   "file": "ios/Kith/Services/APIClient.swift",
   "severity": "alta",
   "repro": "guardarDisponibilidad (APIClient.swift:72, PUT /api/yo) tiene 0 llamadas en ios/Kith/Views. Alta como la hace la app: POST /api/alta {apple_user:'demo-qa8',nombre:'QA Ocho'} -> usuario U89183a174a con disponibilidad [] (ni alta ni perfil envían franjas).",
   "actual": "Un usuario real nunca tiene franjas: horaParaQuedada (huecos.ts:62-70) elige la hora sólo con la disponibilidad del otro o cae a 'mañana 18:00'. Aun así MeetupDetailView.swift:73 dice «Elegido con vuestra disponibilidad», que es falso. No hay forma de editar franjas en Yo.",
   "expected": "Elegir franjas (Logic/Franjas.swift ya existe) en el alta o en Yo y guardarlas con PUT /api/yo.",
   "fix_hint": "Nuevo ios/Kith/Features/Disponibilidad/DisponibilidadView.swift (rejilla lab/fin × mañana/comida/tarde usando Franjas) que llama app.service.guardarDisponibilidad. Hook en MeView (protegido): fila «Cuándo te va bien» que abre la hoja; y/o un paso en el alta (Onboarding protegido)."
  },
  {
   "area": "Notificaciones",
   "file": "ios/Kith/App/AvisosDelegate.swift",
   "severity": "media",
   "repro": "Quedada confirmada -> Recordatorios programa aviso 1 h antes -> tocar la notificación.",
   "actual": "AvisosDelegate sólo implementa willPresent; no hay didReceive y el UNMutableNotificationContent (Recordatorios.swift:92-96) no lleva userInfo. Tocar el aviso abre la app donde estuviera, no la quedada. Además sólo existe este aviso: no hay aviso de propuesta nueva, de que el otro aceptó, de que el otro ha llegado o de presentación recibida.",
   "expected": "Tocar el aviso abre la quedada (app.quedadaAbierta = id, selectedTab = .quedadas, ya usados en DemoPairSection). Avisos locales extra con significado: «el otro ya ha llegado», «hoy es tu café».",
   "fix_hint": "En Recordatorios.programar poner contenido.userInfo = [\"quedada\": id]; en AvisosDelegate añadir userNotificationCenter(_:didReceive:) que publique el id (p. ej. NotificationCenter o AppModel compartido). AvisosDelegate no está en la lista protegida; KithApp sí (el enlace al AppModel puede requerir hook)."
  },
  {
   "area": "Modo demo sin red",
   "file": "ios/Kith/Views/Me/MeView.swift",
   "severity": "media",
   "repro": "iPhone sin acceso al Mac servidor -> franja «No hay conexión con el servidor» (KithApp.swift:70-98); SinServidorView. Único KithService es APIClient (AppModel.swift:94).",
   "actual": "La app no puede enseñar nada sin servidor; el texto dice literalmente «La app solo usa datos del servidor» (MeView.swift:118). La regla del proyecto pide modo demo con datos precargados si falla la red. Además el usuario normal ve en esa hoja «Pon la IP del Mac…» y «Motor degradado (stub)…» (MeView.swift:118,136): copy técnico.",
   "expected": "Fallback local (KithService en memoria con el caché demo) y copy sin jerga para el usuario final.",
   "fix_hint": "Nuevo ios/Kith/Services/ServicioDemoLocal.swift: KithService con fixtures (Carla R037 y su quedada) seleccionado cuando sinServidor y el usuario elige «Probar sin conexión»."
  },
  {
   "area": "Endpoints sin uso (informativo)",
   "file": "server/api/app.ts",
   "severity": "baja",
   "repro": "Comparar rutas de app.ts/presentaciones.ts con métodos de APIClient.swift.",
   "actual": "Sin cliente iOS: GET /api/locales (redundante: la quedada ya trae locales), POST /api/entrevista/turno (flujo de chat retirado, AppModel.swift:79), GET /api/stats (lo usa sólo web/landing), POST /api/quedadas/:id/cancelar y PUT /api/yo (ver arriba). Todos los demás métodos del cliente tienen ≥1 uso.",
   "expected": "Cada endpoint del contrato o se usa o se marca como retirado en shared/api.md.",
   "fix_hint": "Marcar entrevista/turno como obsoleto en shared/api.md o quitarlo; mantener locales para un futuro «Otro sitio»."
  },
  {
   "area": "Red: sin acciones sobre un kith",
   "file": "ios/Kith/Views/Network/NetworkView.swift",
   "severity": "baja",
   "repro": "GET /api/red como R037 -> 10 conexiones con {otra:{id,nombre,puesto,empresa,ciudad}, donde, cuando, origen}. En NetworkView la fila sólo tiene «Valorar» (línea 143).",
   "actual": "Tocar a una persona de tus kith no abre nada: ni ficha, ni «volver a quedar», ni presentarla, ni guardar contacto. El payload no trae datos de contacto.",
   "expected": "Ficha del kith dentro de la app con «Volver a quedar» (POST /api/demo/pareja no vale en real: falta endpoint) y «Presentar a…».",
   "fix_hint": "Nuevo Features/FichaKith/FichaKithView.swift; requiere hook NavigationLink en NetworkView (protegido) y un endpoint server para re-quedar."
  },
  {
   "area": "He llegado fuera de día",
   "file": "ios/Kith/Views/Meetups/MeetupDetailView.swift",
   "severity": "baja",
   "repro": "Quedada confirmada para otro día -> detalle -> aparece botón «He llegado» (líneas 155-162). Servidor app.ts:801 lo acepta en cualquier fecha.",
   "actual": "Se puede marcar llegada días antes y abrir la búsqueda; documentado como decisión para el jurado en MeetupComponents.swift:366, pero en uso real confunde.",
   "expected": "Sólo el día de la quedada (o con atajosDemo).",
   "fix_hint": "Condicionar a Formato.esHoy(q.hora) || app.atajosDemo."
  }
 ],
 "passed": [
  "grep de openURL / Link( / UIApplication.shared.open / SFSafariViewController / ShareLink / mailto / tel: / maps.apple / google en ios/Kith: 0 resultados; openInMaps aparece una sola vez (MeetupComponents.swift:194)",
  "Calendario ya está dentro de la app: EKEventEditViewController en una hoja (EditorEventoCalendario), con permiso de sólo escritura",
  "Recordatorio local 1 h antes de la quedada con UNUserNotificationCenter; se ve como banner también con la app abierta",
  "Sin TODO/FIXME/fatalError/«próximamente» en ios, server, shared ni web (sin contar node_modules)",
  "Los .disabled() revisados se activan todos según el estado (busy/ocupado/campo vacío); ninguno se queda desactivado siempre",
  "Los métodos de APIClient tienen al menos un uso, salvo guardarDisponibilidad",
  "Servidor DEMO=1 en :19107: salud, demo/entrar, demo/pareja, locales, cancelar, PUT /api/yo, red y alta responden bien; luego paré el servidor y borré la base de datos temporal"
 ]
}
```