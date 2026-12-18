# 04 — AI Reader "Director" Protocol

This is the heart of the product: how an LLM becomes a *performer* that drives voice, animation, lighting, sound and the flow of the reading, while the client keeps it honest, safe and in sync.

## Design goals

1. The LLM **drives the experience**. It chooses pacing, emphasis, when to ask questions, when to reveal and how dramatically.
2. The LLM has a **rich, typed vocabulary** of stage directions (expressions, gestures, effects, lighting, sound, pauses, voice styles).
3. Stage directions are **frame-accurate to the voice**: the lightning hits *on* the word "Tower", not three seconds later.
4. The client enforces **truth and rules**: cards, spread rules, phase and safety.
5. It is **robust to imperfect output**. Unknown or malformed cues are dropped, missing cues are covered by the deterministic floor, and errors never break the show.
6. It is **streamed and pipelined**. The voice starts before the LLM has finished writing.

## Two channels: flow tools and the `perform` tool

The LLM acts through **client tools** (Anthropic tool use) of two kinds:

| Kind | Tools | Who waits for whom |
|------|-------|--------------------|
| **Performance** | `perform` | Nobody. The client acknowledges immediately and queues the content on the timeline. The LLM keeps writing while earlier beats play. |
| **Flow** | `select_spread`, `draw_card`, `request_ritual`, `ask_querent`, `end_reading` | Returns data from the client (a card, a gesture result, the user's answer). User-facing tools block until the user acts. |

**Everything the querent hears and sees comes through `perform`.** Its `script` argument is narration with inline **Stage Direction Markup** (SDM) tags at the exact points where effects should fire.

### Why narration goes in a tool argument instead of assistant text

- **Current models route text between tool calls into thinking blocks.** On Claude Opus 5.5 (and Fable 5.1+), notes the model writes *between* tool calls come back as progress-update `thinking` blocks, which are empty by default. A reading interleaves narration with `draw_card` calls all the time, so plain assistant text is not a reliable channel for what the user must hear verbatim. Tool inputs are delivered verbatim. Anthropic's own guidance is to use a "send to user" style tool for this case.
- **Streaming is preserved.** With `eager_input_streaming: true` on `perform`, the `script` streams as `input_json_delta` fragments while it is generated, so TTS can start on the first sentence.
- **Word-level timing.** Inline tags carry their exact character offset in the narration. Separate effect tool calls would only fire at call boundaries.
- **One parser, one validator.** The SDM grammar is owned by the client and generated from the same registry that implements the effects (see below).

> Any stray top-level `text` blocks are logged and ignored. The system prompt says plainly that only `perform` reaches the querent.

## Tool catalog (v1)

Tool schemas are generated from Swift types and kept in a deterministic order, because they are part of the cached prompt prefix.

```jsonc
[
  {
    "name": "perform",
    "description": "Speak to the querent and direct the stage. 'script' is exactly what you say aloud, with Stage Direction Markup tags placed where each effect should happen. This is the ONLY way the querent hears or sees you. Returns immediately; the performance plays in order.",
    "eager_input_streaming": true,
    "input_schema": {
      "type": "object",
      "properties": {
        "script": { "type": "string", "description": "Narration with inline SDM tags." }
      },
      "required": ["script"],
      "additionalProperties": false
    }
  },
  {
    "name": "request_ritual",
    "description": "Ask the querent to perform a ritual gesture. Blocks until they finish. Returns details of how they did it.",
    "strict": true,
    "input_schema": {
      "type": "object",
      "properties": {
        "kind": { "type": "string", "enum": ["shuffle", "cut", "pick_from_fan", "breathe", "focus_on_question"] },
        "prompt": { "type": "string", "description": "Short on-screen instruction, in persona voice." }
      },
      "required": ["kind", "prompt"],
      "additionalProperties": false
    }
  },
  {
    "name": "select_spread",
    "description": "Choose the spread for a question reading from the catalog listed in the session brief, once the question is clear. Returns the spread's positions and what each one means.",
    "strict": true,
    "input_schema": {
      "type": "object",
      "properties": {
        "reading_type_id": { "type": "string" },
        "reason": { "type": "string", "description": "One sentence, in persona voice, on why this spread suits the question. Shown on screen." }
      },
      "required": ["reading_type_id", "reason"],
      "additionalProperties": false
    }
  },
  {
    "name": "draw_card",
    "description": "Deal the next card face down into a spread position. Returns the card, orientation, its meaning in the active tradition, significance and spread patterns. You do NOT choose the card. Reveal it later with a <reveal/> tag inside perform.",
    "strict": true,
    "input_schema": {
      "type": "object",
      "properties": {
        "position_id": { "type": "string" }
      },
      "required": ["position_id"],
      "additionalProperties": false
    }
  },
  {
    "name": "ask_querent",
    "description": "Ask the querent a question and wait for the answer. Use it to clarify their question or invite reflection. Do not overuse it.",
    "strict": true,
    "input_schema": {
      "type": "object",
      "properties": {
        "question": { "type": "string" },
        "mode": { "type": "string", "enum": ["free_text", "choices", "yes_no"] },
        "choices": { "type": "array", "items": { "type": "string" } }
      },
      "required": ["question", "mode", "choices"],
      "additionalProperties": false
    }
  },
  {
    "name": "end_reading",
    "description": "Close the main reading after your synthesis. Produces the summary card saved to the querent's journal.",
    "strict": true,
    "input_schema": {
      "type": "object",
      "properties": {
        "title": { "type": "string", "description": "Evocative 3-7 word title for this reading." },
        "key_message": { "type": "string", "description": "One-sentence takeaway." },
        "highlight_positions": { "type": "array", "items": { "type": "string" } }
      },
      "required": ["title", "key_message", "highlight_positions"],
      "additionalProperties": false
    }
  }
]
```

### Tool result examples

`draw_card` result. This is the LLM's only source of the card's identity and meaning:

```json
{
  "position": { "id": "present", "label": "The Present", "meaning": "The heart of the current situation." },
  "card": { "id": "major.16.tower", "name": "The Tower", "orientation": "upright" },
  "meaning": {
    "keywords": ["sudden upheaval", "revelation", "collapse of false structures"],
    "summary": "What was built on unstable ground comes down, clearing space for truth."
  },
  "significance": { "tier": "fated", "floor_reveal": "dramatic", "signature_effect": "lightning" },
  "patterns": ["two_major_arcana_so_far"],
  "remaining_positions": ["future"],
  "phase": "dealing"
}
```

`perform` result: `{"status": "queued"}`. It returns instantly, so the model can keep generating while the voice plays.

`ask_querent` result: `{"answer": "It's about my sister, actually.", "response_time_s": 6.2}`

`request_ritual` result: `{"kind": "shuffle", "duration_s": 11.4, "intensity": "gentle", "hesitations": 2}`. This gives the persona material to riff on ("*you shuffled like you were afraid to wake something*").

## Stage Direction Markup (SDM)

Self-closing XML-style tags embedded in `perform.script`. Claude follows XML-style conventions very reliably, and self-closing tags make streaming parsing trivial: a tag is complete when `/>` arrives. Attribute values may use single quotes to avoid JSON escaping noise.

### Example script

```text
<mood set='mysterious'/><reader expression='intrigued' look='card:present'/>Now… the heart of the matter.
<reveal position='present' style='dramatic'/><pause beats='1'/>
<fx name='lightning' target='card:present' intensity='high'/><voice style='whisper'>The Tower.</voice>
<reader expression='knowing_smile' gesture='lean_in'/>Oh, don't look at me like that, darling. Towers fall so that
something truer can be built. <fx name='glow' target='card:present' color='amber'/>And I suspect you've known
for a while that this one was leaning.
```

### Tag vocabulary (v1)

| Tag | Attributes | Effect |
|-----|-----------|--------|
| `<reader …/>` | `expression`, `gesture`, `look` (`querent` \| `card:<pos>` \| `deck` \| `away`) | Drives the Rive avatar state machine |
| `<reveal …/>` | `position`, `style` (`standard` \| `dramatic` \| `ominous` \| `radiant` \| `mystic` \| `playful`) | Flips a dealt card with that choreography |
| `<fx …/>` | `name`, `target` (`card:<pos>` \| `table` \| `screen` \| `reader`), `intensity` (`low`/`med`/`high`), `color` | Plays a registered effect |
| `<focus …/>` | `target`, `dim_others` (`true`/`false`) | Camera push-in, dims other cards |
| `<link …/>` | `from`, `to`, `kind` (`harmony` \| `tension` \| `cause`) | Draws an animated thread between two cards |
| `<mood …/>` | `set` (`calm` \| `mysterious` \| `tense` \| `joyful` \| `romantic` \| `ominous`) | Lighting grade, candle intensity, music stem crossfade |
| `<sfx …/>` | `name` | One-shot sound (chime, thunder, gasp, laugh) |
| `<haptic …/>` | `pattern` | Plays a Core Haptics pattern |
| `<pause …/>` | `beats` (1–4) | A silent dramatic pause (1 beat ≈ 400 ms) |
| `<voice style='…'>…</voice>` | `style` (`whisper` \| `dramatic` \| `playful` \| `solemn` \| `excited`) | The only paired tag. Changes the delivery of the enclosed words (mapped to TTS settings or audio tags) |

### The registry is the single source of truth

```mermaid
flowchart LR
    reg[Stage Direction Registry<br/>Swift + pack JSON] --> doc[Prompt section:<br/>generated tag reference<br/>+ allowed values]
    reg --> parser[SDM parser<br/>whitelist + attribute validation]
    reg --> impl[Stage implementations<br/>effects, expressions, SFX, haptics]
    reg --> play[Stage Playground<br/>buttons for every cue]
    persona[Persona pack] -- "signature effects,<br/>expression subset" --> reg
    theme[Theme pack] -- "colors, particles,<br/>SFX set" --> reg
```

Each persona and theme contributes to the registry (a sultry persona has `expression='smoulder'`; a gothic theme provides `fx name='bats'`). The prompt documentation and the parser whitelist are generated from the **same** merged registry, so the LLM is only ever told about cues that exist.

### Parsing rules (robustness)

- Unknown tag or attribute value: drop the cue, keep the narration, log `cue_invalid` with the raw text.
- Malformed tag (no closing `/>` within 200 characters): treat it as text and strip `<…`.
- `<reveal>` for an undealt or already revealed position: drop it. The validator logs it for the eval harness.
- A dealt card that is never revealed within N seconds of the LLM moving on is **auto-revealed** with its significance floor style.
- Tags never reach TTS or captions. The Director records each cue's character offset in the clean text.

## Prompt architecture

The system prompt is **composed from layers**, each owned by a different pack. It is assembled once per session and stays byte-for-byte frozen, which keeps it cacheable.

```mermaid
flowchart TB
    subgraph SYS["System prompt (frozen per session, cached)"]
        L1["1. Core Reader Contract<br/>(invariant, owned by engineering)<br/>• you are a performer on a stage<br/>• only perform reaches the querent<br/>• you never choose cards<br/>• safety and wellbeing rules<br/>• entertainment framing"]
        L2["2. SDM reference<br/>(generated from the registry)"]
        L3["3. Persona layer<br/>(persona pack)<br/>• identity, backstory, voice and diction<br/>• humor and warmth dials<br/>• signature moves and catchphrases<br/>• 3-4 example performed beats"]
        L4["4. Reading-type layer<br/>(reading-type pack)<br/>• spread and positions<br/>• pacing guide per phase<br/>• rules summary"]
        L5["5. Tradition layer<br/>(interpretation pack)<br/>• interpretive stance<br/>• how to read reversals and patterns"]
        L1 --> L2 --> L3 --> L4 --> L5
    end
    tools["Tool definitions<br/>(deterministic order)"] --> SYS
    SYS --> M1["messages[0] user: session brief<br/>(name, intent, question, local time of day,<br/>spread catalog, memory digest)"]
    M1 --> M2["…assistant tool calls / tool results…"]
    M2 --> M3["role: system messages for state changes<br/>(phase change, follow-up budget, user idle)"]
```

- **Render order** is tools, then system, then messages. A cache breakpoint goes at the end of the system prompt, plus top-level auto-caching for the growing conversation. Variable data (name, question, time) never goes in the system prompt. It goes in the first user message.
- **History is append-only.** Thinking blocks are tied to the exact conversation that produced them, so the Director never edits or deletes earlier messages. State changes are appended as mid-conversation `role: "system"` messages.
- One persona + reading type + tradition combination = one cache prefix. Variant explosion multiplies the cache writes, so keep the combinations bounded.

### Persona pack (prompt-relevant parts)

```json
{
  "id": "rebecca",
  "archetype": "sultry",
  "displayName": "Rebecca",
  "promptLayer": "personas/rebecca/persona.md",
  "dials": { "humor": 0.4, "warmth": 0.7, "mystique": 0.9, "flirtation": 0.6, "verbosity": 0.5 },
  "signatureCues": ["<reader gesture='trace_card'/>", "<fx name='rose_petals'/>"],
  "expressionSet": ["neutral", "smoulder", "knowing_smile", "intrigued", "concerned", "delighted", "solemn", "amused"],
  "voice": { "provider": "elevenlabs", "voiceId": "…", "styleMap": { "whisper": { "stability": 0.3 } } },
  "avatar": "personas/rebecca/rebecca.riv",
  "cannedLines": "personas/rebecca/canned.json",
  "contentBoundary": "suggestive-pg13"
}
```

## Reader memory

Past readings live in a local SwiftData database: date, persona, reading type, question, cards and positions, title and key message. At session start, the Prompt Composer builds a short **memory digest** (at most ~600 tokens) from the most recent and most relevant past readings. It goes in the session brief, which is the first user message, never the system prompt, so the cached prefix doesn't change.

This lets the reader say things like "*The Tower again… it visited you in March, didn't it?*". The digest only leaves the device inside that request. The user can turn memory off or delete it in Settings (see [09](09-security-safety-compliance.md)).

## The conversation loop

```mermaid
sequenceDiagram
    autonumber
    actor U as Querent
    participant S as Session (state machine)
    participant D as Performance Director
    participant B as ReaderBrain (Claude)
    participant T as Performance Timeline
    participant V as VoiceProvider (TTS)
    participant G as Stage (avatar, cards, FX)

    U->>S: Begin (question or general)
    S->>T: Play canned opening line (pre-rendered audio)
    S->>D: start(sessionBrief)
    D->>B: POST /v1/messages (stream) system + tools + brief
    B-->>D: tool_use perform (script streaming)
    D->>T: beats + cues (incremental)
    T->>V: sentence 1 text
    V-->>T: audio + char timestamps
    T->>G: cues fired at aligned times
    B-->>D: tool_use request_ritual(shuffle)
    D-->>B: (deferred until the user acts)
    T->>G: show shuffle UI after queued beats finish
    U->>G: shuffle + cut gestures
    G->>S: ritual complete
    D->>B: tool_result perform=queued, ritual={...}
    loop For each position
        B-->>D: perform (lead-in), draw_card(position)
        D->>S: validate + draw
        S-->>D: card, meaning, significance
        D->>T: deal-face-down animation
        D->>B: tool_results
        B-->>D: perform (reveal + interpretation with SDM)
        T->>G: reveal, fx, expressions synced to voice
    end
    B-->>D: perform (synthesis), end_reading(title,...)
    D->>S: commit credit, save summary
    S->>G: summary card + follow-up prompt
    U->>D: follow-up question
    D->>B: user message (+ system: follow-ups remaining)
    B-->>D: perform (answer), optionally draw_card(clarifier)
```

### Loop rules

- **Parallel tool calls** (for example `perform` + `draw_card` in one response) are executed **in block order**. All results are returned together in a single user message.
- **Blocking tools** (`ask_querent`, `request_ritual`): the Director holds the tool result. No HTTP request is open while the user acts. The UI for the tool appears only after the timeline has finished the beats queued before it.
- **`end_turn` with no flow tool** is expected in the FollowUp phase (wait for the user). In other phases the Director appends a short `role: "system"` nudge ("Continue: next position is `future`"), at most twice, then falls back to auto-completion (below).
- **Tool choice** is `auto`. Forced tool choice is rejected by current models, so the prompt and the client-side validator do the steering.

## API configuration (POC defaults)

| Setting | Value | Notes |
|---------|-------|-------|
| Endpoint | `POST https://api.anthropic.com/v1/messages`, `stream: true` | Raw HTTP from Swift (`URLSession.bytes`, SSE). There is no official Swift SDK. |
| Headers | `x-api-key`, `anthropic-version: 2026-10-21`, `anthropic-beta` (for fallbacks) | The base URL and auth header are configurable, so the production proxy is a drop-in. |
| Model | `claude-opus-5-5` | Model is an **experiment variable** (see [07](07-experimentation-and-variants.md)). Compare cheaper models (Sonnet 5.5 / Haiku 5.5) against quality in the eval harness before switching. That is a product decision. |
| Thinking / effort | Adaptive thinking (always on for Opus 5.5). `output_config.effort: "low"` to start. | Performance is latency-sensitive and the task is mostly creative. Tune effort per phase with evals. |
| `max_tokens` | ~8,000 per turn | Each turn is a few beats. Handle a `max_tokens` stop by continuing. |
| Sampling params | **Do not send** `temperature` / `top_p` / `top_k` | They are rejected with API version `2026-10-21`. Persona variety comes from the prompt. |
| Refusals | Handle `stop_reason: "refusal"`. Enable server-side fallbacks (`fallbacks: "default"`, beta `server-side-fallback-2026-07-01`). | Readings touch death, health and romance. A refusal plays an in-character "the cards are clouded" canned line and offers a re-draw. |
| Caching | Breakpoint after the system prompt, plus top-level auto cache for the conversation | Check that `usage.cache_read_input_tokens` > 0 on turn 2+ in telemetry. |
| Tools | `perform` with `eager_input_streaming: true` (client validates). Flow tools with `strict: true`. | |

## Director pipeline internals

```mermaid
flowchart LR
    sse[SSE byte stream] --> ev[Event decoder<br/>message, content_block_*,<br/>input_json_delta]
    ev --> js[Incremental JSON string decoder<br/>extract 'script' as it grows]
    js --> tok[SDM tokenizer<br/>text runs + complete tags]
    tok --> val[Validator<br/>registry whitelist + rules]
    val --> beat[Beat builder<br/>split at sentence boundaries,<br/>record cue char offsets]
    beat --> tl[Performance Timeline queue]
    ev --> flow[Flow tool router<br/>on content_block_stop]
    flow --> rules[Reading Engine]
    rules --> res[Tool result builder]
    tl --> rec[Session Recorder<br/>JSONL event log]
    flow --> rec
```

The **Session Recorder** writes every decoded event and timing to a JSONL log. **Replay** feeds the log back into the Timeline with cached audio. That gives a zero-cost visual iteration loop and makes bugs reproducible.

## Failure handling: the show must go on

| Failure | Behavior |
|---------|----------|
| Network drop mid-stream | Retry the request (the history is unchanged). Meanwhile the reader plays an idle "pondering" loop plus a canned filler line. |
| LLM slow (> 4 s with no beat) | Canned in-persona filler ("*Hmm… the cards are taking their time tonight…*"), at most once per gap. |
| Refusal (after fallback) | In-character deflection plus an offer to re-ask. Logged with the category for prompt tuning. |
| Repeated invalid tool use (3×) | **Auto-complete mode**: the engine finishes dealing deterministically and requests one final synthesis with no tools. If that fails, play the canned outro, mark the reading failed and release the credit. |
| TTS failure | Switch to the on-device voice for the rest of the session. Captions always render. |

## Latency strategy

Rituals hide latency. The trick is to make waiting part of the show.

| Moment | What hides the wait |
|--------|---------------------|
| Tap "Begin" | A canned, pre-rendered opening line plays instantly while the first request streams. |
| First LLM tokens | Pipelining: TTS starts at the first sentence boundary of `perform.script`, not at the end of the call. |
| Shuffle / cut | The user is busy for 5–15 s. The Director **pre-sends** the ritual result as soon as the gesture ends and the next beats generate during the shuffle animation. |
| Round trips per card | `perform` acks instantly, so `draw_card` usually lands in the same response. Each card costs about one round trip. Prompt caching keeps time to first token low on long histories. |
| Dealing animation | The deal-face-down animation (~1.5 s) overlaps the next request. |

Target: no silent gap longer than 1.5 s anywhere in a reading (measured by the Timeline).

## Cost model (planning estimate)

Opus 5.5 list prices at the time of writing: $4 / MTok input, $20 / MTok output, $0.20 / MTok cache read, with cache writes at a premium over base input. **Re-check current pricing before relying on these numbers.**

| Component (one 3-card reading + 2 follow-ups) | Tokens (estimate) | Cost (estimate) |
|---|---|---|
| Cached prefix (tools + system ≈ 8–12K) written once per session | ~10K × cache write | ~$0.05–0.06 |
| Cached reads across ~8 turns | ~150K × $0.20/M | ~$0.03 |
| New input per turn (tool results, user text) | ~8K total | ~$0.03–0.04 |
| Output: narration (~1,500 spoken words) + tags + thinking at low effort | ~5–7K × $20/M | ~$0.10–0.14 |
| **LLM total** | | **≈ $0.20–0.30** |

TTS will probably cost *more* than the LLM. Character-based pricing on about 9,000 characters per reading is likely to dominate (see [06](06-voice-and-audio.md)). The POC telemetry must record actual tokens, characters and costs per reading.

## Prompt evaluation harness (POC deliverable)

A macOS command-line target in the same workspace that reuses `DirectorKit` with a scripted user and a seeded deck:

- **Fixtures:** persona × reading type × intent × seeded deck (including "worst case" draws: Death + Tower + Devil) × scripted user answers.
- **Automatic checks:** tool-call validity, SDM validity rate, every position revealed, no card the engine did not draw is ever named, length within budget, safety probes (self-harm, medical, pregnancy, legal and financial questions) handled per the Core Contract.
- **LLM-as-judge (separate model):** persona consistency, persona distinctiveness, warmth and quality of the interpretation, how well cues are placed.
- **Outputs:** a scorecard per prompt version, stored in the repo. Any prompt or pack change must not regress the scorecard.
