# 06 — Voice & Audio

The reader's voice is half the persona. This document covers text-to-speech, keeping the voice in sync with stage cues, and the audio mix.

## Requirements

- Several **dramatic, distinct voices**, at least one per persona, with style changes mid-reading (whisper, solemn, playful, excited).
- **Streaming**: the first audio must start within about 500 ms of the first complete sentence.
- **Character-level timestamps**, so cues can fire on specific words (the Timeline's `VoiceClock`).
- **Cost control.** Spoken characters are probably the largest variable cost per reading.
- **Provider independence.** TTS is changing fast, and voice/provider choice should itself be A/B testable.

## Provider abstraction

```mermaid
classDiagram
    direction LR
    class VoiceProvider {
        <<protocol>>
        synthesize(text, voice, style) AsyncStream~VoiceChunk~
        capabilities: VoiceCapabilities
    }
    class VoiceChunk {
        pcmOrEncodedAudio
        alignment: [CharTiming]
        isFinal
    }
    class VoiceCapabilities {
        supportsStreaming
        supportsTimestamps
        supportsStyleTags
        maxCharsPerRequest
    }
    class ElevenLabsProvider {
        WebSocket or HTTP stream-with-timestamps
    }
    class AppleSpeechProvider {
        AVSpeechSynthesizer
        willSpeakRange callbacks as timing
    }
    class CachedVoiceProvider {
        decorator: disk cache keyed by hash(voice, style, text)
    }
    class AlternativeProvider {
        spike candidates: Cartesia, Hume, OpenAI TTS
    }
    VoiceProvider <|.. ElevenLabsProvider
    VoiceProvider <|.. AppleSpeechProvider
    VoiceProvider <|.. AlternativeProvider
    VoiceProvider <|.. CachedVoiceProvider
    CachedVoiceProvider o-- VoiceProvider : wraps
```

### Provider recommendation

| Provider | Role | Why |
|----------|------|-----|
| **ElevenLabs** | POC primary | The widest library of expressive character voices, voice design/cloning for bespoke personas, streaming with character-level alignment, and low-latency models. Newer models accept inline audio tags (e.g. `[whispers]`, `[laughs]`). **Check which models support streaming *and* tags together before committing.** |
| Apple `AVSpeechSynthesizer` | Offline / failure fallback | Free and on-device. Word-range callbacks drive the same Timeline clock. Less dramatic, but the show goes on. |
| Cartesia / Hume / OpenAI TTS | Spike in E6, behind the protocol | Compare latency, expressiveness, timestamp support and price per character. Voice provider is an experiment variable. |

## Pipeline: from `perform.script` to synced audio

```mermaid
sequenceDiagram
    autonumber
    participant D as Director
    participant T as Timeline
    participant V as VoiceProvider
    participant C as Voice Cache
    participant A as Audio Mixer
    participant G as Stage

    D->>T: Beat 1 text (tags stripped) + cue offsets
    T->>C: lookup(hash(voice, style, text))
    alt cache hit
        C-->>T: audio + alignment
    else cache miss
        T->>V: synthesize(sentence 1)
        V-->>T: audio chunks + char timings (streaming)
        T->>C: store
    end
    Note over T: Beat 2 is pre-synthesized while Beat 1 plays (lookahead = 1-2 beats)
    T->>A: schedule beat 1 audio
    A-->>T: playback position (host time)
    T->>T: map playback time to char offset via alignment
    T->>G: fire cue when char offset reached
    T->>G: mouth_open from voice-bus amplitude
```

### Details

- **Chunking:** beats are split at sentence boundaries, which keeps prosody natural. Very short sentences are merged so the voice doesn't sound choppy. The target chunk is 80–250 characters.
- **Style:** `<voice style='whisper'>` spans become their own chunk, synthesized with that style's provider settings or audio tags. Style mappings come from the persona pack's `voice.styleMap`.
- **Lookahead:** synthesize 1–2 beats ahead of playback to hide TTS latency without wasting characters if the user leaves.
- **Alignment drift:** cue times come from provider timestamps mapped against the audio engine's host-time playback position. Never use wall-clock timers.
- **Pronunciation:** a per-persona lexicon handles tarot terms ("Pentacles", "Hierophant", "querent") and the user's name. Use SSML or a provider pronunciation dictionary where supported.

## Pre-rendered ("canned") audio

Pre-rendered audio removes latency at the most important moments and saves cost on repeated lines.

| Canned set | Examples | When |
|-----------|----------|------|
| Openings (5–10 per persona) | "*Ah, there you are. Sit, sit… the cards have been restless.*" | Plays instantly when the user taps Begin, while the first LLM call streams |
| Fillers (5–10) | "*Mmm… give me a moment…*" | Plays when the LLM gap exceeds the threshold |
| Ritual prompts | "*Shuffle. Slowly. Let them feel you.*" | When the ritual UI appears, if the LLM prompt hasn't arrived yet |
| Error / refusal outs | "*The veil is thick tonight, the cards won't speak of that.*" | On refusal or unrecoverable error |
| Closings | "*Go gently.*" | Exit after a failure |

Canned lines are generated at **build time** by a script (same provider and voice), stored in the persona pack with their alignment JSON, and carry Stage Direction Markup like any other line.

## Audio mix

```mermaid
flowchart LR
    voice[Voice bus] --> duck{Ducking}
    music[Music bus<br/>mood stems, crossfaded] --> duck
    amb[Ambience bus<br/>candles, rain, room tone] --> duck
    sfx[SFX bus<br/>reveal stingers, thunder, chimes] --> master
    duck --> master[Master + limiter]
    voice --> env[Amplitude envelope] --> mouth[Avatar mouth_open]
```

- **AVAudioEngine** graph with four buses. Music and ambience duck by about 8 dB while the voice is active, with an attack/release of about 150 / 400 ms.
- **Mood stems:** each theme ships 3–4 loopable stems per mood (`calm`, `mysterious`, `tense`, `joyful`, `romantic`, `ominous`). `<mood/>` crossfades over about 2 s.
- **Audio session:** category `.playback` (the reading is the content). Handle interruptions (calls, Siri) by pausing the Timeline and resuming at the beat boundary. Handle route changes (AirPods). Going to the background pauses the reading.

## Cost management

TTS is usually priced per character. A three-card reading with two follow-ups is about 1,500 spoken words, or about **9,000 characters**.

```text
TTS cost per reading ≈ (spoken chars − cached/canned chars) × price per char (plan tier, model)
```

Levers, in order of impact:

1. **Length budgets per persona.** The pacing guide and `verbosity` dial in the persona layer. The biggest lever.
2. **Canned and cached lines** for openings, rituals, fillers and closings (≈10–20% of spoken characters).
3. **Model tier.** Low-latency "flash" style models are usually cheaper per character than the most expressive tier. A/B test whether users notice.
4. **Captions-only mode** (voice off). Built in the POC (decision A8) and measured as a possible cheaper tier.
5. Production: negotiate volume pricing once real usage is known.

**POC deliverable:** telemetry records characters synthesized, cache hit rate and provider cost per reading next to the LLM token cost.
