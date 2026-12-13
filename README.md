<img alt="Kith. You won't know who. You'll know why." src="brand/banner/readme.png" width="100%">

**Kith** is blind coffee for the members of a community. Each week it proposes up to three people you don't know yet, without their name or photo, and tells each of you why the other is worth meeting. **Nova Recruiter** (MCP) decides who fits and **Claude** writes the why. You meet, find each other, tap iPhones, and only then do you see who it was.

> AI made reaching out free, so a connection no longer proves anything. Kith only counts what can't be automated: having met in person.

**[Web](https://kithbynova.com)** | **[Panel](https://kithbynova.com/panel/)** (private) | **[Pitch deck](pitch/deck.md)** | **[Docs](docs/)** | **[Build log](docs/build-log.md)**

Built by **laaabs** for the Claude × Nova hackathon, Madrid, 11-13 December 2026.

![iOS 17+](https://img.shields.io/badge/iOS-17%2B-1193FF?style=flat-square&logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-Swift%206-1193FF?style=flat-square&logo=swift&logoColor=white)
![Node 26](https://img.shields.io/badge/Node-26-03192E?style=flat-square&logo=nodedotjs&logoColor=white)
![Claude](https://img.shields.io/badge/Claude-the%20why-03192E?style=flat-square&logo=anthropic&logoColor=white)
![Nova Recruiter MCP](https://img.shields.io/badge/Nova%20Recruiter-MCP-03192E?style=flat-square)
![Live](https://img.shields.io/badge/live-kithbynova.com-1193FF?style=flat-square)

## Quick start: one command

Needs **Node 26** (it runs TypeScript without a build step and ships `node:sqlite`). Nothing else: no `npm install`, no keys, no network.

```bash
npm run demo         # demo mode on http://localhost:8787: no network or keys, data already computed
```

<img alt="One command: clone with Node 26, npm run demo, and /api/salud answers demo true with the real engine" src="docs/img/instalar.png" width="100%">

| Command | What it does |
|---|---|
| `npm run demo` | Demo mode on http://localhost:8787: no network or keys, with the data already computed |
| `npm start` | Real mode: uses `ANTHROPIC_API_KEY` and Nova if they are in `.env` (otherwise it falls back) |
| `npm test` | Server tests over HTTP; `npm run test:motor` runs the engine tests |
| `npm run bench` | Benchmarks the engine against 3 alternatives |
| `npm run reset` | Deletes the database (it is seeded again on start) |
| `npm run tunel` | Server plus a Cloudflare quick tunnel: prints the public URL (needs `cloudflared`) |

The first time, `npm start` and `npm test` install the engine dependencies (`server/agents`, with network) by themselves. `npm run demo` skips them: it doesn't call Claude.

## How it works

<img alt="One card, one why, one real coffee: a blind card with role, seniority and distance; the why for both sides, written by Claude from Nova Recruiter's criteria; then coffee, tap and reveal" src="docs/img/como-funciona.png" width="100%">

1. **A blind card.** Up to three proposals a week, picked for what you give each other: role, seniority, distance and community. No name, no photo, no company.
2. **The why, for both of you.** Nova Recruiter's search criteria for each profile decide who fits. Claude tags every profile and writes the why for each side, with literal quotes, plus a first question. There is only a match if both sides win.
3. **Coffee, tap, reveal.** You agree on a place and time, find each other with arrow and distance, and touch iPhones. The tap is the only way to connect, and only then you see who it was. 24 h later, your network introduces you to someone new.

## The app

<img alt="Five iOS screens: this week's blind proposal, coffee for two, find each other with arrow and distance, the reveal, and your kith" src="docs/img/pantallas.png" width="100%">

Native SwiftUI, iOS 17+, Swift 6 with strict concurrency. Build and run it from [`ios/README.md`](ios/README.md).

## Architecture

<img alt="The iOS app and the web reach kithbynova.com on laaabs-2, where Caddy routes to the API (server/api) and the landing; the API runs the engine (server/agents), which asks Nova Recruiter (MCP) and Claude, with a precomputed cache for demo mode" src="docs/img/arquitectura.png" width="100%">

<details>
<summary>The same, as a Mermaid diagram</summary>

```mermaid
flowchart LR
  app["iOS app<br/>SwiftUI · iOS 17+"]
  web["Browser"]
  subgraph laaabs2["laaabs-2 · Docker Compose"]
    caddy["Caddy<br/>https://kithbynova.com"]
    api["API<br/>server/api · Node 26 · SQLite"]
    engine["Engine<br/>server/agents"]
    cache[("Demo cache<br/>server/agents/cache")]
    landing["Landing<br/>web/landing · waitlist"]
  end
  nova["Nova Recruiter<br/>MCP · search criteria"]
  claude["Claude<br/>tags and the why"]
  app --> caddy
  web --> caddy
  caddy -->|"/api/*"| api
  caddy -->|"everything else"| landing
  api --> engine
  engine --> nova
  engine --> claude
  engine -.-> cache
```

</details>

| Piece | What it does |
|---|---|
| App ([`ios/`](ios/)) | Weekly blind proposals, meetups, find each other with arrow and distance, the tap and the reveal |
| API ([`server/api/`](server/api/)) | HTTP server for the app, SQLite state, demo mode. The engine switch lives only in `server/api/motor.ts` |
| Engine ([`server/agents/`](server/agents/)) | Matching where both sides win: tags, score per side, Claude's why with quotes, weekly allocation |
| Nova Recruiter ([`server/nova/`](server/nova/)) | MCP over HTTP with OAuth: search criteria for each profile, and "the person who is missing" |
| Landing ([`web/landing/`](web/landing/)) | kithbynova.com: the site, the Madrid waitlist and a private panel |
| Deployment | Docker Compose on laaabs-2, Caddy with Let's Encrypt on one domain ([`docs/despliegue.md`](docs/despliegue.md)) |

If the engine fails or is slow, the server uses `server/api/motor-stub.ts` and flags itself as degraded.

## Demo mode

`DEMO=1` (what `npm run demo` sets) matches with the **real engine**, not a mock, using data already computed in `server/agents/cache/`: Nova Recruiter's criteria for the 200 people in the kit, Claude's tags, and Claude's whys for the pairs shown in the demo. It answers in under a second and spends no credits. `KITH_MOTOR=stub` forces the fallback engine.

- `GET /api/salud` says whether it runs in demo (`demo: true`) and which engine it uses (`real` or `stub`).
- **Demo with one iPhone:** `POST /api/demo/entrar {"persona_id":"R031"}` returns a token (only with `DEMO=1` or `ATAJOS_DEMO=1`). The people in the kit answer by themselves after `KIT_RETRASO_MS` (4000 by default): they accept, propose a place and time, arrive and tap. In real mode, nobody from the kit answers by themselves.
- **Introductions:** Ana is R031 and Bruno is R038; both have a coffee from yesterday seeded. `POST /api/demo/adelantar` moves their recent connections 24 h back, and Carla (R037) appears introduced.
- **Demo with two iPhones:** each one signs in as a different person. `POST /api/demo/pareja {"a":"R031","b":"R038","match":true}` creates their meetup to try Find and the tap between the two phones. Without `DEMO=1` or `ATAJOS_DEMO=1` it only creates the proposal: the other person has to accept it.
- **Point the app** at the URL from `npm run tunel` (`https://….trycloudflare.com`; the first request takes ~20 s). With the iPhone on the same wifi, `http://<Mac IP>:8787` also works.

## Configuration

Copy `.env.example` to `.env` (it is in `.gitignore`). Without keys the server still works, with the fallback engine or in demo mode.

| Variable | What for |
|---|---|
| `ANTHROPIC_API_KEY`, `NOVA_API_KEY` | Real mode with Claude and Nova Recruiter |
| `PORT` | Server port (8787) |
| `DEMO=1` | Demo mode, described above |
| `ATAJOS_DEMO=1` | Real engine with the demo routes open (sign in as someone from the kit, pair, move 24 h ahead) |
| `KITH_MOTOR=stub` | Forces the fallback engine |
| `KITH_PRESUPUESTO_USD` | Claude spending cap (25 by default) |
| `KIT_RETRASO_MS` | How long the kit people take to answer (4000 by default) |
| `KIT_AGITA` | The simulated "someone nearby" tap from the kit when you shake at an event: on in demo, `0` turns it off, `1` turns it on outside demo |
| `CARLA_ACEPTA_MS` | How long Carla takes to accept an introduction by herself (3000 by default; not while someone is "Viewing as Carla") |
| `KITH_LIMITES` | Rate limits: on except with `DEMO=1`. `0` turns them off, `1` turns them on in demo too. In memory: a restart resets them |
| `MOTOR_TIMEOUT_MS`, `KITH_DB` | Engine timeout and database path |

## Requirements

| For | Needs |
|---|---|
| Server and demo | Node 26 |
| iOS app | Xcode with the iOS 17 SDK and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) |
| Real mode | Claude API key; a Nova Recruiter session (`cd server/nova && node login.ts`) |
| Deployment | Docker with `compose` ([`docs/despliegue.md`](docs/despliegue.md)) |
| Dataset | The hackathon kit in `resources/kit/` (not versioned; schema in [`docs/recursos.md`](docs/recursos.md)) |

## Structure

| Folder | What it is |
|---|---|
| [`ios/`](ios/) | The SwiftUI app |
| [`server/`](server/) | API (`api/`), engine (`agents/`), Nova Recruiter (`nova/`) and data (`data/`) |
| [`web/`](web/) | Landing with waitlist (`landing/`) |
| [`shared/`](shared/) | Contracts between streams |
| [`pitch/`](pitch/) | Deck, demo script and jury questions |
| [`docs/`](docs/) | Brief, dataset, decisions, deployment and the [build log](docs/build-log.md) |
| [`brand/`](brand/) | Brand assets and the README graphics (`node scripts/banners.ts`) |

## For the team

**If you are joining now, follow [`docs/onboarding.md`](docs/onboarding.md).** In short:

1. Clone the repo and open Claude Code at the root. The start hook shows the latest messages from the board.
2. Read `CLAUDE.md` and [`docs/flujo-agentes.md`](docs/flujo-agentes.md): who owns each folder and how to use the board (`scripts/board`).
3. Put the data kit in `resources/kit/` (download it from BuilderBase › Recursos and unzip it; it is not versioned). The schema is in [`docs/recursos.md`](docs/recursos.md).
4. `gh` signed in (`gh auth login`) with access to `bylaaabs`.

Documentation: [`docs/brief.md`](docs/brief.md) (the challenge and criteria), [`docs/recursos.md`](docs/recursos.md) (dataset, Nova Recruiter MCP and credits), [`docs/ideas.md`](docs/ideas.md), [`docs/build-log.md`](docs/build-log.md) (how we built it with Claude Code).

## Team

| Person | GitHub |
|---|---|
| Ángel Martín | [@aaangelmartin](https://github.com/aaangelmartin) |
| Antonio Rivero | [@antoriv123](https://github.com/antoriv123) |
| Álvaro Carpintero | [@alvaarocl](https://github.com/alvaarocl) |

Each of us worked with Claude Code in our own folder and worktree, coordinated through a board on a GitHub issue: see [`docs/build-log.md`](docs/build-log.md).

<img alt="Kith, made by laaabs in Madrid" src="brand/banner/pie.png" width="100%">
