# 01 — Product Vision & POC Scope

## The one-liner

A tarot reading performed by an AI psychic: a character with a voice, a face and a stage. The cards are dealt, flipped and interpreted live in a way that feels theatrical, personal and a little bit magical.

## Product pillars

These pillars decide design trade-offs. When two options conflict, the higher pillar wins.

| # | Pillar | What it means in practice |
|---|--------|---------------------------|
| 1 | **The Reader is the star** | The reader character takes most of the screen and all of the attention. Cards, effects and UI support the reader's performance. Nothing should feel like a chatbot. |
| 2 | **Show, don't just tell** | Every reading beat is spoken *and* performed: expressions, gestures, lighting, card effects, sound and haptics. The LLM directs all of this through tools (see [04](04-ai-reader-director-protocol.md)). |
| 3 | **Authentic ritual** | Cards are drawn with real randomness on the device. The LLM never picks the cards; it only reacts to them. Shuffling, cutting and choosing are physical gestures done by the user. |
| 4 | **The show must go on** | The client never waits on the LLM to keep the stage alive. Idle animation, ambience, canned lines and deterministic fallback effects cover any gap or failure. |
| 5 | **Built to experiment** | Name, look, persona, voice, deck art, reading types, model settings and paywall are all data. Any of them can be A/B tested without a new build (see [07](07-experimentation-and-variants.md)). |

## Who it's for

- **Curious dabblers** want something fun and shareable, and like the humorous persona.
- **Regular tarot users** want depth, correct spreads and accurate meanings, and like the serious persona.
- **Entertainment seekers** want an evening experience they can lean back into, and like the sultry or dramatic persona.

## Core user journeys

1. **First-time reading (free)**: onboarding, meet the reader, choose a general reading or ask a question, shuffle ritual, deal, performed interpretation, summary card, paywall offer.
2. **Question reading**: "Will I get the job?" The reader asks a clarifying question, then picks the right spread from the reading catalog.
3. **Follow-up**: after the reading the user asks 1–N follow-up questions. The reader may draw a clarifier card if the reading's rules allow it.
4. **Return visit**: the journal of past readings. The reader remembers the user's name and past themes (post-POC).
5. **Purchase**: buy a pack of readings or subscribe. Readings are deducted from one balance.

## Reading flow (user-visible)

```mermaid
flowchart LR
    A[Enter the parlour] --> B{General reading<br/>or a question?}
    B -->|General| D[Reader sets the scene]
    B -->|Question| C[Reader clarifies<br/>the question]
    C --> D
    D --> E[Shuffle and cut<br/>ritual gestures]
    E --> F[Cards dealt<br/>face down]
    F --> G[Reveal and interpret<br/>card by card]
    G --> H[Synthesis:<br/>the story of the spread]
    H --> I[Follow-up questions]
    I --> J[Reading summary card<br/>saved to journal]
```

## POC scope

The POC exists to prove three things:

1. **The performance works.** An LLM can drive a convincing, well-timed audiovisual performance through tools, and it feels magical.
2. **The architecture flexes.** Persona, theme, voice and reading type are swappable data, and an experiment can choose between them.
3. **The unit economics are understood.** We measure LLM and TTS cost per reading and the latency at each step.

### In scope for POC

| Area | POC deliverable |
|------|-----------------|
| Reading types | **Three** reading types, all defined as data: *Single Card Clarity*, *Three-Card Past / Present / Future* and *Celtic Cross*. For a question reading, the reader picks the spread that suits the question (`select_spread` tool). |
| Interpretation | One interpretation pack (Rider-Waite-Smith tradition, upright and reversed meanings for all 78 cards). |
| Personas | **Three** personas: **Elsbeth** (humorous), **Derek** (deep-voiced, serious) and **Rebecca** (sultry). |
| Reader memory | A local database of past readings. The reader recalls the querent's past cards and themes in new readings. |
| Stage | Painterly 2D reader avatar with idle loop, about 8 expressions, about 5 gestures and amplitude lip-sync. One themed table. |
| Cards | Deal, flip and reveal choreography. About 6 reveal styles and about 12 effects. Significance-driven "floor" animations. |
| Voice | One TTS provider, one voice per persona, synced to effects through timestamps. On-device fallback voice. |
| Captions-only mode | Voice off, driven by the same timeline. Measured as a possible cheaper tier. |
| Experiments | Variant manifest, local override menu, remote assignment of variants, analytics events tagged with the variant. |
| Monetization | StoreKit 2 in sandbox: single reading and pack of 5. A local credit ledger. The subscription is parked until cost-per-reading data is in. |
| Tooling | A Stage Playground debug screen, a reading record-and-replay feature, and a prompt eval harness. |
| Distribution | Internal TestFlight only. The Anthropic key is embedded, which is acceptable **only** for the POC (see [09](09-security-safety-compliance.md)). |

### Out of scope for POC (planned post-POC)

- Additional spreads (Relationship, Yes/No, Horseshoe) and interpretation schools (Marseille, Thoth-style)
- A secure key proxy and server-verified entitlements, both required before App Store submission
- Voice input (speaking the question)
- Remote asset delivery (downloading new personas or decks without an app update)
- Sharing, social and referral features
- Localization

## POC success criteria

| Metric | Target |
|--------|--------|
| Time from "Begin" to the first reader voice | < 1.0 s (canned opening), < 3.0 s to the first LLM-generated line |
| Cue validity (stage directions the client could parse and execute) | ≥ 98% |
| Readings completed end-to-end without a fallback or error in the eval suite | ≥ 95% |
| Persona distinctiveness (blind playtesters correctly identify the persona) | ≥ 80% |
| Playtest delight score ("I'd show this to a friend") | ≥ 4 / 5 average across 10+ testers |
| Cost per reading | Measured and documented. This becomes the input for price-point decisions. |
