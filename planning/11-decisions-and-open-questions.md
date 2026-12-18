# 11 — Decisions Log & Open Questions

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

## Open questions (need product-owner input)

| # | Question | Why it matters | Default if undecided |
|---|----------|----------------|----------------------|
| Q1 | Working title/brand(s) for the POC? | Brand pack + TestFlight name | A neutral codename brand + 2 in-app brand variants | [A1] working title brand to start
| Q2 | Art direction: illustrated 2D (painterly, anime, gothic) or stylized 3D? | Drives C1 cost and the avatar tech (D6) | Painterly 2D in Rive | [A2] - painterly 2D
| Q3 | Which three personas exactly (names, backstories, voices)? | E8 + C1 lead time | Humorous "Auntie" type, serious "Sage", sultry "Madame" | [A3] "Elsbeth" - humorous | "Derek" - deep male, serious " | "Rebecca" - sultry
| Q4 | Does a reading count as spent if the user quits after the first reveal? | Revenue vs. goodwill | Spent after the first reveal |  [A4] Reading counts after second card reveal
| Q5 | Subscription allowance (e.g. 30/month) and perks? | Cost exposure | 30 readings/month, plus a premium persona | [A5] I need stats on cost to run a reading, park this decision right now
| Q6 | Minimum iOS version and oldest supported device? | Animation budget, audience size | iOS 18+, iPhone 12+ | [A6] animations needs to stand out - the app needs to have polish
| Q7 | Sultry persona: available at launch, or a separate listing/age gate? | Age rating, App Review risk | POC: included. Launch: decide after the age-rating review. | [A7] sultry in POC/launch - app not geared to children
| Q8 | Captions-only (no voice) as a cheaper tier? | TTS cost lever | Not in the POC. Measure costs first. | [A8] Cheaper, captions only option should be considered
| Q9 | Does the reader remember past readings in the POC? | Scope | No (post-POC P6) | [A9] Yes, have a local db that tracks readings
| Q10 | Should the reader be allowed to pick a different spread for a question? | Needs more than one reading type | Post-POC (P3) | [A10 yes]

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
