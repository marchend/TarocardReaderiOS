# 02 — Architecture Overview

## Architectural principles

1. **Mobile-only, no self-hosted backend for the POC.** The app calls the Anthropic API, the TTS provider and managed SaaS (remote config and analytics) directly.
2. **Everything is a pack.** Personas, themes, voices, decks, interpretations, reading types and brands are versioned data packs (JSON + assets). Code implements *capabilities*; packs choose and configure them. This is what makes A/B testing and "different readings / rules / interpretations" cheap.
3. **The LLM performs; the client enforces.** The LLM decides *what to say and how to perform it*. The client owns *truth*: card randomness, spread rules, credit balance and safety rails. Every LLM tool call is validated against the active reading rules.
4. **One timeline drives the stage.** Voice, text, card animations, effects, reader expressions, sound and haptics are all events on one **Performance Timeline**, clocked by the voice audio. This one design decision is what makes it feel choreographed instead of chaotic.
5. **Deterministic floor, LLM ceiling.** Significant cards *always* get a baseline special reveal, chosen by rules. The LLM can escalate and personalise it but is never required for the show to work.
6. **Provider protocols everywhere.** `ReaderBrain` (LLM), `VoiceProvider` (TTS), `ConfigProvider`, `AnalyticsSink` and `StoreGateway` are protocols. The POC implementations can be swapped for production ones (a key proxy, another TTS vendor, RevenueCat) without touching features.
7. **Record everything, replay anything.** A reading is a stream of events. Recording it lets designers iterate on visuals without paying for LLM or TTS calls, and lets QA reproduce bugs.

## System context

```mermaid
flowchart TB
    user([Querent<br/>iPhone user])

    subgraph device[iPhone]
        app[Tarot Reader iOS App<br/>SwiftUI + Metal + Rive]
        kc[(Keychain /<br/>SwiftData)]
        app --- kc
    end

    anthropic[Anthropic Messages API<br/>Claude: reader brain]
    tts[TTS Provider<br/>e.g. ElevenLabs streaming]
    fb[Firebase<br/>Remote Config · A/B Testing · Analytics]
    appstore[App Store<br/>StoreKit 2]
    icloud[iCloud KVS<br/>credit balance backup]

    user <--> app
    app -- "HTTPS + SSE<br/>tools, streaming" --> anthropic
    app -- "WebSocket / HTTPS<br/>text to audio + timestamps" --> tts
    app -- "variant assignment<br/>events" --> fb
    app -- "purchases<br/>entitlements" --> appstore
    app -- "ledger mirror" --> icloud
```

All arrows start at the device. There is no server we operate.

## Inside the app: logical layers

```mermaid
flowchart TB
    subgraph UI[Presentation]
        parlour[Parlour Screen<br/>reader + table + captions]
        intake[Intake & Question UI]
        journal[Journal / History]
        paywall[Paywall]
        playground[Stage Playground<br/>debug builds]
    end

    subgraph ORCH[Orchestration]
        session[Reading Session<br/>state machine]
        director[Performance Director<br/>LLM loop + tool router]
        timeline[Performance Timeline<br/>clocked event scheduler]
    end

    subgraph DOMAIN[Domain]
        rules[Reading Engine<br/>spreads · rules · RNG · significance]
        persona[Persona & Prompt Composer]
        registry[Stage Direction Registry<br/>effects · expressions · gestures]
        commerce[Credits & Entitlements]
        variant[Variant Resolver]
    end

    subgraph RENDER[Stage Rendering]
        stage[Stage Compositor<br/>SwiftUI + Metal shaders]
        cards[Card Table & Card Views]
        fx[Effects Layer<br/>particles · shaders · light]
        avatar[Reader Avatar<br/>Rive state machine]
        audio[Audio Mixer<br/>voice · music · SFX · ducking]
        haptics[Core Haptics]
    end

    subgraph INFRA[Providers / Infrastructure]
        brain[ReaderBrain<br/>Anthropic client]
        voice[VoiceProvider<br/>TTS client + cache]
        config[ConfigProvider<br/>Remote Config]
        analytics[AnalyticsSink]
        store[StoreGateway<br/>StoreKit 2]
        packs[Pack Store<br/>bundled JSON + assets]
        persist[Persistence<br/>SwiftData]
    end

    parlour --> session
    intake --> session
    paywall --> commerce
    session --> director
    session --> rules
    director --> brain
    director --> persona
    director --> registry
    director --> rules
    director --> timeline
    timeline --> voice
    timeline --> stage
    stage --> cards & fx & avatar
    timeline --> audio
    timeline --> haptics
    persona --> packs
    variant --> config
    variant --> packs
    commerce --> store
    commerce --> persist
    session --> persist
    session --> analytics
```

## Module / package structure

A single Xcode app target composed of local Swift packages. Each package has one job and is unit-testable in isolation.

```mermaid
flowchart LR
    App[App<br/>composition root]

    Parlour[ParlourFeature]
    Journal[JournalFeature]
    Paywall[PaywallFeature]

    Director[DirectorKit<br/>loop · tools · markup parser · timeline]
    Stage[StageKit<br/>cards · effects · avatar · audio · haptics]
    Voice[VoiceKit<br/>TTS providers · alignment · cache]
    Brain[BrainKit<br/>Anthropic transport · SSE]
    Tarot[TarotDomain<br/>deck · spreads · rules · RNG]
    Packs[PackKit<br/>schemas · loading · validation]
    Variant[VariantKit<br/>experiments · theming tokens]
    Commerce[CommerceKit<br/>StoreKit 2 · ledger]
    Telemetry[TelemetryKit<br/>analytics · cost and latency metrics]
    Core[CoreKit<br/>logging · persistence · utilities]

    App --> Parlour & Journal & Paywall
    Parlour --> Director & Stage
    Paywall --> Commerce & Variant
    Journal --> Tarot & Core
    Director --> Brain & Voice & Tarot & Packs & Stage
    Stage --> Packs & Variant
    Voice --> Core
    Brain --> Core
    Tarot --> Packs
    Variant --> Packs & Telemetry
    Commerce --> Core & Telemetry
    Packs --> Core
    Telemetry --> Core
```

The rule is that `TarotDomain`, `PackKit` and `DirectorKit` must not import UIKit or SwiftUI. Their logic runs in plain unit tests and in the eval harness.

> `DirectorKit` depends on `StageKit` only through a `StageCommandSink` protocol, so the director can be tested headless and the playground can drive the stage without an LLM.

## Runtime: how one reading flows

```mermaid
flowchart LR
    Rules[Reading Engine] -- "spread, rules,<br/>drawn cards" --> Director
    Composer[Prompt Composer] -- "layered system prompt<br/>+ tool schemas" --> Director
    Director -- "streamed request" --> Brain[ReaderBrain / Claude]
    Brain -- "tool calls<br/>(perform, draw_card, ...)" --> Director
    Director -- "parsed beats + cues" --> Timeline
    Timeline -- "sentence text" --> Voice[VoiceProvider]
    Voice -- "audio + char timestamps" --> Timeline
    Timeline -- "time-aligned commands" --> Stage[Stage / Avatar / FX / Audio / Haptics]
    Director -- "tool results<br/>(card drawn, answer given)" --> Brain
```

[04 — AI Reader Director Protocol](04-ai-reader-director-protocol.md) covers the detail and a full sequence diagram.

## Technology choices

| Concern | Choice | Why / notes |
|---------|--------|-------------|
| Language / UI | Swift 6 (strict concurrency), SwiftUI, iOS 18+ | Modern animation APIs (`KeyframeAnimator`, `PhaseAnimator`, `MeshGradient`, SwiftUI Metal shader modifiers). |
| Custom visual FX | Metal shaders through SwiftUI `.layerEffect` / `.distortionEffect` / `.colorEffect` | Card glow, burn edges, dissolve, heat haze, holographic foil. All GPU-cheap. |
| Particles | SpriteKit (`SpriteView`, transparent) layered over SwiftUI | Smoke, sparks, stars, petals. Particle files are authored in Xcode's editor. |
| 3D card moments | SwiftUI `rotation3DEffect` for the POC. A RealityKit spike for "hero" reveals. | Keep the POC simple. Graduate to RealityKit only if the spike shows a clear jump in quality. |
| Reader character | **Rive** (rive-ios runtime) | Designer-authored state machines with numeric and boolean inputs map 1:1 to LLM cues (expression, gesture, gaze, mouth). Small files, 60 fps, swappable per persona. |
| Audio | AVAudioEngine | Mixes voice, ambience music stems and SFX with ducking under the voice. |
| Haptics | Core Haptics with AHAP files per effect | Haptic patterns live in packs next to the effects. |
| LLM | Anthropic Messages API, streaming, client tools. Default model `claude-opus-5-5`. | No official Swift SDK, so a thin `URLSession` + SSE client (`BrainKit`). Model and effort are experiment variables. See [04](04-ai-reader-director-protocol.md). |
| TTS | ElevenLabs (streaming with character timestamps) behind `VoiceProvider`. `AVSpeechSynthesizer` fallback. | Expressive, dramatic voices, and the timestamps let cues sync to speech. See [06](06-voice-and-audio.md). |
| Remote config / A/B | Firebase Remote Config + A/B Testing + Google Analytics for Firebase | Managed, free tier, no server to run. Statsig or PostHog are alternatives behind `ConfigProvider`. |
| Payments | StoreKit 2 (POC). RevenueCat recommended for production. | See [08](08-monetization.md). |
| Persistence | SwiftData (journal, transcripts, ledger). Keychain (secrets, ledger checksum). iCloud KVS (ledger backup). | |
| Testing | Swift Testing (unit), snapshot tests (stage), prompt eval harness (CLI), record and replay | See [10](10-roadmap-and-epics.md) epic E12. |
| CI | Xcode Cloud or GitHub Actions on macOS runners | Secrets in CI secret storage. Never committed. |

## Production evolution (post-POC)

The POC shortcuts that must be replaced before a public App Store release:

```mermaid
flowchart TB
    subgraph POC[POC: device only]
        a1[App] -->|embedded API key| anth1[Anthropic API]
        a1 -->|embedded API key| tts1[TTS API]
        a1 --> sk1[StoreKit 2<br/>local ledger]
    end

    subgraph PROD[Production: still no servers we operate]
        a2[App] -->|App Check / App Attest token| proxy[Thin serverless proxy<br/>Cloudflare Worker or Firebase Function]
        proxy -->|key held server-side,<br/>per-user quota, credit debit| anth2[Anthropic API]
        proxy --> tts2[TTS API]
        a2 --> rc[RevenueCat<br/>server-side receipts,<br/>entitlements, paywall tests]
        rc --> sk2[StoreKit 2]
        a2 --> cdn[Asset CDN / Background Assets<br/>new personas and decks without an app update]
    end

    POC -. "swap provider implementations<br/>(same protocols)" .-> PROD
```

`BrainKit` uses a configurable base URL and auth header. The production proxy is a pass-through that speaks the same Messages API shape, injects the key, checks attestation and enforces quotas. So the migration is a config change on the client plus one small serverless function. That is "managed infrastructure", not a backend to babysit.
