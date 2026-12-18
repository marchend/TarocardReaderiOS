# 05 — Stage, Animation & Effects

Card presentation and graphics are a top priority, and the reader is the star. This document defines the stage the reader performs on, how effects are built and choreographed, and how the timeline keeps everything in sync.

## Stage layout (portrait)

```text
┌──────────────────────────────┐
│  ░ ambience: light, smoke ░  │ ← mood lighting / MeshGradient backdrop
│                              │
│         ╭──────────╮         │
│         │  READER  │         │ ← ~55% of height: Rive character
│         │ (avatar) │         │   expressions · gestures · gaze · lip-sync
│         ╰──────────╯         │
│ “The Tower… oh, darling.”    │ ← captions (karaoke-highlighted, optional)
│ ════════ table edge ═════════│
│   ┌──┐     ┌──┐     ┌──┐     │ ← card table: spread layout from pack
│   │  │     │✦✦│     │  │     │   cards · links · focus · card FX
│   └──┘     └──┘     └──┘     │
│        [ deck ]   ⓘ ☰       │ ← deck stack + minimal chrome
└──────────────────────────────┘
```

- The reader leans *over* the table. During `<focus/>` the camera pushes into the table and the reader stays partly in frame, looking at the card (`look='card:…'`).
- Large spreads (the 10-card Celtic Cross) shrink to fit the table. `<focus/>` brings each card up to full size while it is read.
- Chrome is minimal. During a reading the only controls are captions on/off, mute and leave. Ritual UI (shuffle, cut, fan) and `ask_querent` inputs slide in as diegetic elements (a velvet cloth, a candle-lit card) rather than system sheets.

## Compositor layers

```mermaid
flowchart TB
    L0["L0 Backdrop<br/>MeshGradient + theme texture, mood-tinted"]
    L1["L1 Ambient particles<br/>SpriteKit: dust motes, smoke, embers"]
    L2["L2 Reader<br/>Rive canvas"]
    L3["L3 Table<br/>cloth texture, candle light pools"]
    L4["L4 Cards<br/>SwiftUI views + Metal shaders, 3D flips"]
    L5["L5 Card FX<br/>shaders + SpriteKit bursts anchored to cards"]
    L6["L6 Screen FX<br/>lightning flash, vignette, shake, color grade"]
    L7["L7 Captions + diegetic UI"]
    L0 --> L1 --> L2 --> L3 --> L4 --> L5 --> L6 --> L7
```

All layers subscribe to the same `StageState` (mood, focus target, light intensity). A `<mood set='ominous'/>` cue tweens every layer together: the backdrop darkens, candles gutter, music crossfades and the reader's rim light turns cold.

## The Performance Timeline

The Timeline is the conductor. It receives **beats** from the Director and turns them into time-stamped commands.

```mermaid
classDiagram
    direction LR
    class Beat {
        id
        text  "clean narration, tags stripped"
        voiceStyle
        cues: [CueAt]
        blocking: Bool
    }
    class CueAt {
        charOffset
        cue: StageCue
    }
    class StageCue {
        <<enum>>
        reader(expression, gesture, look)
        reveal(position, style)
        fx(name, target, intensity, color)
        focus(target, dimOthers)
        link(from, to, kind)
        mood(set)
        sfx(name)
        haptic(pattern)
        pause(beats)
        deal(position)
        showRitual(kind)
        showQuestion(question)
    }
    class Clock {
        <<protocol>>
        currentCharOffset()
    }
    class VoiceClock {
        audio alignment timestamps
    }
    class ReadingClock {
        caption reveal at reading speed
    }
    Beat "1" o-- "*" CueAt
    CueAt --> StageCue
    Clock <|.. VoiceClock
    Clock <|.. ReadingClock
```

- **Cues fire when the clock passes their character offset.** With voice on, the clock is driven by the TTS character-level timestamps (see [06](06-voice-and-audio.md)). With voice muted, a `ReadingClock` reveals captions at a natural reading speed and drives the same cues. One code path covers both.
- Cues at offset 0 of a beat fire *before* the first word, so an expression change lands just before the speech starts.
- `pause` inserts silence into the clock. `deal`, `showRitual` and `showQuestion` are **blocking** cues: the timeline waits until they complete before moving on.
- The timeline exposes `gapDuration`, which feeds the "no silent gap > 1.5 s" metric and triggers idle filler.

## Card choreography

### Base motions

| Motion | Description | Tech |
|--------|-------------|------|
| **Deal** | The card slides from the deck with an arc, a slight spin and a soft "thwip". It lands face down at the position with an overshoot settle. | `KeyframeAnimator` (position, rotation, scale), SFX, light haptic |
| **Hover / breathe** | Dealt cards rise and fall about 1 pt in a slow sine. Unrevealed cards have a faint edge shimmer. | `PhaseAnimator`, shader |
| **Flip** | A 3D Y-axis rotation with perspective. The face swaps at 90°. | `rotation3DEffect` + `KeyframeAnimator` |
| **Focus** | The card scales to about 1.6× and moves toward the camera. Others dim and blur. | Matched geometry + blur + `colorEffect` dim |
| **Link** | An animated thread is drawn between cards (gold for harmony, red for tension). | `Canvas` path with trim animation + glow shader |
| **Reversed** | The card lands upside down. On reveal it does a short "settling" wobble and gets a cool tint. | Rotation + `colorEffect` |

### Reveal styles (the `<reveal style>` vocabulary)

| Style | Timing | Feel | Layers |
|-------|--------|------|--------|
| `standard` | 0.6 s | Clean, confident flip | Flip + soft chime + light haptic |
| `dramatic` | 1.8 s | The card lifts, pauses, then flips slowly. Light flares from behind it. | Lift keyframes, backlight shader, swell SFX, medium haptic |
| `ominous` | 2.2 s | Lights dim and smoke curls from the card's edges. It flips with a low rumble. | Global mood dip, SpriteKit smoke, burn-edge shader, rumble + heavy haptic |
| `radiant` | 1.6 s | Golden rays and sparkles burst on reveal. | God-ray shader, particle burst, bright chime, crisp haptic |
| `mystic` | 2.0 s | The card dissolves in from stardust. | Dissolve noise shader, star particles, shimmer SFX |
| `playful` | 0.9 s | A cheeky spin-flip with a bounce. Used by the humorous persona. | Spring keyframes, pop SFX |

### Signature card moments (deterministic floor + LLM ceiling)

Configured in the significance pack. These play **at least** at floor level even if the LLM asks for less. If the LLM asks for more, its cue wins.

| Card | Signature effect |
|------|------------------|
| The Tower | Screen-flash lightning strike, crack shader across the card, thunder, a sharp haptic "transient" |
| Death | A dark veil sweeps across the table, candles gutter, then a slow return of light (rebirth) |
| The Sun | Warm god-rays flood the table and the backdrop shifts to gold |
| The Star | Night-sky backdrop with twinkling particles and a soft celestial pad |
| The Moon | Fog rolls across the table and the card has a slight wavering distortion |
| The Lovers | Rose petals and a heartbeat haptic |
| Wheel of Fortune | The card spins like a wheel before settling, with a clicking-ratchet SFX |
| The Devil | Red under-lighting, chain rattle and a smoky vignette |

## Effect catalog (POC v1)

About 12 effects, each one a registry entry with **metadata the LLM sees** (name, one-line description, valid targets) and an **implementation** (shader and/or particle file + SFX + haptic):

`glow`, `pulse`, `sparkle_burst`, `smoke_wisps`, `lightning`, `veil_sweep`, `god_rays`, `rose_petals`, `fog`, `screen_shake`, `vignette_pulse`, `candle_flicker`

Persona-signature effects (for example `rose_petals` for Rebecca, `confetti_pop` for Elsbeth) are only registered when that persona is active.

## The reader avatar

### Why Rive

| Option | Verdict |
|--------|---------|
| **Rive** (state machines, runtime inputs) | ✅ **Chosen.** Designers build characters with blend states. The app drives numeric and boolean inputs (expression, gesture triggers, gaze x/y, mouth open). Tiny files, 60–120 fps, swappable per persona. |
| Pre-rendered video loops | ❌ Huge files, no real-time lip-sync, transitions look janky. |
| Full 3D (RealityKit, rigged character) | ⏸ Highest ceiling but costliest to produce. Revisit post-POC if the 2D style limits the brand. |
| Live2D | ⏸ Strong for anime-style characters but a heavier integration on iOS. Rive covers the same ground. |

### State machine contract (every persona's `.riv` must implement it)

| Input | Type | Driven by |
|-------|------|-----------|
| `expression` | number (enum index) | `<reader expression>` |
| `gesture_*` | trigger | `<reader gesture>` |
| `gaze_x`, `gaze_y` | number | `look` target resolved to screen coordinates |
| `mouth_open` | number 0–1 | Voice amplitude envelope (POC). Visemes from alignment later. |
| `blink` | trigger | Idle randomizer |
| `breath`, `idle_variant` | number | Idle randomizer (sway, glances at the deck, adjusting a ring) |
| `mood_light` | number | Mood tint applied to the character's lighting |

A **contract test** loads each persona's `.riv` file and checks that every input exists. A persona pack that fails is rejected at load time.

### Idle life

The reader is never frozen. An idle director layers random micro-behaviors (blinks, breathing, glances at the cards and at the user, small persona-specific fidgets) whenever no cue is active. This matters most during LLM latency gaps.

## Theme pack (visual identity)

Theme tokens let the same app look completely different per variant:

```json
{
  "id": "gothic_velvet",
  "palette": { "primary": "#5B1A2E", "accent": "#D4AF37", "ink": "#F3E9D2", "shadow": "#0B0710" },
  "typography": { "display": "Cinzel Decorative", "body": "Cormorant Garamond" },
  "table": { "texture": "velvet_burgundy.ktx2", "candleCount": 3 },
  "deck": "rws_classic_gilded",
  "cardBack": "back_moon_sigil",
  "backdrop": { "meshPoints": "...", "moodTints": { "ominous": "#1B0F2A", "joyful": "#3A2A0A" } },
  "particles": { "ambient": "embers.sks" },
  "audio": { "ambience": "gothic_drone", "sfxSet": "gothic" },
  "extraEffects": ["bats"]
}
```

## Performance budgets

| Budget | Target |
|--------|--------|
| Frame rate during reveals | 120 fps on ProMotion devices, 60 fps minimum on iPhone 13 and newer (polish over reach, decision A6) |
| Thermal | No thermal throttling across a 10-minute reading on an iPhone 13 |
| Memory | < 350 MB during a reading |
| Asset size per persona + theme | < 25 MB (Rive + textures + audio stems) |

Profile with Instruments (Metal System Trace, SwiftUI instrument) from the first animation sprint onward, not at the end.

## Accessibility

- **Reduce Motion:** reveals swap to cross-fades and glows. No shake, flash or fast particles. Lightning becomes a bright pulse. Must be respected from day one.
- **Captions** are on by default with a toggle. They always render, including during TTS failure.
- **VoiceOver:** cards announce position, name and orientation. Reading text is available as a transcript.
- **Photosensitivity:** flash effects are capped below 3 flashes per second. The `lightning` intensity is clamped.
- Haptics can be toggled separately from sound.

## Stage Playground (debug builds)

A dedicated screen that is essential for iterating on visual quality without LLM costs:

- Buttons for every registered cue (generated from the registry), with an attribute picker
- A text field to paste an SDM script and play it through the real Timeline + VoiceProvider (or a cached voice)
- Replay of recorded sessions at 0.5× / 1× / 2×
- Switch persona, theme or deck live
- An overlay showing frame time, the active cue queue and clock offset
