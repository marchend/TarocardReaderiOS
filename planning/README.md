# Planning: AI Tarot Reader (iOS)

Architecture and the roadmap to a working POC for an iOS app where an AI-driven psychic performs tarot readings: a voiced, animated character who deals and interprets cards on a theatrical stage.

## How to read this folder

| Doc | What's inside |
|-----|---------------|
| [01 — Product Vision & POC Scope](01-product-vision.md) | Pillars, user journeys, what's in and out of the POC, success criteria |
| [02 — Architecture Overview](02-architecture-overview.md) | Principles, system context, layers, modules, tech stack, path to production |
| [03 — Tarot Domain & Reading Engine](03-tarot-domain-and-reading-engine.md) | Data-driven decks, spreads, rules, interpretations; randomness and rituals; significance; session state machine |
| [04 — AI Reader Director Protocol](04-ai-reader-director-protocol.md) | **The core:** how the LLM drives the show through tools + Stage Direction Markup; prompt layers; loop; API config; latency; cost; evals |
| [05 — Stage, Animation & Effects](05-stage-animation-and-effects.md) | Stage layout, compositor, Performance Timeline, card choreography, reveal styles, signature cards, Rive avatar |
| [06 — Voice & Audio](06-voice-and-audio.md) | TTS provider abstraction, streaming + timestamp sync, canned lines, audio mix, TTS cost |
| [07 — Experimentation & Variants](07-experimentation-and-variants.md) | Experience Variants composing packs, assignment, what can be tested where (including app names), analytics |
| [08 — Monetization](08-monetization.md) | The Readings currency, products, credit ledger, StoreKit 2, no-backend trade-offs |
| [09 — Security, Safety & Compliance](09-security-safety-compliance.md) | The API key caveat, threat model, wellbeing rules, privacy, App Store risks |
| [10 — Roadmap & Epics](10-roadmap-and-epics.md) | Milestones M1–M5, epic dependency graph, indicative timeline, epic details, post-POC epics |
| [11 — Decisions](11-decisions-and-open-questions.md) | ADR-lite decision log, product-owner answers, risks |
| [12 — Backlog](12-backlog.md) | Every epic and story as filed in Jira, including the art asset list |

All diagrams are Mermaid, embedded in the Markdown. GitHub renders them inline.

## The architecture in one picture

```mermaid
flowchart LR
    subgraph Device[iPhone app: no backend for the POC]
        Session[Reading Session<br/>state machine] --> Director
        Engine[Reading Engine<br/>cards · rules · RNG] <--> Director
        Packs[(Packs<br/>persona · theme · deck ·<br/>reading type · tradition)] --> Director
        Director[Performance Director<br/>tools + markup parser] --> Timeline[Performance Timeline<br/>clocked by the voice]
        Timeline --> Stage[Stage<br/>Rive reader · cards · FX ·<br/>lighting · sound · haptics]
        Variants[Variant Resolver] --> Packs
    end
    Director <-- "tool use, streaming" --> Claude[(Anthropic API<br/>Claude)]
    Timeline <-- "text to audio + timestamps" --> TTS[(TTS provider)]
    Variants <-- "assignment" --> Firebase[(Remote Config<br/>+ Analytics)]
    Session <--> StoreKit[(StoreKit 2)]
```

## The key ideas

1. **The LLM is a performer, the client is the stage manager.** Claude speaks and directs through a `perform` tool whose script carries inline stage directions (`<reveal position='present' style='dramatic'/>`, `<fx name='lightning'/>`, `<reader expression='knowing_smile'/>`). Flow tools (`select_spread`, `draw_card`, `request_ritual`, `ask_querent`, `end_reading`) hand control back to the device.
2. **The device owns truth.** Cards are drawn with a CSPRNG shaped by the user's own shuffle and cut gestures. The LLM reacts to cards; it never chooses them. Spread rules are validated on every tool call.
3. **One timeline, clocked by the voice.** TTS character timestamps make the lightning strike *on* the word "Tower".
4. **Deterministic floor, LLM ceiling.** Significant cards always get a special reveal. The LLM can only make it bigger.
5. **Everything is a pack, variants compose packs.** Personas (humorous / serious / sultry), themes, voices, decks, reading types, interpretations, model settings and paywalls are data, which is what makes A/B testing and new reading types cheap.
6. **The show must go on.** Canned lines, idle animation, rituals that hide latency, and graceful fallbacks mean the user never stares at a spinner.

## Path to POC

**M1 Talking Deck** (LLM runs a reading in text) → **M2 First Performance** (voice + timeline + basic stage) → **M3 The Show** (final-quality avatar, effects, 3 personas) → **M4 The Business** (variants, analytics, StoreKit) → **M5 POC Readout** (playtest, cost per reading, go/no-go).

> ⚠️ The POC embeds API keys in the app for speed. That is acceptable only for internal TestFlight. A thin serverless key proxy is a **hard requirement** before any public release (see [09](09-security-safety-compliance.md)).
