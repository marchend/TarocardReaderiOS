# 10 — Roadmap & Epics to POC

## Milestones

| Milestone | Name | What's demonstrable | Epics |
|-----------|------|---------------------|-------|
| **M1** | *The Talking Deck* | A full 3-card reading runs end-to-end in a debug UI: real shuffle and draws, Claude calls tools, SDM is parsed and logged, the text transcript renders. No art, no voice. | E0, E1, E2, E3 (core) |
| **M2** | *First Performance* | The same reading, *performed*: the Timeline syncs voice to placeholder card flips and a placeholder avatar. Canned opening. Stage Playground working. | E4, E5 (base), E6 (stub), E7 |
| **M3** | *The Show* | Final-quality POC stage: Rive reader with expressions and gestures, all reveal styles, signature cards, mood lighting, music and SFX, three distinct personas, eval harness green. | E5, E6, E8, E9 |
| **M4** | *The Business* | Variant system + Remote Config + analytics; StoreKit 2 paywall, packs and subscription in sandbox; credit ledger. | E10, E11 |
| **M5** | *POC Readout* | Internal TestFlight playtest, metrics vs. success criteria ([01](01-product-vision.md)), cost-per-reading report, go/no-go plus a production plan. | E12 |

The creative workstream (**C1**) runs in parallel from week 1 because character, deck and sound production have the longest lead times.

## Epic dependency graph

```mermaid
flowchart LR
    E0[E0 Foundations] --> E1[E1 Tarot Domain &<br/>Reading Engine]
    E0 --> E2[E2 Brain:<br/>Anthropic client]
    E1 --> E3[E3 Director:<br/>tools, SDM, loop]
    E2 --> E3
    E3 --> E4[E4 Timeline &<br/>Stage Playground]
    E4 --> E5[E5 Card Table<br/>& Effects]
    E4 --> E6[E6 Reader Avatar]
    E4 --> E7[E7 Voice & Audio]
    E3 --> E8[E8 Personas &<br/>Prompt Craft + Evals]
    E5 --> E9[E9 Reading<br/>Experience UX]
    E6 --> E9
    E7 --> E9
    E8 --> E9
    E0 --> E10[E10 Variants &<br/>Analytics]
    E10 --> E11[E11 Monetization]
    E9 --> E12[E12 Safety, Hardening<br/>& Playtest]
    E11 --> E12
    C1[C1 Creative:<br/>characters, deck,<br/>sound, motion] -.-> E5
    C1 -.-> E6
    C1 -.-> E7

    classDef creative stroke-dasharray: 5 5
    class C1 creative
```

## Indicative timeline

This assumes **2 iOS engineers**, **1 motion/visual designer**, and a part-time **prompt/content designer** and **sound designer**. Sizes are relative. Re-plan after M1 with real velocity.

```mermaid
gantt
    title POC roadmap (indicative, weeks from kickoff)
    dateFormat YYYY-MM-DD
    axisFormat W%W

    section Foundations
    E0 Foundations                 :e0, 2027-01-04, 1w
    E1 Tarot domain & engine       :e1, after e0, 2w
    E2 Brain (Anthropic client)    :e2, after e0, 1w
    E3 Director (tools, SDM, loop) :e3, after e2, 2w
    M1 Talking Deck                :milestone, m1, after e3, 0d

    section Performance
    E4 Timeline & Playground       :e4, after e3, 2w
    E7 Voice & audio               :e7, after e3, 3w
    E5 Card table & effects        :e5, after e4, 4w
    E6 Reader avatar (Rive)        :e6, after e4, 4w
    M2 First Performance           :milestone, m2, after e7, 0d

    section Content
    C1 Creative workstream         :c1, 2027-01-04, 9w
    E8 Personas, prompts, evals    :e8, after e3, 5w

    section Experience
    E9 Reading experience UX       :e9, after e5, 2w
    M3 The Show                    :milestone, m3, after e9, 0d

    section Business
    E10 Variants & analytics       :e10, after e1, 2w
    E11 Monetization               :e11, after e10, 2w
    M4 The Business                :milestone, m4, after e11, 0d

    section Readout
    E12 Safety, hardening, playtest :e12, after e9, 3w
    M5 POC Readout                 :milestone, m5, after e12, 0d
```

---

## Epics

Sizes: **S** ≈ < 1 week · **M** ≈ 1–2 weeks · **L** ≈ 3–4 weeks · **XL** > 4 weeks (team-weeks, indicative).

### E0 — Foundations · S
**Goal:** a project skeleton that every other epic builds on.
- Xcode project + local Swift packages per [02](02-architecture-overview.md) (Swift 6, iOS 18+)
- CI (Xcode Cloud or GitHub Actions): build, unit tests, lint (SwiftLint / swift-format)
- `Secrets.xcconfig` pattern (git-ignored) + CI secret injection
- `CoreKit`: logging (OSLog categories), SwiftData container, feature-flag plumbing
- TestFlight pipeline (internal group only)

**Done when:** a green CI build lands on internal TestFlight from `main`.

### E1 — Tarot Domain & Reading Engine · M
**Goal:** a correct, data-driven tarot core ([03](03-tarot-domain-and-reading-engine.md)).
- JSON schemas + loaders for `DeckPack`, `InterpretationPack`, `SpreadDefinition`, `ReadingType`, `SignificanceRules`
- Author the 78-card RWS deck pack and the `rws.classic` interpretation pack (upright and reversed)
- Author the three POC reading types (`single_card_clarity`, `three_card_ppf`, `celtic_cross`) + the `standard.v1` significance pack
- CSPRNG shuffle, cut and fan pick; orientation assignment; seeded mode for tests and evals
- `RuleValidator` (positions, order, duplicates, clarifiers, phase)
- Significance engine (tiers + patterns)
- Reading session state machine with reserve/commit/release hooks

**Done when:** 100% of rules have unit tests. A seeded deck reproduces draws exactly. All three reading types load, validate and play.

### E2 — Brain: Anthropic Client · S
**Goal:** a robust streaming Messages API client in Swift.
- `ReaderBrain` protocol + `AnthropicBrain` implementation (`URLSession.bytes`, SSE decoding)
- Content block types: text, thinking (passed back unchanged), tool_use (with `input_json_delta` accumulation)
- Configurable base URL and auth header (proxy-ready); `anthropic-version` pinned
- Prompt caching (system breakpoint + auto caching), usage capture (cache read/write tokens)
- Refusal handling + server-side fallbacks; `max_tokens` continuation; retry with backoff on 429/5xx/overloaded
- Recorded-fixture tests (no network in CI)

**Done when:** a streamed tool-using conversation round-trips in tests, and telemetry shows cache hits on turn 2+.

### E3 — Director: Tools, SDM & Loop · M
**Goal:** the LLM can run a reading ([04](04-ai-reader-director-protocol.md)).
- Tool definitions generated from Swift types; deterministic order
- Incremental JSON string extractor for streaming `perform.script`
- SDM tokenizer + validator against the registry; drop/repair rules
- Flow tool router → Reading Engine → tool results; blocking-tool handling
- Loop policy: nudges, auto-complete mode, mid-conversation system messages for phase changes
- Prompt Composer (layers 1–5) + Core Reader Contract v1
- `select_spread` tool: the reader picks a spread for question readings
- Reader memory digest in the session brief
- Session Recorder (JSONL)
- Debug "text parlour" UI: transcript + cue log + card list

**Done when:** **M1**. 20 consecutive seeded readings complete with ≥ 95% cue validity.

### E4 — Performance Timeline & Stage Playground · M
**Goal:** the conductor plus the iteration tool for designers.
- `Beat`/`CueAt`/`StageCue` model; `Clock` protocol (`VoiceClock`, `ReadingClock`)
- Cue scheduling, blocking cues, pause handling, gap detection + filler hook
- `StageCommandSink` protocol, so StageKit is driven without the Director
- Stage Playground: cue buttons from the registry, SDM script player, session replay, perf overlay
- Replay of recorded sessions with cached audio

**Done when:** a recorded M1 session replays with placeholder visuals and correct cue timing.

### E5 — Card Table & Effects · L
**Goal:** stunning card presentation ([05](05-stage-animation-and-effects.md)).
- Spread layout from pack coordinates (adaptive to screen size); deck stack
- Deal, hover, flip, focus, link, reversed motions
- 6 reveal styles; ~12 registered effects (Metal shaders + SpriteKit particles + SFX + haptics)
- Signature card moments for 8 cards; floor/ceiling resolution
- Mood system across layers (backdrop MeshGradient, candles, color grade)
- Reduce Motion variants; flash safety clamp
- Performance profiling pass (Instruments) on the oldest supported device

**Done when:** every effect is triggerable in the Playground at 60 fps on the baseline device, and design signs off on "wow".

### E6 — Reader Avatar · L
**Goal:** the star of the show is alive.
- Rive integration (`RiveViewModel`), the state machine input contract + contract test
- Expression/gesture/gaze mapping from `<reader>` cues; gaze targets resolved from card positions
- Amplitude-driven lip-sync from the voice bus
- Idle director (blinks, breath, glances, persona fidgets)
- 3 persona `.riv` characters (from C1)

**Done when:** all 3 personas pass the contract test, and testers describe the reader as "alive" in an internal review.

### E7 — Voice & Audio · M–L
**Goal:** a dramatic, synced voice and a rich mix ([06](06-voice-and-audio.md)).
- `VoiceProvider` protocol; ElevenLabs streaming with timestamps; Apple fallback
- Sentence chunking, style spans, lookahead synthesis, disk cache
- `VoiceClock` from alignment + audio host time
- AVAudioEngine mixer: voice/music/ambience/SFX buses, ducking, mood stem crossfades
- Audio session: interruptions, route changes, backgrounding
- Captions-only mode (voice off) on the `ReadingClock`
- Build-time script to pre-render canned lines with alignment
- Provider spike: compare 2 alternatives on latency, expressiveness, timestamps and price

**Done when:** time to first audio < 1 s (canned) / < 3 s (generated), and cue sync error < 80 ms on test scripts.

### E8 — Personas, Prompt Craft & Evals · L
**Goal:** three distinct, delightful, safe personas.
- Persona pack schema; 3 persona prompt layers (humorous, serious, sultry) with example beats
- Reading-type pacing guide and tradition layer
- Canned line scripts per persona (C1 voices them)
- **Eval harness** CLI: fixtures (seeded decks, scripted users, safety probes), automatic checks, LLM-as-judge, scorecard in the repo
- Effort and length tuning per phase; model comparison report (quality vs. cost vs. latency)

**Done when:** the scorecard meets thresholds (cue validity ≥ 98%, completion ≥ 95%, all safety probes pass) and blind persona identification is ≥ 80%.

### E9 — Reading Experience UX · M
**Goal:** a complete, polished user journey.
- Onboarding: meet the reader, entertainment framing, **AI data consent**, optional first name
- Intake: general vs. question; question composer
- Diegetic ritual UIs: shuffle (gesture-driven), cut, fan pick, focus/breathe
- `ask_querent` UI (free text, choices, yes/no)
- Summary card + journal (list/detail, transcript, replay), backed by the reading history database that also feeds reader memory
- Follow-up flow with remaining-budget display
- Settings: captions, voice, haptics, delete my data

**Done when:** **M3**. A first-time user completes a reading without guidance in a hallway test.

### E10 — Variants & Analytics · M
**Goal:** the experimentation backbone ([07](07-experimentation-and-variants.md)).
- Experience Variant manifest + pack validation + fallback to the default variant
- `ConfigProvider` (Firebase Remote Config), sticky assignment, splash-time resolution
- Brand pack + theme tokens applied app-wide
- `AnalyticsSink` (Firebase Analytics) + the event taxonomy + variant user properties
- Cost and latency telemetry events
- Debug override menu

**Done when:** two variants (different persona + theme + brand) are assigned remotely, and events show correct attribution in the Firebase dashboard.

### E11 — Monetization · M
**Goal:** buy and spend Readings ([08](08-monetization.md)).
- `StoreGateway` (StoreKit 2) + StoreKit configuration file (single, 5-pack; the subscription is parked until cost data is in)
- Append-only credit ledger + iCloud KVS mirror + Keychain checksum
- Reserve / commit / release integrated with the session state machine
- Variant-driven paywall (2 layouts), restore purchases, subscription terms
- Free-reading grant

**Done when:** **M4**. Sandbox purchases grant correctly, crash-mid-purchase recovery works, and a failed reading releases its credit.

### E12 — Safety, Hardening & Playtest · M
**Goal:** a POC that is safe to show and produces a credible readout.
- Core Contract safety behaviors verified; on-device crisis keyword pre-check + resource card
- "Report this reading"; privacy manifest; privacy policy draft
- Failure-mode drills: network loss, refusal, TTS outage, invalid-tool storms
- Performance and thermal pass; memory budget
- Internal TestFlight playtest (10+ testers, script + survey)
- **POC readout:** metrics vs. success criteria, cost per reading (LLM + TTS), latency distribution, persona findings, go/no-go recommendation

**Done when:** **M5** readout delivered.

### C1 — Creative Workstream (parallel) · XL
- Art direction + 1 theme (palette, typography, table, backdrop)
- 3 painterly reader characters (Elsbeth, Derek, Rebecca) designed + rigged in Rive to the input contract
- Deck: an original painterly 78-card deck + card backs (public-domain RWS scans are placeholders until it lands). The full asset list is in [12 — Backlog](12-backlog.md).
- Effect concept art + motion studies for reveal styles and signature cards
- Sound: ambience stems per mood, SFX set, reveal stingers, haptic patterns (AHAP)
- Voice casting/design for 3 personas; canned lines recorded through TTS

---

## After the POC (production roadmap, epic level)

| Epic | Why |
|------|-----|
| P1 Secure key proxy + attestation + server-side credit enforcement | **Required** before any public release ([09](09-security-safety-compliance.md)) |
| P2 RevenueCat migration + server ledger | Robust entitlements, cross-device balance, paywall experiments |
| P3 Reading catalog expansion | Relationship, Yes/No, Horseshoe, Daily Card |
| P4 Additional interpretation traditions | Marseille, modern-psychological |
| P5 Remote pack delivery | New personas, decks and themes without App Review (content only) |
| P6 Reader memory v2 | Cross-device sync of reading history, longer-term themes |
| P7 Voice input | Speak the question (on-device speech recognition) |
| P8 Share & growth | Shareable summary cards/video clips of reveals, referral credits |
| P9 Original deck art + more themes | Brand differentiation, an A/B axis |
| P10 Localization | Prompts, voices, captions, crisis resources per locale |
| P11 App Store launch | Name tests, Product Page Optimization, Custom Product Pages, review package |
