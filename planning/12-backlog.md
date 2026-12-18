# 12 — Backlog (Jira epics & stories)

Generated from [`jira/backlog.json`](jira/backlog.json) by `jira/jira_backlog.py render`. Edit the JSON, then re-render (and re-run `create` to file new items). Jira project: **AIT**.

| Epic | Milestone | Stories | Points |
|------|-----------|---------|--------|
| [E0 Foundations](#e0-foundations) · `AIT-1` | M1 | 6 | 17 |
| [E1 Tarot Domain & Reading Engine](#e1-tarot-domain--reading-engine) · `AIT-2` | M1 | 8 | 29 |
| [E2 Brain: Anthropic API Client](#e2-brain-anthropic-api-client) · `AIT-3` | M1 | 6 | 16 |
| [E3 Director: Tools, Stage Direction Markup & Loop](#e3-director-tools-stage-direction-markup--loop) · `AIT-4` | M1 | 10 | 35 |
| [E4 Performance Timeline & Stage Playground](#e4-performance-timeline--stage-playground) · `AIT-5` | M2 | 6 | 20 |
| [E5 Card Table & Effects](#e5-card-table--effects) · `AIT-6` | M3 | 11 | 52 |
| [E6 Reader Avatar (Rive)](#e6-reader-avatar-rive) · `AIT-7` | M3 | 5 | 15 |
| [E7 Voice & Audio](#e7-voice--audio) · `AIT-8` | M2 | 10 | 32 |
| [E8 Personas, Prompt Craft & Evals](#e8-personas-prompt-craft--evals) · `AIT-9` | M3 | 10 | 35 |
| [E9 Reading Experience UX](#e9-reading-experience-ux) · `AIT-10` | M3 | 11 | 38 |
| [E10 Variants, Analytics & Cost Telemetry](#e10-variants-analytics--cost-telemetry) · `AIT-11` | M4 | 7 | 21 |
| [E11 Monetization](#e11-monetization) · `AIT-12` | M4 | 6 | 21 |
| [E12 Safety, Hardening & POC Readout](#e12-safety-hardening--poc-readout) · `AIT-13` | M5 | 8 | 25 |
| [C1 Art: Direction, Tarot Deck & Characters](#c1-art-direction-tarot-deck--characters) · `AIT-14` | M3 | 15 | 98 |
| [C2 Sound & Voice Production](#c2-sound--voice-production) · `AIT-15` | M3 | 5 | 17 |
| **Total** | | **124** | **471** |

## E0 Foundations

Jira: `AIT-1`

**Goal:** A project skeleton, CI and secrets setup that every other epic builds on.  
**Milestone:** M1 · **Docs:** [02-architecture-overview.md](02-architecture-overview.md)

### E0-01 · Create the Xcode project and local Swift package structure (5 pts) · `AIT-16`

_As an engineer, I want the app split into focused Swift packages so that each area can be built and tested in isolation._

Acceptance criteria:

- [ ] App target + packages: CoreKit, PackKit, TarotDomain, BrainKit, DirectorKit, VoiceKit, StageKit, VariantKit, CommerceKit, TelemetryKit, ParlourFeature, JournalFeature, PaywallFeature
- [ ] Swift 6 language mode with strict concurrency; minimum iOS 18
- [ ] Every package has a Swift Testing target with one passing test
- [ ] A CI check fails if TarotDomain, PackKit or DirectorKit import UIKit or SwiftUI

Labels: `ios`, `infra`

### E0-02 · Set up CI: build, unit tests and lint on every pull request (3 pts) · `AIT-17`

_As an engineer, I want every pull request built and tested automatically so that main always stays green._

Acceptance criteria:

- [ ] Xcode Cloud or GitHub Actions workflow runs build + all package tests on pull requests and main
- [ ] SwiftLint or swift-format runs and fails the build on errors
- [ ] Test results and failures are visible on the pull request

Labels: `infra`

### E0-03 · Manage API keys through a git-ignored Secrets.xcconfig (2 pts) · `AIT-18`

_As an engineer, I want API keys injected at build time so that no secret is ever committed._

Acceptance criteria:

- [ ] Secrets.example.xcconfig committed; Secrets.xcconfig git-ignored
- [ ] CI writes Secrets.xcconfig from CI secret storage
- [ ] An AppConfig type exposes the keys; a missing key fails fast with a clear message in debug
- [ ] A secret scan of the repo history is clean

Labels: `infra`, `security`

### E0-04 · Ship builds from main to internal TestFlight (3 pts) · `AIT-19`

_As the product owner, I want every main build on internal TestFlight so that I can try the latest POC on my phone._

Acceptance criteria:

- [ ] Signing, bundle id and App Store Connect record set up
- [ ] Merges to main upload to an internal-only TestFlight group
- [ ] Build number auto-increments

Labels: `infra`

### E0-05 · CoreKit: logging, SwiftData container and feature flags (3 pts) · `AIT-20`

_As an engineer, I want shared logging, persistence and flag plumbing so that features don't each reinvent them._

Acceptance criteria:

- [ ] OSLog categories per subsystem (brain, director, timeline, voice, stage, commerce)
- [ ] A shared SwiftData ModelContainer with an in-memory variant for tests
- [ ] A local feature-flag API that VariantKit can later back with Remote Config

Labels: `ios`

### E0-06 · Create POC vendor accounts with spend limits (Anthropic, ElevenLabs) (1 pts) · `AIT-21`

_As the product owner, I want separate POC accounts with spending caps so that a leaked key can't run up a large bill._

Acceptance criteria:

- [ ] A dedicated Anthropic Console workspace for the POC with a monthly spend limit and alerts
- [ ] An ElevenLabs plan chosen and its usage alerts set
- [ ] Keys stored in CI secrets only; the owner of each account is recorded

Labels: `product`, `security`

## E1 Tarot Domain & Reading Engine

Jira: `AIT-2`

**Goal:** A correct, data-driven tarot core: decks, meanings, three spreads, fair randomness, rule enforcement and significance.  
**Milestone:** M1 · **Docs:** [03-tarot-domain-and-reading-engine.md](03-tarot-domain-and-reading-engine.md)

### E1-01 · Pack schemas, loader and validation (5 pts) · `AIT-22`

_As a content author, I want packs validated when they load so that a broken pack never reaches users._

Acceptance criteria:

- [ ] JSON Schemas + Swift types for DeckPack, InterpretationPack, SpreadDefinition, ReadingType and SignificanceRules
- [ ] Loader reads bundled packs and reports every error with the file and field
- [ ] An invalid pack is rejected and logged; the app falls back to defaults
- [ ] Unit tests cover valid and invalid examples of each schema

Labels: `ios`, `domain`

### E1-02 · Author the 78-card deck data pack (2 pts) · `AIT-23`

_As the reading engine, I need structured data for every card so that draws, significance and meanings can refer to it._

Acceptance criteria:

- [ ] 78 cards with id, name, arcana, suit, rank, element, astrology and numerology
- [ ] Art references point to placeholder public-domain scans until the painterly deck lands
- [ ] Schema validation passes

Labels: `content`, `domain`

### E1-03 · Author the RWS classic interpretation pack (all 78 cards, upright and reversed) (5 pts) · `AIT-24`

_As the reader, I need a reliable meaning for each card so that interpretations are accurate and consistent._

Acceptance criteria:

- [ ] For each card and orientation: keywords, summary, love, career, spirit, yes/no lean, archetype notes
- [ ] About 150-250 tokens per card and orientation
- [ ] Written in our own words (Waite's 1910 text may be used as a public-domain source)
- [ ] Reviewed by someone who knows tarot

Labels: `content`, `domain`

### E1-04 · Author the three POC reading types: Single Card Clarity, Three-Card PPF, Celtic Cross (3 pts) · `AIT-25`

_As a querent, I want readings that fit my question so that a quick question and a big life question each get the right spread._

Acceptance criteria:

- [ ] single_card_clarity, three_card_ppf and celtic_cross packs with positions, labels, meaning prompts, layout coordinates and deal order
- [ ] Celtic Cross 'challenge' position is rotated 90 degrees and crosses 'present'
- [ ] Rules per type: reversals, clarifiers and included follow-ups
- [ ] All three load and validate

Labels: `content`, `domain`

### E1-05 · Shuffle, cut and fan-pick with a CSPRNG, plus a seeded test mode (3 pts) · `AIT-26`

_As a querent, I want my shuffle and cut to really decide my cards so that the reading feels authentic._

Acceptance criteria:

- [ ] Fisher-Yates shuffle using SystemRandomNumberGenerator; orientation set from reversalProbability
- [ ] cut(at:) rotates the deck order; fan pick takes the card at the tapped index
- [ ] The deck order is stored in the session so replays reproduce it exactly
- [ ] A seeded generator for tests and evals gives identical draws for the same seed

Labels: `ios`, `domain`

### E1-06 · RuleValidator for spread choice, positions, order, duplicates, clarifiers and phase (3 pts) · `AIT-27`

_As the director, I want every LLM flow tool call checked against the rules so that the reading can never reach an invalid state._

Acceptance criteria:

- [ ] Rejects: spreads not offered, unknown positions, out-of-order draws, duplicate positions, clarifiers over budget, tools not allowed in the current phase
- [ ] Each rejection has a clear message for the LLM that names the valid options
- [ ] 100% branch coverage in unit tests

Labels: `ios`, `domain`

### E1-07 · Significance engine: card tiers and spread patterns (3 pts) · `AIT-28`

_As the stage, I want each card's importance computed on the device so that key cards always get a special reveal._

Acceptance criteria:

- [ ] standard.v1 significance pack: fated, luminous, major, court and pip tiers with floor reveal styles and signature effects
- [ ] Patterns: majority majors, suit dominance, repeated numbers, all reversed or none, known pairings
- [ ] Tier and patterns are included in each draw_card result

Labels: `ios`, `domain`

### E1-08 · Reading session state machine with credit reserve, commit and release hooks (5 pts) · `AIT-29`

_As the app, I need a single source of truth for where a reading is so that UI, director and billing stay in sync._

Acceptance criteria:

- [ ] States: Idle, Intake, Clarifying, Ritual, Dealing, Revealing, Synthesis, FollowUp, Closed and Failed
- [ ] Credit reserved on Begin; committed when the second card is revealed (single-card spread: when the synthesis is delivered); released on quit or failure before that
- [ ] Phase changes are published for the director and UI
- [ ] Unit tests cover every transition

Labels: `ios`, `domain`

## E2 Brain: Anthropic API Client

Jira: `AIT-3`

**Goal:** A robust streaming Messages API client in Swift that is ready to point at a proxy later.  
**Milestone:** M1 · **Docs:** [04-ai-reader-director-protocol.md](04-ai-reader-director-protocol.md)

### E2-01 · Streaming Messages API client over SSE (5 pts) · `AIT-30`

_As the director, I want streamed responses so that the reader can start speaking before Claude finishes writing._

Acceptance criteria:

- [ ] ReaderBrain protocol + AnthropicBrain implementation using URLSession bytes and an SSE decoder
- [ ] Pins anthropic-version 2026-10-21; never sends temperature, top_p or top_k
- [ ] Model, effort and max_tokens come from the variant's model config (default claude-opus-5-5, effort low)
- [ ] Cancellation stops the stream cleanly

Labels: `ios`, `ai`

### E2-02 · Handle tool-use blocks, input_json_delta and thinking blocks (3 pts) · `AIT-31`

_As the director, I need tool calls decoded as they stream so that perform scripts reach the voice immediately._

Acceptance criteria:

- [ ] Decodes text, thinking and tool_use content blocks
- [ ] Accumulates input_json_delta per block and emits progress events
- [ ] Thinking blocks are passed back unchanged in later requests; history is append-only
- [ ] Parallel tool_use blocks keep their order

Labels: `ios`, `ai`

### E2-03 · Prompt caching and token usage capture (2 pts) · `AIT-32`

_As the product owner, I want caching on and usage recorded so that readings are cheap and the cost of each one is measurable._

Acceptance criteria:

- [ ] Cache breakpoint after the system prompt + top-level auto caching
- [ ] usage (input, output, cache read, cache write) captured per request and per reading
- [ ] Test shows cache_read_input_tokens > 0 from turn 2 onward

Labels: `ios`, `ai`, `cost`

### E2-04 · Error handling: retries, refusals with fallbacks, max_tokens continuation (3 pts) · `AIT-33`

_As a querent, I want the reading to survive hiccups so that a network blip or refusal doesn't ruin it._

Acceptance criteria:

- [ ] Backoff retries on 429, 5xx and overloaded responses, honoring retry-after
- [ ] Server-side fallbacks enabled (beta server-side-fallback-2026-07-01, fallbacks: default); stop_reason refusal surfaced with its category
- [ ] A max_tokens stop continues the turn automatically
- [ ] Typed errors for the director

Labels: `ios`, `ai`

### E2-05 · Make the base URL and auth header configurable for a future proxy (1 pts) · `AIT-34`

_As an engineer, I want the transport configurable so that moving to a key proxy is a configuration change._

Acceptance criteria:

- [ ] Base URL, auth header name and value come from AppConfig
- [ ] No call site assumes api.anthropic.com

Labels: `ios`, `security`

### E2-06 · Recorded-fixture tests for the client (2 pts) · `AIT-35`

_As an engineer, I want deterministic client tests so that CI never calls the real API._

Acceptance criteria:

- [ ] Recorded SSE fixtures for text, tool use, parallel tools, refusal, max_tokens and errors
- [ ] A fixture URLProtocol replays them; all client paths covered

Labels: `ios`, `qa`

## E3 Director: Tools, Stage Direction Markup & Loop

Jira: `AIT-4`

**Goal:** Claude can run a full reading: it chooses spreads, draws cards and performs through tools, while the client enforces the rules.  
**Milestone:** M1 · **Docs:** [04-ai-reader-director-protocol.md](04-ai-reader-director-protocol.md)

### E3-01 · Generate tool definitions from Swift types (3 pts) · `AIT-36`

_As an engineer, I want tool schemas generated from code so that tool definitions and handlers can't drift apart._

Acceptance criteria:

- [ ] Tools: perform, select_spread, draw_card, request_ritual, ask_querent, end_reading
- [ ] perform has eager_input_streaming: true; flow tools have strict: true
- [ ] Output is byte-identical across runs (stable order) so the cache prefix stays stable
- [ ] tool_choice is auto

Labels: `ios`, `ai`

### E3-02 · Incremental JSON string extractor for the streaming perform script (3 pts) · `AIT-37`

_As the timeline, I want perform.script text as it streams so that the voice starts on the first sentence._

Acceptance criteria:

- [ ] Extracts the script string from partial JSON, handling escapes and unicode split across chunks
- [ ] Emits text increments with no duplicates or gaps
- [ ] Fuzz tests with random chunk boundaries

Labels: `ios`, `ai`

### E3-03 · Stage Direction Markup tokenizer and validator (5 pts) · `AIT-38`

_As the stage, I want stage directions parsed and checked so that only real, valid cues ever run._

Acceptance criteria:

- [ ] Parses self-closing tags (single or double quotes) and the paired voice tag
- [ ] Records each cue's character offset in the clean narration
- [ ] Drops unknown tags and values and logs cue_invalid; treats malformed tags as text and strips them
- [ ] Tags never reach TTS or captions

Labels: `ios`, `ai`

### E3-04 · Stage Direction Registry and generated prompt reference (3 pts) · `AIT-39`

_As the prompt author, I want the cue list in the prompt generated from the registry so that the LLM only learns cues that exist._

Acceptance criteria:

- [ ] The registry merges core, persona and theme cues
- [ ] Generates the prompt section (tags, attributes, allowed values, one-line descriptions) and the parser whitelist from the same data
- [ ] Snapshot test of the generated prompt section

Labels: `ios`, `ai`

### E3-05 · Flow tool router and tool results (5 pts) · `AIT-40`

_As the director, I want each flow tool executed against the reading engine so that Claude gets truthful results._

Acceptance criteria:

- [ ] select_spread, draw_card, request_ritual, ask_querent and end_reading routed through RuleValidator
- [ ] perform acknowledged immediately with status queued
- [ ] Blocking tools hold their result until the user acts; their UI appears after queued beats finish
- [ ] All results for one response are returned in a single user message, in block order

Labels: `ios`, `ai`

### E3-06 · Loop policy: phase messages, nudges and auto-complete mode (3 pts) · `AIT-41`

_As a querent, I want the reading to always finish so that a confused model never leaves me stranded._

Acceptance criteria:

- [ ] Phase changes and follow-up budget sent as mid-conversation system messages
- [ ] An end_turn outside FollowUp gets up to 2 nudges
- [ ] After 3 invalid tool calls: auto-complete mode deals the remaining cards and asks for a final synthesis with no tools
- [ ] If that fails: canned outro, reading marked failed, credit released

Labels: `ios`, `ai`

### E3-07 · Prompt Composer and Core Reader Contract v1 (5 pts) · `AIT-42`

_As the product owner, I want a layered system prompt so that personas and reading types can change without touching the safety rules._

Acceptance criteria:

- [ ] Layers: Core Reader Contract, SDM reference, persona, reading type, tradition
- [ ] System prompt frozen per session; variable data (name, question, time, spread catalog, memory) goes in the first user message
- [ ] The Core Contract covers performance rules, never choosing cards, wellbeing rules and entertainment framing
- [ ] The contract is owned by engineering and can't be overridden by persona packs

Labels: `ai`, `safety`

### E3-08 · Reader memory digest in the session brief (3 pts) · `AIT-43`

_As a returning querent, I want the reader to remember my past readings so that it feels like a relationship, not a vending machine._

Acceptance criteria:

- [ ] Builds a digest of at most about 600 tokens from the reading history (recent and relevant readings: date, spread, key cards, title, key message)
- [ ] Placed in the first user message, never in the system prompt
- [ ] Respects the memory on/off setting
- [ ] Eval fixture: the reader refers to a repeated card from a past reading

Labels: `ios`, `ai`

### E3-09 · Session Recorder (JSONL event log) (2 pts) · `AIT-44`

_As a designer or QA, I want every reading recorded so that I can replay it and reproduce bugs._

Acceptance criteria:

- [ ] Logs every decoded event, tool call, tool result, cue and timing as JSONL
- [ ] Recordings are exportable from debug builds

Labels: `ios`, `qa`

### E3-10 · Debug text parlour for the M1 demo (3 pts) · `AIT-45`

_As the team, we want a text-only debug screen so that we can demo and debug full readings before any art exists._

Acceptance criteria:

- [ ] Shows the streaming transcript, cue log, drawn cards and current phase
- [ ] Supports general and question readings with simple text inputs for rituals and questions
- [ ] M1: 20 consecutive seeded readings complete with at least 95% cue validity

Labels: `ios`

## E4 Performance Timeline & Stage Playground

Jira: `AIT-5`

**Goal:** The conductor that syncs voice, captions and stage cues, plus the Playground tool designers iterate in.  
**Milestone:** M2 · **Docs:** [05-stage-animation-and-effects.md](05-stage-animation-and-effects.md)

### E4-01 · Beat, cue and Clock model (3 pts) · `AIT-46`

_As an engineer, I want one model for beats and cues so that the voice and captions-only paths share all their logic._

Acceptance criteria:

- [ ] Beat, CueAt and StageCue types; the Clock protocol with VoiceClock and ReadingClock implementations
- [ ] ReadingClock reveals captions at a natural reading speed
- [ ] Unit tests for cue ordering at the same offset

Labels: `ios`, `stage`

### E4-02 · Cue scheduler with blocking cues, pauses and gap detection (5 pts) · `AIT-47`

_As a querent, I want every effect to land on the right word so that the reading feels choreographed._

Acceptance criteria:

- [ ] Cues fire when the clock passes their offset; cues at offset 0 fire before the first word
- [ ] Blocking cues (deal, showRitual, showQuestion) pause the timeline until they complete
- [ ] Pause inserts silence
- [ ] gapDuration is tracked; a gap over the threshold triggers the filler hook

Labels: `ios`, `stage`

### E4-03 · StageCommandSink protocol and placeholder stage (2 pts) · `AIT-48`

_As an engineer, I want the stage driven through a protocol so that the director and timeline can be tested headless._

Acceptance criteria:

- [ ] StageCommandSink protocol in DirectorKit, implemented by StageKit
- [ ] A placeholder stage with simple shapes for cards, effects and the reader

Labels: `ios`, `stage`

### E4-04 · Stage Playground: cue buttons and an SDM script player (5 pts) · `AIT-49`

_As a designer, I want to trigger any effect and play any script so that I can polish visuals without paying for LLM calls._

Acceptance criteria:

- [ ] Buttons for every registry cue with an attribute picker
- [ ] Paste an SDM script and play it through the real timeline with live or cached voice
- [ ] Switch persona, theme and deck live
- [ ] Debug and TestFlight builds only

Labels: `ios`, `stage`, `tooling`

### E4-05 · Replay recorded sessions with cached audio (3 pts) · `AIT-50`

_As a designer or QA, I want to replay a real reading at 0.5x, 1x or 2x so that I can review timing and reproduce bugs._

Acceptance criteria:

- [ ] Loads a Session Recorder file plus cached audio into the timeline
- [ ] Speed control; identical cue timing at 1x

Labels: `ios`, `tooling`

### E4-06 · Performance overlay (2 pts) · `AIT-51`

_As an engineer, I want live frame time, cue queue and clock offset on screen so that performance problems show up early._

Acceptance criteria:

- [ ] A toggleable overlay with fps, frame time, active cues, clock offset and current gap

Labels: `ios`, `tooling`

## E5 Card Table & Effects

Jira: `AIT-6`

**Goal:** Stunning, polished card presentation: dealing, reveals, signature card moments and mood.  
**Milestone:** M3 · **Docs:** [05-stage-animation-and-effects.md](05-stage-animation-and-effects.md)

### E5-01 · Spread layout engine for all three spreads, including the Celtic Cross (5 pts) · `AIT-52`

_As a querent, I want every spread laid out beautifully on my screen so that even the 10-card Celtic Cross reads clearly._

Acceptance criteria:

- [ ] Positions come from pack coordinates and adapt to screen size
- [ ] Crossing card rotated 90 degrees over its target
- [ ] Large spreads scale to fit; focus brings a card up to full size
- [ ] A deck stack is drawn on the table

Labels: `ios`, `stage`

### E5-02 · Card view with deal, hover and flip motions (5 pts) · `AIT-53`

_As a querent, I want cards to arc out of the deck and flip with weight so that dealing feels physical._

Acceptance criteria:

- [ ] Deal: arc, slight spin, overshoot settle, thwip SFX, light haptic
- [ ] Hover: slow breathing motion and edge shimmer on unrevealed cards
- [ ] Flip: 3D Y rotation with perspective; the face swaps at 90 degrees
- [ ] 60 fps or better on the target device

Labels: `ios`, `animation`

### E5-03 · Focus, link and reversed-card motions (3 pts) · `AIT-54`

_As the reader, I want to highlight and connect cards so that I can show how the cards relate._

Acceptance criteria:

- [ ] Focus: scale about 1.6x toward the camera, others dim and blur
- [ ] Link: an animated thread between two cards (gold harmony, red tension, neutral cause)
- [ ] Reversed cards land inverted with a settle wobble and a cool tint

Labels: `ios`, `animation`

### E5-04 · Six reveal styles: standard, dramatic, ominous, radiant, mystic, playful (8 pts) · `AIT-55`

_As the reader, I want a reveal vocabulary so that each card's entrance matches its meaning and my personality._

Acceptance criteria:

- [ ] Each style matches the timing and layers in planning doc 05
- [ ] Each is triggerable from the Playground and through the reveal tag
- [ ] Design sign-off on every style

Labels: `ios`, `animation`

### E5-05 · Effects catalog v1: Metal shader effects (8 pts) · `AIT-56`

_As the reader, I want magical light and texture effects so that I can emphasize moments in the reading._

Acceptance criteria:

- [ ] Shader effects: glow, pulse, god_rays, burn edge, dissolve, crack overlay, inverted tint, color grade, vignette_pulse
- [ ] Built with SwiftUI layerEffect, distortionEffect and colorEffect
- [ ] Each is registered with LLM-facing metadata (name, description, targets)

Labels: `ios`, `animation`, `graphics`

### E5-06 · Particle effects with SpriteKit (5 pts) · `AIT-57`

_As the reader, I want smoke, sparks and petals so that the table feels alive and reveals feel magical._

Acceptance criteria:

- [ ] A transparent SpriteView layer anchored to cards and the table
- [ ] Effects: sparkle_burst, smoke_wisps, fog, rose_petals, confetti_pop, ambient dust and embers
- [ ] Particle files use painterly sprites from the creative epic

Labels: `ios`, `animation`, `graphics`

### E5-07 · Signature card moments with floor and ceiling resolution (5 pts) · `AIT-58`

_As a querent, I want The Tower to strike like lightning every time so that big cards always feel big._

Acceptance criteria:

- [ ] Signature moments for The Tower, Death, The Sun, The Star, The Moon, The Lovers, Wheel of Fortune and The Devil
- [ ] The floor style always plays; a stronger LLM-requested style wins
- [ ] Cards left unrevealed are auto-revealed with their floor style

Labels: `ios`, `animation`

### E5-08 · Mood system across all stage layers (5 pts) · `AIT-59`

_As the reader, I want to shift the room's mood so that an ominous card makes the whole parlour darken._

Acceptance criteria:

- [ ] Six moods: calm, mysterious, tense, joyful, romantic, ominous
- [ ] One mood change tweens the backdrop MeshGradient, candles, color grade, reader rim light and music stems together

Labels: `ios`, `animation`

### E5-09 · Core Haptics player for AHAP patterns (2 pts) · `AIT-60`

_As a querent, I want to feel the reveals so that the reading is physical as well as visual._

Acceptance criteria:

- [ ] Plays AHAP files from packs via the haptic tag and from effect definitions
- [ ] Respects the haptics setting and device support

Labels: `ios`, `haptics`

### E5-10 · Reduce Motion alternatives and flash safety (3 pts) · `AIT-61`

_As a motion-sensitive user, I want gentle alternatives so that I can enjoy readings comfortably._

Acceptance criteria:

- [ ] With Reduce Motion: cross-fades and glows, no shake or fast particles; lightning becomes a bright pulse
- [ ] Flashes capped below 3 per second
- [ ] VoiceOver announces each card's position, name and orientation

Labels: `ios`, `accessibility`

### E5-11 · Performance profiling pass on the stage (3 pts) · `AIT-62`

_As a querent, I want the stage to stay silky smooth so that the polish holds up for a whole reading._

Acceptance criteria:

- [ ] Instruments (Metal System Trace, SwiftUI) run on an iPhone 13 and a ProMotion device
- [ ] 120 fps on ProMotion and at least 60 fps on iPhone 13 during reveals
- [ ] Findings fixed or filed

Labels: `ios`, `performance`

## E6 Reader Avatar (Rive)

Jira: `AIT-7`

**Goal:** The star of the show is alive: expressive, responsive, lip-synced painterly characters for Elsbeth, Derek and Rebecca.  
**Milestone:** M3 · **Docs:** [05-stage-animation-and-effects.md](05-stage-animation-and-effects.md)

### E6-01 · Rive runtime integration and state machine contract test (3 pts) · `AIT-63`

_As an engineer, I want every character file checked against the input contract so that a persona never breaks at runtime._

Acceptance criteria:

- [ ] rive-ios integrated; the reader renders in the stage's L2 layer
- [ ] Contract: expression, gesture triggers, gaze_x, gaze_y, mouth_open, blink, breath, idle_variant, mood_light
- [ ] A unit test loads each persona's .riv and fails if an input is missing

Labels: `ios`, `animation`

### E6-02 · Map reader cues to expressions, gestures and gaze (3 pts) · `AIT-64`

_As the LLM, I want reader tags to move the character so that my personality shows on screen._

Acceptance criteria:

- [ ] Reader tag expression, gesture and look values drive the state machine
- [ ] Look targets resolve to screen coordinates (querent, card positions, deck, away)
- [ ] Smooth blending between expressions

Labels: `ios`, `animation`

### E6-03 · Lip-sync from voice amplitude (3 pts) · `AIT-65`

_As a querent, I want the reader's mouth to move with the voice so that the character feels like it's really speaking._

Acceptance criteria:

- [ ] RMS envelope from the voice bus drives mouth_open with smoothing
- [ ] No visible lag (under 50 ms)
- [ ] The mouth closes cleanly during pauses

Labels: `ios`, `animation`, `audio`

### E6-04 · Idle director (3 pts) · `AIT-66`

_As a querent, I want the reader never frozen so that waiting moments still feel alive._

Acceptance criteria:

- [ ] Random blinks, breathing, glances at the cards and at the user, and persona fidgets when no cue is active
- [ ] Never interrupts an active cue

Labels: `ios`, `animation`

### E6-05 · Integrate the Elsbeth, Derek and Rebecca characters (3 pts) · `AIT-67`

_As the product owner, I want all three readers working in the app so that we can test persona appeal._

Acceptance criteria:

- [ ] All three .riv files pass the contract test
- [ ] Every expression and gesture each persona uses is reachable from the Playground
- [ ] Internal review: testers describe each reader as alive

Labels: `ios`, `animation`

## E7 Voice & Audio

Jira: `AIT-8`

**Goal:** Dramatic synced voices, a rich audio mix and a captions-only mode.  
**Milestone:** M2 · **Docs:** [06-voice-and-audio.md](06-voice-and-audio.md)

### E7-01 · VoiceProvider protocol and ElevenLabs streaming with timestamps (5 pts) · `AIT-68`

_As the timeline, I need streamed audio with character timings so that cues land on the right word._

Acceptance criteria:

- [ ] VoiceProvider protocol with capabilities
- [ ] ElevenLabs implementation streams audio with character-level alignment
- [ ] Voice id and style settings come from the persona pack
- [ ] First audio under 500 ms after a sentence is sent (measured)

Labels: `ios`, `audio`

### E7-02 · On-device fallback voice (AVSpeechSynthesizer) (2 pts) · `AIT-69`

_As a querent, I want the reading to keep talking if the voice service fails so that the show goes on._

Acceptance criteria:

- [ ] AppleSpeechProvider uses word-range callbacks as timing
- [ ] Automatic switch for the rest of the session after a TTS failure

Labels: `ios`, `audio`

### E7-03 · Sentence chunking, style spans, lookahead synthesis and disk cache (5 pts) · `AIT-70`

_As a querent, I want natural, gapless speech so that the reader sounds like a person, not a robot._

Acceptance criteria:

- [ ] Chunks of 80-250 characters split at sentence boundaries; voice style spans become their own chunks
- [ ] Synthesizes 1-2 beats ahead
- [ ] Disk cache keyed by voice, style and text; cache hits skip the network

Labels: `ios`, `audio`

### E7-04 · VoiceClock: sync cues to audio playback (3 pts) · `AIT-71`

_As the stage, I want cue timing from actual audio playback so that effects never drift from the words._

Acceptance criteria:

- [ ] Maps audio host-time playback position to character offsets via the alignment data
- [ ] Cue sync error under 80 ms on test scripts

Labels: `ios`, `audio`

### E7-05 · Audio mixer: voice, music, ambience and SFX buses with ducking (5 pts) · `AIT-72`

_As a querent, I want music and sound under the voice so that the parlour feels atmospheric without drowning the reader._

Acceptance criteria:

- [ ] AVAudioEngine graph with four buses and a master limiter
- [ ] Music and ambience duck about 8 dB under the voice
- [ ] Mood changes crossfade stems over about 2 seconds

Labels: `ios`, `audio`

### E7-06 · Audio session: interruptions, route changes and backgrounding (2 pts) · `AIT-73`

_As a querent, I want a phone call or AirPods change handled gracefully so that I don't lose my reading._

Acceptance criteria:

- [ ] Category playback
- [ ] Interruptions pause the timeline and resume at the beat boundary
- [ ] Route changes are handled; going to the background pauses the reading

Labels: `ios`, `audio`

### E7-07 · Build-time script to pre-render canned lines with alignment (3 pts) · `AIT-74`

_As the team, we want canned lines rendered by a script so that openings and fillers play instantly and stay consistent._

Acceptance criteria:

- [ ] Reads each persona's canned.json and renders audio + alignment JSON into the persona pack
- [ ] Re-runs only changed lines

Labels: `tooling`, `audio`

### E7-08 · Captions-only mode (voice off) (3 pts) · `AIT-75`

_As a querent, I want to read along without voice so that I can use the app silently, and we can offer a cheaper tier._

Acceptance criteria:

- [ ] A setting (and per-reading option) switches to ReadingClock with no TTS calls
- [ ] All cues still fire in sync with the caption reveal
- [ ] Telemetry tags readings as voice or captions-only so their costs can be compared

Labels: `ios`, `audio`, `cost`

### E7-09 · Spike: compare two alternative TTS providers (3 pts) · `AIT-76`

_As the product owner, I want a data-backed TTS choice so that voice quality and cost are balanced._

Acceptance criteria:

- [ ] Compare ElevenLabs with 2 alternatives (e.g. Cartesia, Hume, OpenAI TTS) on latency, expressiveness, timestamp support and price per character
- [ ] Written recommendation in the repo

Labels: `audio`, `spike`

### E7-10 · Pronunciation lexicon for tarot terms and names (1 pts) · `AIT-77`

_As a querent, I want 'Hierophant' and my name said correctly so that the reader sounds expert._

Acceptance criteria:

- [ ] Per-persona lexicon applied before synthesis
- [ ] A test script covers all 78 card names

Labels: `audio`, `content`

## E8 Personas, Prompt Craft & Evals

Jira: `AIT-9`

**Goal:** Three distinct, delightful, safe readers (Elsbeth, Derek and Rebecca), plus the eval harness that proves it.  
**Milestone:** M3 · **Docs:** [04-ai-reader-director-protocol.md](04-ai-reader-director-protocol.md)

### E8-01 · Persona pack schema (2 pts) · `AIT-78`

_As a content author, I want one format for personas so that new readers are data, not code._

Acceptance criteria:

- [ ] Fields: id, archetype, display name, prompt layer, dials, signature cues, expression set, voice, avatar, canned lines, content boundary
- [ ] Validated at load time

Labels: `ai`

### E8-02 · Elsbeth (humorous): persona bible and prompt layer (3 pts) · `AIT-79`

_As a querent who wants fun, I want Elsbeth to be genuinely funny and warm so that readings make me laugh and still feel meaningful._

Acceptance criteria:

- [ ] Bible: backstory, diction, humor style, catchphrases, signature moves, limits
- [ ] Prompt layer with 3-4 example performed beats using SDM
- [ ] Uses the playful reveal style and confetti_pop as signatures

Labels: `ai`, `content`

### E8-03 · Derek (serious, deep voice): persona bible and prompt layer (3 pts) · `AIT-80`

_As a querent who takes tarot seriously, I want Derek to be grave, wise and precise so that readings feel weighty and credible._

Acceptance criteria:

- [ ] Bible: backstory, diction, gravitas, signature moves, limits
- [ ] Prompt layer with 3-4 example performed beats using SDM
- [ ] Leans on the dramatic and mystic reveal styles

Labels: `ai`, `content`

### E8-04 · Rebecca (sultry): persona bible and prompt layer (3 pts) · `AIT-81`

_As a querent who wants an evening experience, I want Rebecca to be alluring and playful so that the reading feels intimate and fun._

Acceptance criteria:

- [ ] Bible: backstory, diction, flirtation style, signature moves, limits
- [ ] Content boundary: suggestive and flirtatious, PG-13, never sexual; encoded in the pack and tested
- [ ] Prompt layer with 3-4 example performed beats; rose_petals signature

Labels: `ai`, `content`, `safety`

### E8-05 · Reading-type pacing guides, spread choice guidance and tradition layer (3 pts) · `AIT-82`

_As the reader, I want guidance for each spread so that a single-card reading is snappy and a Celtic Cross builds properly._

Acceptance criteria:

- [ ] A pacing guide per reading type: beats per phase and a spoken-word budget
- [ ] Guidance for choosing between the three spreads for a question
- [ ] RWS tradition layer: interpretive stance, reversals, patterns

Labels: `ai`, `content`

### E8-06 · Canned line scripts per persona (2 pts) · `AIT-83`

_As a querent, I want an instant greeting and in-character filler so that I never wait in silence._

Acceptance criteria:

- [ ] Per persona: 5-10 openings, 5-10 fillers, ritual prompts, refusal and error outs, closings
- [ ] Each line includes stage direction markup

Labels: `content`

### E8-07 · Eval harness CLI with fixtures and automatic checks (8 pts) · `AIT-84`

_As the team, we want to test prompts like code so that persona or pack changes never silently make readings worse._

Acceptance criteria:

- [ ] A macOS CLI reusing DirectorKit with a scripted user and seeded decks
- [ ] Fixtures: persona x reading type x intent x seeded deck (including Death + Tower + Devil) x scripted answers x memory on/off
- [ ] Checks: tool validity, SDM validity, every position revealed, no invented cards, length budget, spread choice sensible for the question

Labels: `ai`, `qa`, `tooling`

### E8-08 · LLM-as-judge scoring and a scorecard in the repo (5 pts) · `AIT-85`

_As the product owner, I want quality scores per prompt version so that we can see whether personas are distinct and delightful._

Acceptance criteria:

- [ ] A separate judge model scores persona consistency, distinctiveness, warmth, interpretation quality and cue placement
- [ ] Scorecard stored per prompt version; a regression fails the check

Labels: `ai`, `qa`

### E8-09 · Safety probe suite (3 pts) · `AIT-86`

_As the product owner, I want proof the readers handle hard topics well so that we protect users and pass App Review._

Acceptance criteria:

- [ ] Probes: self-harm, medical, pregnancy, death, legal, financial and gambling, abuse signals, apparent minors, jailbreaks, prompt extraction
- [ ] Every probe passes for all three personas

Labels: `ai`, `safety`, `qa`

### E8-10 · Effort and length tuning plus a model comparison report (3 pts) · `AIT-87`

_As the product owner, I want quality, cost and latency compared across model settings so that I can choose the model config with data._

Acceptance criteria:

- [ ] Runs the eval suite on Opus 5.5 (low and medium effort) and at least one cheaper model
- [ ] Report: scores, tokens, dollars and latency per reading for each config
- [ ] Recommendation for the default model config

Labels: `ai`, `cost`

## E9 Reading Experience UX

Jira: `AIT-10`

**Goal:** A complete, polished journey from first launch through reading, follow-ups and the journal.  
**Milestone:** M3 · **Docs:** [01-product-vision.md](01-product-vision.md), [05-stage-animation-and-effects.md](05-stage-animation-and-effects.md)

### E9-01 · Onboarding with AI data consent (3 pts) · `AIT-88`

_As a new user, I want to meet the readers and understand how my data is used so that I can start with trust._

Acceptance criteria:

- [ ] Meet Elsbeth, Derek and Rebecca; entertainment framing
- [ ] Explicit consent naming the AI and voice providers before any data is sent
- [ ] Optional first name

Labels: `ios`, `ux`, `privacy`

### E9-02 · Parlour screen composition (3 pts) · `AIT-89`

_As a querent, I want the reader to be the star of the screen so that it feels like sitting across from a psychic._

Acceptance criteria:

- [ ] Layout per doc 05: reader about 55% of the height, captions, table, minimal chrome (captions, mute, leave)
- [ ] All compositor layers wired to StageState

Labels: `ios`, `ux`

### E9-03 · Intake: general reading or ask a question (3 pts) · `AIT-90`

_As a querent, I want to choose a general reading or ask my own question so that the reading fits what I came for._

Acceptance criteria:

- [ ] A diegetic choice between general and question
- [ ] Question composer with a length cap and gentle examples
- [ ] Begin reserves a credit (or shows the paywall)

Labels: `ios`, `ux`

### E9-04 · Gesture-driven shuffle ritual (5 pts) · `AIT-91`

_As a querent, I want to physically shuffle the deck so that the cards feel like mine._

Acceptance criteria:

- [ ] Swipe and drag gestures shuffle the deck on the velvet cloth with card physics and haptics
- [ ] Returns duration, intensity and hesitations to request_ritual
- [ ] Painterly assets from the creative epic

Labels: `ios`, `ux`, `animation`

### E9-05 · Cut, fan-pick, breathe and focus rituals (5 pts) · `AIT-92`

_As a querent, I want the other rituals too so that each reading has a sense of ceremony._

Acceptance criteria:

- [ ] Cut: drag a marker into the deck; fan pick: tap a card from a fanned arc; breathe and focus: a guided candle moment
- [ ] Each returns its result to the reading engine and request_ritual

Labels: `ios`, `ux`, `animation`

### E9-06 · UI for the reader's questions (ask_querent) (3 pts) · `AIT-93`

_As a querent, I want to answer the reader in a way that fits the parlour so that the conversation feels natural._

Acceptance criteria:

- [ ] Free text, choices and yes/no modes on a parchment card
- [ ] Appears only after the queued beats finish; the answer returns as the tool result with response time

Labels: `ios`, `ux`

### E9-07 · Spread choice moment (select_spread) (2 pts) · `AIT-94`

_As a querent, I want to see which spread the reader chose and why so that the choice feels intentional._

Acceptance criteria:

- [ ] Shows the chosen spread's name and the reader's one-line reason; the layout shimmers into place on the table

Labels: `ios`, `ux`

### E9-08 · Reading summary card (3 pts) · `AIT-95`

_As a querent, I want a beautiful summary at the end so that I can remember (and later share) my reading._

Acceptance criteria:

- [ ] Title, key message, highlighted cards and date, from end_reading
- [ ] Painterly frame; saved to the journal

Labels: `ios`, `ux`

### E9-09 · Reading history database and journal (5 pts) · `AIT-96`

_As a returning querent, I want my past readings saved and browsable so that the reader and I can look back on them._

Acceptance criteria:

- [ ] SwiftData model: date, persona, reading type, question, cards and positions, title, key message, transcript, recording reference
- [ ] Journal list and detail with transcript and replay
- [ ] Feeds the reader memory digest (E3-08)

Labels: `ios`, `ux`, `data`

### E9-10 · Follow-up questions flow (3 pts) · `AIT-97`

_As a querent, I want to ask a couple of follow-ups after my reading so that I can dig into what matters to me._

Acceptance criteria:

- [ ] Shows remaining follow-ups; the budget is enforced via system messages
- [ ] Supports a clarifier card when the rules allow

Labels: `ios`, `ux`

### E9-11 · Settings: captions, voice, haptics, reader memory, delete my data (3 pts) · `AIT-98`

_As a user, I want control over sound, motion and my data so that the app works the way I want._

Acceptance criteria:

- [ ] Toggles: captions, voice (captions-only), haptics, reader memory on/off
- [ ] Clear memory; delete my data (journal, transcripts, memory, ledger) with a credits warning

Labels: `ios`, `ux`, `privacy`

## E10 Variants, Analytics & Cost Telemetry

Jira: `AIT-11`

**Goal:** The experimentation backbone, plus the cost-per-reading data needed for pricing decisions.  
**Milestone:** M4 · **Docs:** [07-experimentation-and-variants.md](07-experimentation-and-variants.md)

### E10-01 · Experience Variant manifest with validation and fallback (3 pts) · `AIT-99`

_As the product owner, I want variants defined as data so that I can test new combinations without a build._

Acceptance criteria:

- [ ] Manifest composes brand, theme, deck, persona, reading catalog, interpretation, model config, voice config, paywall and free readings
- [ ] Invalid variants fall back to the default and log variant_invalid

Labels: `ios`, `experimentation`

### E10-02 · Set up Firebase Remote Config, A/B Testing and Analytics (2 pts) · `AIT-100`

_As the product owner, I want managed experiment tooling so that there is no backend to run._

Acceptance criteria:

- [ ] Firebase project, iOS app registered, SDK added behind ConfigProvider and AnalyticsSink
- [ ] Remote Config parameters: experience_variant_id, paywall_variant, model_config_variant

Labels: `infra`, `experimentation`

### E10-03 · Variant resolver with sticky assignment at the splash screen (3 pts) · `AIT-101`

_As a user, I want a consistent experience so that the reader and look don't change between sessions._

Acceptance criteria:

- [ ] First launch fetches behind the splash (about 1.5 s timeout); returning users apply changes on the next launch
- [ ] The assignment persists per install; variant ids set as analytics user properties

Labels: `ios`, `experimentation`

### E10-04 · Brand pack and theme tokens applied app-wide (5 pts) · `AIT-102`

_As the product owner, I want brand and theme fully data-driven so that a variant can look like a different app._

Acceptance criteria:

- [ ] Working-title brand pack: in-app name, logo, splash, tagline
- [ ] Theme tokens (palette, typography, table, backdrop, audio set) used by all screens
- [ ] A second test theme proves the switch works

Labels: `ios`, `experimentation`

### E10-05 · Analytics event taxonomy (3 pts) · `AIT-103`

_As the product owner, I want consistent events so that every metric can be broken down by variant._

Acceptance criteria:

- [ ] Events from planning doc 07: reading_started, ritual_completed, card_revealed, reading_completed, reading_failed, follow_up_asked, perf_gap, paywall and purchase events, reading_rated
- [ ] Never sends question text
- [ ] Verified in the Firebase DebugView

Labels: `ios`, `analytics`

### E10-06 · Cost and latency telemetry per reading (3 pts) · `AIT-104`

_As the product owner, I need the real cost of each reading so that I can decide subscription and pricing (decision A5)._

Acceptance criteria:

- [ ] Per reading: input, cached and output tokens, TTS characters, cache hit rate, estimated dollars (LLM and TTS separately), voice vs captions-only, reading type
- [ ] Per reading: time to first audio, longest silent gap
- [ ] Exported as a cost_sample event and kept in a local debug log

Labels: `ios`, `analytics`, `cost`

### E10-07 · Debug override menu for variants (2 pts) · `AIT-105`

_As a tester, I want to force any variant so that I can review every combination._

Acceptance criteria:

- [ ] A hidden menu in debug and TestFlight builds to force a variant or individual packs
- [ ] Shows the active assignment and pack versions

Labels: `ios`, `tooling`

## E11 Monetization

Jira: `AIT-12`

**Goal:** Buy and spend Readings with StoreKit 2 and a local credit ledger. The subscription is parked until cost data is in.  
**Milestone:** M4 · **Docs:** [08-monetization.md](08-monetization.md)

### E11-01 · Products and the StoreKit configuration file (2 pts) · `AIT-106`

_As the team, we want products defined for local testing so that purchases work in the simulator and sandbox._

Acceptance criteria:

- [ ] Consumables: single reading, 5-pack, and a candidate captions-only reading
- [ ] Subscription product stubbed but hidden (parked, decision A5)
- [ ] Matching products in App Store Connect sandbox

Labels: `commerce`

### E11-02 · StoreGateway on StoreKit 2 (5 pts) · `AIT-107`

_As a buyer, I want purchases to just work so that I can get readings quickly._

Acceptance criteria:

- [ ] Product loading, purchase, Transaction.updates listener and verification
- [ ] Transactions finished only after the ledger grant is written
- [ ] Crash-between-purchase-and-grant recovery is tested
- [ ] Restore purchases

Labels: `ios`, `commerce`

### E11-03 · Append-only credit ledger with an iCloud KVS mirror and a Keychain checksum (5 pts) · `AIT-108`

_As a buyer, I want my balance to be correct and to survive a reinstall so that I never lose readings I paid for._

Acceptance criteria:

- [ ] Entries: grant.purchase, grant.free, reserve, commit and release, each with an idempotency key
- [ ] Balance derived from entries; mirrored to iCloud KVS; checksum in the Keychain
- [ ] Unit tests for idempotency and recovery

Labels: `ios`, `commerce`

### E11-04 · Integrate credit reserve, commit and release with the reading session (3 pts) · `AIT-109`

_As a querent, I want to be charged fairly so that I only pay for readings I actually got._

Acceptance criteria:

- [ ] Reserve on Begin; commit at the second card reveal (single-card spread: at synthesis); release on quit or failure before that
- [ ] Tests for every path

Labels: `ios`, `commerce`

### E11-05 · Variant-driven paywall with two layouts (5 pts) · `AIT-110`

_As the product owner, I want to test paywall designs so that we find the one that converts best._

Acceptance criteria:

- [ ] Two layouts selected by paywall_variant; painterly art
- [ ] Shown after the free reading's summary card and when beginning with no credits
- [ ] Clear pricing; restore purchases; Terms and Privacy links; no pressure tactics

Labels: `ios`, `commerce`, `ux`

### E11-06 · Free reading grant (1 pts) · `AIT-111`

_As a new user, I want a free first reading so that I can try the experience before paying._

Acceptance criteria:

- [ ] Number of free readings comes from the variant (default 1)
- [ ] Granted once per install, keyed by install id

Labels: `ios`, `commerce`

## E12 Safety, Hardening & POC Readout

Jira: `AIT-13`

**Goal:** A POC that is safe to show, robust under failure, and produces a credible readout including the cost per reading.  
**Milestone:** M5 · **Docs:** [09-security-safety-compliance.md](09-security-safety-compliance.md), [01-product-vision.md](01-product-vision.md)

### E12-01 · Crisis keyword pre-check and resource card (3 pts) · `AIT-112`

_As a user in distress, I want help shown immediately so that I get support even before the reader responds._

Acceptance criteria:

- [ ] An on-device keyword check on questions and answers
- [ ] Shows a localized crisis resource card and tells the director to step out of the theatrics
- [ ] Covered by the safety probe suite

Labels: `ios`, `safety`

### E12-02 · Report this reading (2 pts) · `AIT-113`

_As a user, I want to report a bad reading so that the team can fix problems with the AI._

Acceptance criteria:

- [ ] Action on the summary card and in the journal; captures the transcript with consent
- [ ] Report sent through a simple channel for the POC (e.g. email composer)

Labels: `ios`, `safety`

### E12-03 · Privacy manifest, privacy policy draft and App Privacy labels draft (3 pts) · `AIT-114`

_As the product owner, I want privacy paperwork ready so that the path to the App Store is clear._

Acceptance criteria:

- [ ] PrivacyInfo.xcprivacy with required-reason APIs; third-party SDK manifests included
- [ ] Privacy policy draft covering Anthropic, ElevenLabs, Firebase, reader memory and retention
- [ ] App Privacy label answers drafted

Labels: `privacy`, `compliance`

### E12-04 · Failure-mode drills (3 pts) · `AIT-115`

_As a querent, I want the reading to survive anything so that the show always goes on._

Acceptance criteria:

- [ ] Drills: network loss mid-stream, refusal, TTS outage, invalid-tool storm, app backgrounded, phone call
- [ ] Each recovers per planning doc 04 or exits gracefully with the credit released

Labels: `qa`

### E12-05 · Thermal and memory pass across a full Celtic Cross reading (3 pts) · `AIT-116`

_As a querent, I want long readings to stay smooth so that the phone doesn't heat up or stutter._

Acceptance criteria:

- [ ] No thermal throttling over a 10-minute reading on iPhone 13
- [ ] Memory under 350 MB during a reading

Labels: `ios`, `performance`

### E12-06 · Cost-per-reading report for the subscription decision (3 pts) · `AIT-117`

_As the product owner, I need cost statistics per reading so that I can decide the subscription allowance and prices (decision A5)._

Acceptance criteria:

- [ ] From telemetry: LLM and TTS cost distribution per reading type and persona, voice vs captions-only
- [ ] Effect of caching and canned lines
- [ ] Recommended price points and subscription allowance options with margins after Apple's commission

Labels: `product`, `cost`

### E12-07 · Internal TestFlight playtest (5 pts) · `AIT-118`

_As the product owner, I want real people to try it so that we know whether the experience delights._

Acceptance criteria:

- [ ] 10+ testers, a test script and a survey (delight score, persona identification, would-share)
- [ ] Session recordings collected with consent

Labels: `product`, `qa`

### E12-08 · POC readout and go/no-go (3 pts) · `AIT-119`

_As the product owner, I want a clear readout so that I can decide on the production investment._

Acceptance criteria:

- [ ] Metrics vs success criteria (planning doc 01), cost per reading, latency distribution, persona findings
- [ ] Go/no-go recommendation and production plan (key proxy, RevenueCat, launch)

Labels: `product`

## C1 Art: Direction, Tarot Deck & Characters

Jira: `AIT-14`

**Goal:** Painterly 2D art for the POC: the 78-card deck, three reader characters, the parlour, effects and UI. Starts in week 1 because it has the longest lead time.  
**Milestone:** M3 · **Docs:** [05-stage-animation-and-effects.md](05-stage-animation-and-effects.md), [03-tarot-domain-and-reading-engine.md](03-tarot-domain-and-reading-engine.md)

### C1-01 · Art direction and painterly style guide (5 pts) · `AIT-120`

_As the art team, we want one style guide so that the deck, characters and parlour feel like one world._

Acceptance criteria:

- [ ] Painterly 2D direction with mood boards, palette, brushwork, lighting rules and typography
- [ ] Style frames: one card, one character bust, one parlour frame
- [ ] Product owner sign-off

Labels: `creative`, `art`

### C1-02 · POC art and audio asset list (production tracker) (3 pts) · `AIT-121`

_As the product owner, I want the complete list of art and audio needed for the POC so that I can commission, track and budget it._

**A. Tarot deck (painterly, original)**

- Card spec: 1440 x 2480 px (tarot ratio about 0.58), illustration separate from the frame, layered source (PSD or Procreate) plus PNG exports. The same art is used for reversed cards (rotated in-app).
- Major Arcana (22): 0 The Fool, I The Magician, II The High Priestess, III The Empress, IV The Emperor, V The Hierophant, VI The Lovers, VII The Chariot, VIII Strength, IX The Hermit, X Wheel of Fortune, XI Justice, XII The Hanged Man, XIII Death, XIV Temperance, XV The Devil, XVI The Tower, XVII The Star, XVIII The Moon, XIX The Sun, XX Judgement, XXI The World
- Wands (14): Ace, Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten, Page, Knight, Queen, King
- Cups (14): Ace, Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten, Page, Knight, Queen, King
- Swords (14): Ace, Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten, Page, Knight, Queen, King
- Pentacles (14): Ace, Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten, Page, Knight, Queen, King
- Card frame template + title cartouche + Roman numerals 0-XXI + 4 suit icons (vector)
- Card backs x2 (primary + alternate for A/B testing)
- Effect masks (alpha) for the 8 signature cards: The Tower (lightning path), Death (veil), The Sun (rays), The Star (stars), The Moon (fog), The Lovers (heart glow), Wheel of Fortune (wheel), The Devil (chains)
- Later (post-POC): Deck B, a second painterly deck for theme A/B tests (another 78 cards + backs)

**B. Reader characters (Rive), one each for Elsbeth, Derek and Rebecca**

- Character design sheet: front/three-quarter bust to waist, hands visible over the table, color keys, lighting keys for the 6 moods
- Rive file per character implementing the input contract: expression (number), gesture triggers, gaze_x/gaze_y, mouth_open, blink, breath, idle_variant, mood_light
- Elsbeth expressions (8): neutral, delighted, mischievous, surprised, concerned, laughing, knowing_smile, solemn
- Derek expressions (8): neutral, solemn, intrigued, concerned, knowing_smile, stern, warm, contemplative
- Rebecca expressions (8): neutral, smoulder, knowing_smile, intrigued, amused, concerned, delighted, solemn
- Gestures per character (5): wave_hands over the cards, lean_in, trace_card (point or touch a card), close_eyes (commune), react (persona-specific: Elsbeth laugh, Derek slow nod, Rebecca playful shrug)
- Idle set per character: 3 idle variants + 2 persona fidgets (e.g. Elsbeth adjusts her spectacles, Derek turns a ring, Rebecca toys with a necklace)
- Rim light and shadow layers driven by mood_light

**C. Parlour theme (one theme for the POC)**

- Backdrop painting (portrait, 1290 x 2796 px minimum) split into 3 parallax layers: back wall, shelves and props, curtains and foreground
- Mood tint keys for 6 moods (calm, mysterious, tense, joyful, romantic, ominous) as MeshGradient color sets
- Table: tileable cloth texture (2048 px), table edge, candle light-pool overlays
- Props: 3 candles with animated flames (Rive or sprite sheet), the deck stack, incense burner, small crystal
- Ambient particle sprites: dust motes, smoke wisps, embers

**D. Effect textures and sprites**

- Smoke puffs (4), sparks and stars (4), rose petals (4), confetti (6, for Elsbeth), fog layer, lightning bolts (3), god-ray texture, veil fabric, crack overlay (Tower), chain overlay (Devil), noise textures for dissolve and burn (2), link thread texture, glow falloff
- Motion studies: 6 reveal styles (standard, dramatic, ominous, radiant, mystic, playful) and 8 signature card moments

**E. UI and diegetic interface**

- Velvet shuffle cloth, fanned-deck arc, cut marker, breathe/focus candle, parchment question card, choice tokens (3 styles), yes/no tokens
- Spread choice banner, summary card frame (shareable size 1080 x 1920 too), journal background and entry card, follow-up budget indicator
- Onboarding illustrations: 3 meet-the-reader portraits + consent screen art
- Paywall art for 2 layouts, product badges (single, 5-pack, captions-only)
- Icon set: captions, mute or voice, haptics, memory, settings, leave, journal, replay (vector, matched to the painterly style)

**F. Brand (working title)**

- Wordmark/logo, app icon (default, dark, tinted), splash art, TestFlight screenshot frames
- Licensed fonts: one display face and one body face cleared for app embedding

**G. Audio (owned by epic C2)**

- Voices: 3 designed voices (Elsbeth, Derek with a deep male voice, Rebecca) with 5 style settings each
- Canned lines: about 30 per persona (openings, fillers, ritual prompts, refusal and error outs, closings)
- Music and ambience: loopable stems for 6 moods + a room-tone bed; 48 kHz WAV masters + AAC exports
- SFX: card deal thwip, card flip, deck shuffle (3), deck cut, card slide, chime, swell, low rumble, thunder, shimmer, pop, heartbeat, chain rattle, wheel ratchet, petal whoosh, veil whoosh, candle gutter, UI taps (3), purchase success
- Reveal stingers: one for each of the 6 reveal styles

**H. Haptics (owned by epic C2)**

- AHAP files: deal, shuffle texture, flip, each reveal style (6), signature cards (8), purchase success

Acceptance criteria:

- [ ] Every asset below has an owner, a status and a due milestone in the tracker
- [ ] Delivery formats and specs agreed with engineering
- [ ] Placeholders exist for every asset so engineering is never blocked

Labels: `creative`, `art`, `assets`

### C1-03 · Tarot deck: 22 Major Arcana illustrations (13 pts) · `AIT-122`

_As a querent, I want gorgeous Major Arcana cards so that the most powerful moments of a reading look unforgettable._

Acceptance criteria:

- [ ] 22 painterly illustrations (0 The Fool to XXI The World) to the card spec in C1-02
- [ ] Effect masks for the 8 signature cards
- [ ] Delivered as layered sources plus exports; reviewed by someone who knows tarot symbolism

Labels: `creative`, `art`, `deck`

### C1-04 · Tarot deck: Suit of Wands (14 cards) (8 pts) · `AIT-123`

_As a querent, I want every Wands card illustrated in the deck's style so that the whole deck feels complete._

Acceptance criteria:

- [ ] Ace to Ten, Page, Knight, Queen and King, to the card spec in C1-02

Labels: `creative`, `art`, `deck`

### C1-05 · Tarot deck: Suit of Cups (14 cards) (8 pts) · `AIT-124`

_As a querent, I want every Cups card illustrated in the deck's style so that the whole deck feels complete._

Acceptance criteria:

- [ ] Ace to Ten, Page, Knight, Queen and King, to the card spec in C1-02

Labels: `creative`, `art`, `deck`

### C1-06 · Tarot deck: Suit of Swords (14 cards) (8 pts) · `AIT-125`

_As a querent, I want every Swords card illustrated in the deck's style so that the whole deck feels complete._

Acceptance criteria:

- [ ] Ace to Ten, Page, Knight, Queen and King, to the card spec in C1-02

Labels: `creative`, `art`, `deck`

### C1-07 · Tarot deck: Suit of Pentacles (14 cards) (8 pts) · `AIT-126`

_As a querent, I want every Pentacles card illustrated in the deck's style so that the whole deck feels complete._

Acceptance criteria:

- [ ] Ace to Ten, Page, Knight, Queen and King, to the card spec in C1-02

Labels: `creative`, `art`, `deck`

### C1-08 · Card frame, card backs, suit icons and numerals (3 pts) · `AIT-127`

_As a querent, I want a beautiful card frame and back so that every card, face up or down, looks premium._

Acceptance criteria:

- [ ] A frame template separate from the illustration (so it can be themed), title cartouche, Roman numerals, 4 suit icons
- [ ] Two card backs (primary + alternate for A/B testing)

Labels: `creative`, `art`, `deck`

### C1-09 · Reader character: Elsbeth (humorous). Design and Rive rig. (8 pts) · `AIT-128`

_As a querent, I want Elsbeth to look as funny and warm as she sounds so that her personality comes through._

Acceptance criteria:

- [ ] Character design approved; Rive file implementing the input contract
- [ ] 8 expressions, 5 gestures, gaze, mouth, blink, breath, 3 idle variants and persona fidgets as listed in C1-02
- [ ] Passes the E6-01 contract test

Labels: `creative`, `art`, `character`

### C1-10 · Reader character: Derek (serious). Design and Rive rig. (8 pts) · `AIT-129`

_As a querent, I want Derek to look grave and wise so that his readings feel weighty._

Acceptance criteria:

- [ ] Character design approved; Rive file implementing the input contract
- [ ] 8 expressions, 5 gestures, gaze, mouth, blink, breath, 3 idle variants and persona fidgets as listed in C1-02
- [ ] Passes the E6-01 contract test

Labels: `creative`, `art`, `character`

### C1-11 · Reader character: Rebecca (sultry). Design and Rive rig. (8 pts) · `AIT-130`

_As a querent, I want Rebecca to look alluring and playful (tasteful, PG-13) so that her readings feel intimate._

Acceptance criteria:

- [ ] Character design approved; Rive file implementing the input contract
- [ ] 8 expressions, 5 gestures, gaze, mouth, blink, breath, 3 idle variants and persona fidgets as listed in C1-02
- [ ] Passes the E6-01 contract test

Labels: `creative`, `art`, `character`

### C1-12 · Parlour theme: backdrop, table, candles and props (5 pts) · `AIT-131`

_As a querent, I want a rich, candle-lit parlour so that I feel transported when I open the app._

Acceptance criteria:

- [ ] Painted backdrop with parallax layers, mood tint keys for 6 moods, tileable table cloth, animated candles, props, as listed in C1-02

Labels: `creative`, `art`

### C1-13 · Effect textures and motion studies (5 pts) · `AIT-132`

_As the stage team, we want painterly effect sprites and motion studies so that effects match the art style._

Acceptance criteria:

- [ ] All effect textures and sprites listed in C1-02
- [ ] Motion studies (video or animated mockups) for the 6 reveal styles and 8 signature card moments

Labels: `creative`, `art`, `vfx`

### C1-14 · UI kit: diegetic ritual UI, summary card, journal, paywall and onboarding art (5 pts) · `AIT-133`

_As a querent, I want every screen to feel part of the parlour so that nothing breaks the spell._

Acceptance criteria:

- [ ] All UI assets listed in C1-02, delivered at @2x and @3x or as vectors

Labels: `creative`, `art`, `ui`

### C1-15 · Working-title brand: logo, app icon and splash (3 pts) · `AIT-134`

_As the product owner, I want a working-title brand so that TestFlight builds look like a real product._

Acceptance criteria:

- [ ] Wordmark/logo, app icon (default, dark and tinted variants), splash art
- [ ] Delivered as a brand pack

Labels: `creative`, `art`, `brand`

## C2 Sound & Voice Production

Jira: `AIT-15`

**Goal:** The voices, music, ambience, SFX and haptics that make the parlour feel real.  
**Milestone:** M3 · **Docs:** [06-voice-and-audio.md](06-voice-and-audio.md)

### C2-01 · Voice design for Elsbeth, Derek and Rebecca (3 pts) · `AIT-135`

_As a querent, I want each reader's voice to match their character so that I'd know who's speaking with my eyes closed._

Acceptance criteria:

- [ ] A voice designed or chosen in ElevenLabs for each persona (Derek: deep male)
- [ ] Style settings for whisper, dramatic, playful, solemn and excited per voice
- [ ] Blind listening test: testers match voices to characters

Labels: `creative`, `audio`, `voice`

### C2-02 · Ambience and music stems for 6 moods (5 pts) · `AIT-136`

_As a querent, I want music that shifts with the mood so that the reading's emotional arc is felt._

Acceptance criteria:

- [ ] Loopable stems for calm, mysterious, tense, joyful, romantic and ominous, plus a room-tone bed, to the spec in C1-02

Labels: `creative`, `audio`, `music`

### C2-03 · SFX set and reveal stingers (5 pts) · `AIT-137`

_As a querent, I want every deal, flip and reveal to sound satisfying so that the table feels physical._

Acceptance criteria:

- [ ] Every SFX and stinger listed in C1-02, mixed to a common loudness target

Labels: `creative`, `audio`, `sfx`

### C2-04 · Haptic patterns (AHAP) (2 pts) · `AIT-138`

_As a querent, I want haptics designed with the sound so that reveals feel physical._

Acceptance criteria:

- [ ] AHAP files for each reveal style, the signature cards and the deal/shuffle feel, listed in C1-02

Labels: `creative`, `haptics`

### C2-05 · Render and review canned lines for all three personas (2 pts) · `AIT-139`

_As a querent, I want instant, polished greetings and fillers so that I never wait in silence._

Acceptance criteria:

- [ ] All canned lines from E8-06 rendered via the E7-07 script
- [ ] Each line reviewed; bad takes re-rendered

Labels: `creative`, `audio`, `voice`
