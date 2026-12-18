# 11 — Decisions Log

## Architecture decisions (ADR-lite)

| # | Decision | Alternatives considered | Rationale | Revisit when |
|---|----------|------------------------|-----------|--------------|
| D1 | **Device-only POC** with embedded API keys (internal TestFlight only) | Serverless proxy from day one | Fastest path to proving the experience. The client is built proxy-ready (configurable base URL and auth). | Before any external distribution (P1) |
| D2 | **Narration goes inside a `perform` tool** with inline Stage Direction Markup | (a) Plain assistant text + effect tool calls; (b) a structured JSON beats array | On current Claude models, text written between tool calls comes back as thinking blocks, so it isn't a reliable channel. Tool inputs are verbatim, streamable (`eager_input_streaming`) and give word-level cue timing. | If the API adds a first-class mid-turn user-visible text channel that streams |
| D3 | **Client owns randomness and rules.** The LLM never picks cards. | The LLM "draws" cards | Authenticity, fairness, replayability, and no hallucinated cards | Never |
| D4 | **One Performance Timeline clocked by voice alignment** | Fire cues on arrival; separate animation and voice queues | Choreography quality. Captions-only mode uses the same path. | — |
| D5 | **Deterministic floor + LLM ceiling** for special cards | LLM-only effect choice | The show must work even when the LLM under-directs | — |
| D6 | **Rive** for the reader character | Video loops, RealityKit 3D, Live2D | Runtime state machine inputs map directly to cues. Small and performant. Designer-owned. | If the art direction needs full 3D |
| D7 | **Everything is a pack; variants compose packs** | Hard-coded personas/themes with flags | A/B testing without builds; new reading types as data | — |
| D8 | **SDM vocabulary generated from one registry** | A hand-maintained prompt list | The prompt and the parser can never drift apart | — |
| D9 | **Default model `claude-opus-5-5`, effort `low`**, model treated as an experiment variable | Start on a smaller model | Start with the highest quality for the performance, then use the eval harness to see whether cheaper configurations hold quality. The cost trade-off is a product decision backed by data. | After E8 model comparison report |
| D10 | **ElevenLabs** as the POC TTS behind `VoiceProvider` | OpenAI TTS, Cartesia, Hume, Apple-only | Expressive character voices, streaming and timestamps. A spike in E7 compares alternatives. | After the E7 spike / cost data |
| D11 | **Firebase** Remote Config + A/B Testing + Analytics | Statsig, PostHog, LaunchDarkly | Free, managed, one SDK for config, experiments and analytics | If experiment rigor or pricing needs change |
| D12 | **StoreKit 2 direct** for the POC, RevenueCat for production | RevenueCat from day one | No external dependency in the POC sandbox. The `StoreGateway` protocol makes the swap cheap. | P2 |
| D13 | **Unified "Readings" credit currency** | Separate entitlements per product type | One ledger serves single readings, packs and subscriptions. Simple experiments. | — |

## Product-owner decisions (answered 2026-12-18)

| # | Question | Answer | What changed in the plan |
|---|----------|--------|--------------------------|
| A1 | Working title / brand for the POC? | Start with a working-title brand | One brand pack. Name variants are tested later (see [07](07-experimentation-and-variants.md)). |
| A2 | Art direction? | **Painterly 2D** | Rive characters, and a commissioned painterly 78-card deck. Public-domain scans are placeholders only. |
| A3 | Which three personas? | **Elsbeth** (humorous), **Derek** (deep male voice, serious), **Rebecca** (sultry) | Persona packs, voices, characters and canned lines for all three |
| A4 | When does a reading count as spent? | **After the second card is revealed** | Credit commit point moved (single-card spread: when the synthesis is delivered). See [08](08-monetization.md). |
| A5 | Subscription allowance and perks? | **Parked.** Cost-per-reading stats come first. | The subscription is out of the POC store setup. Cost telemetry and the cost report are higher priority. |
| A6 | Minimum iOS / oldest device? | Animations must stand out; polish matters most | Interpreted as **polish over reach**: iOS 18+, tuned for iPhone 13 and newer, 120 fps on ProMotion. Change this if a wider device range is needed. |
| A7 | Sultry persona at launch? | **Yes, in the POC and at launch.** The app isn't aimed at children. | Adult age rating. No persona gating. |
| A8 | Captions-only cheaper tier? | **Should be considered** | Captions-only mode built in the POC. Cost difference measured. A candidate product in [08](08-monetization.md). |
| A9 | Reader memory in the POC? | **Yes.** A local database tracks readings. | Reading history database + memory digest in the POC (see [04](04-ai-reader-director-protocol.md)). |
| A10 | Can the reader pick a spread for a question? | **Yes** | Three reading types in the POC (Single Card, Three-Card, Celtic Cross) + the `select_spread` tool |

## Key risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| The performance feels "chatbot-y" instead of magical | Medium | High | Stage Playground iteration, creative investment (C1), persona evals, early playtests at M2 |
| Latency gaps break immersion | Medium | High | Canned lines, rituals masking requests, pipelining, gap metric with filler |
| Unit cost (LLM + TTS) too high for the price points | Medium | High | Measure in the POC; length budgets; caching; model/voice tier experiments |
| App Store rejection (4.3 saturated category, AI content, age rating) | Medium | High | A unique performed experience, safety features, honest age rating, a strong review package |
| LLM produces unsafe or off-brand content | Low–Medium | High | Core Contract, eval probes, refusal handling, cue whitelist, report button |
| Creative asset production is slow (characters, deck, sound) | High | Medium | Start C1 in week 1; placeholders keep engineering unblocked |
| Embedded key leaks | Medium (if the build leaks) | Medium | Spend limits, internal-only distribution, key rotation |
