# 03 — Tarot Domain & Reading Engine

The reading engine is the **source of truth** for everything that must be fair, consistent and rule-bound: which cards exist, how they are shuffled and drawn, where they sit, what they mean in a given tradition and what is allowed next. It is pure Swift (`TarotDomain` + `PackKit`), has no UI and no LLM dependency, and is fully unit-tested.

The POC implements three reading types (Single Card Clarity, Three-Card Past / Present / Future, Celtic Cross). The data model is built for many from day one, so adding another spread or a Marseille interpretation is **authoring a pack, not writing code**.

## Domain model

```mermaid
classDiagram
    direction LR

    class DeckPack {
        id
        name
        cards[78]
        artSet
        cardBack
    }
    class Card {
        id  "major.16.tower"
        arcana  major|minor
        suit  wands|cups|swords|pentacles|none
        rank
        element
        astrology
        numerology
    }
    class InterpretationPack {
        id  "rws.classic"
        tradition
        entries[cardId]
    }
    class CardMeaning {
        upright: keywords, summary, love, career, spirit
        reversed: keywords, summary, love, career, spirit
        yesNoLean
        archetypeNotes
    }
    class SpreadDefinition {
        id
        positions[]
        layout
        dealOrder[]
    }
    class Position {
        id  "past"
        label
        meaningPrompt
        x, y, rotation, z
    }
    class ReadingType {
        id  "three_card_ppf"
        spread
        rules
        defaultInterpretation
        intents  general|question
        followUpPolicy
    }
    class RuleSet {
        reversalsEnabled
        reversalProbability
        deckFilter  all|majorsOnly
        clarifiers  maxCount
        orderEnforced
    }
    class SignificanceRules {
        cardTiers
        patterns[]
    }
    class ReadingSession {
        id
        readingType
        persona
        variant
        querentIntent
        question
        drawn[]
        transcript
        status
    }
    class DrawnCard {
        positionId
        cardId
        orientation  upright|reversed
        significance
        revealedAt
    }

    DeckPack "1" o-- "78" Card
    InterpretationPack "1" o-- "*" CardMeaning
    CardMeaning --> Card
    ReadingType --> SpreadDefinition
    ReadingType --> RuleSet
    ReadingType --> SignificanceRules
    ReadingType --> InterpretationPack : default
    SpreadDefinition "1" o-- "*" Position
    ReadingSession --> ReadingType
    ReadingSession "1" o-- "*" DrawnCard
    DrawnCard --> Card
    DrawnCard --> Position
```

### What varies independently

| Axis | Example values | Where it lives |
|------|----------------|----------------|
| Deck (art) | Classic RWS-style, Neon, Gothic | `DeckPack` (art set + card back). Usually tied to a Theme. |
| Interpretation tradition | RWS classic, Marseille, modern-psychological | `InterpretationPack` |
| Spread / layout | 1-card, 3-card, Celtic Cross, Horseshoe | `SpreadDefinition` |
| Rules | Reversals on/off, majors-only, clarifiers | `RuleSet` inside `ReadingType` |
| Reading type (product SKU) | "Past/Present/Future", "Love Triangle", "Daily Draw" | `ReadingType` (combines the above) |

Personas are **not** part of the tarot domain. A reading type can be performed by any persona. The persona changes *how* meanings are delivered, never *what* the cards mean.

## Example: the POC reading type

`packs/reading-types/three_card_ppf.json`

```json
{
  "id": "three_card_ppf",
  "version": 1,
  "displayName": "Past · Present · Future",
  "intents": ["general", "question"],
  "spread": {
    "id": "three_in_a_row",
    "positions": [
      { "id": "past",    "label": "The Past",    "meaningPrompt": "Influences and events that led here.",        "x": 0.2, "y": 0.5, "rotation": 0, "z": 0 },
      { "id": "present", "label": "The Present", "meaningPrompt": "The heart of the current situation.",          "x": 0.5, "y": 0.5, "rotation": 0, "z": 0 },
      { "id": "future",  "label": "The Future",  "meaningPrompt": "Where things are heading if nothing changes.", "x": 0.8, "y": 0.5, "rotation": 0, "z": 0 }
    ],
    "dealOrder": ["past", "present", "future"]
  },
  "rules": {
    "deckFilter": "all",
    "reversalsEnabled": true,
    "reversalProbability": 0.3,
    "orderEnforced": true,
    "clarifiers": { "maxCount": 1, "allowedAfter": "synthesis" }
  },
  "followUpPolicy": { "includedFollowUps": 2 },
  "defaultInterpretation": "rws.classic",
  "significance": "standard.v1"
}
```

The Celtic Cross (also in the POC) has 10 positions. Position `challenge` carries `"rotation": 90` and `"crossesPosition": "present"`. The **renderer and director need no code changes** to support it.

### POC reading catalog

| Reading type | Cards | Offered for | Notes |
|--------------|-------|-------------|-------|
| `single_card_clarity` | 1 | Quick questions, yes/no-style questions | The shortest and cheapest reading |
| `three_card_ppf` | 3 | General readings, most questions | The default spread |
| `celtic_cross` | 10 | Big, complex questions | Crossing card, two-column layout. The longest and most expensive reading. |

For a **general** reading the variant picks the spread. For a **question** reading the reader picks one from the catalog with the `select_spread` tool (see [04](04-ai-reader-director-protocol.md)), and the validator only accepts spreads the variant offers.

## Randomness and ritual (authenticity)

The user's gestures *really* affect which cards come up, but the outcome stays fair.

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant R as Ritual UI
    participant E as Reading Engine

    E->>E: Build deck from DeckPack + deckFilter
    R->>U: "Shuffle until it feels right"
    U->>R: Shuffle gesture (duration, intensity)
    R->>E: shuffle()
    E->>E: Fisher-Yates with SystemRandomNumberGenerator (CSPRNG)
    E->>E: Assign each card's orientation from reversalProbability
    R->>U: "Cut the deck"
    U->>R: Cut at chosen point
    R->>E: cut(at: index)
    E->>E: Rotate deck order at the cut index
    Note over E: Deck order is now fixed and stored in the session
    E-->>R: Ready. Each draw takes the top card.
```

- The **LLM never chooses cards.** It calls `draw_card(position)` and the engine returns the next card from the fixed deck.
- For "pick from the fan" rituals, the user's tap index selects from the shuffled deck. The pick is still random, but it is *their* card.
- The deck order is persisted in the session, so a recorded reading replays identically.

## Rules enforcement

Every flow tool call from the LLM goes through `RuleValidator` before it touches state:

| Check | Example rejection returned to the LLM as an error `tool_result` |
|-------|-----------------------------------------------------------------|
| Spread offered | `"'celtic_cross' is not offered in this reading. Offered: single_card_clarity, three_card_ppf."` |
| Position exists | `"Unknown position 'lover'. Valid: past, present, future."` |
| Deal order | `"Position 'future' cannot be drawn before 'present'."` |
| No duplicates | `"Position 'past' already holds The Tower (reversed)."` |
| Clarifier budget | `"No clarifier cards remain for this reading."` |
| Phase | `"Cards cannot be drawn during intake. Use request_ritual('shuffle') first."` |

The LLM sees the error and corrects itself. The user never sees a broken state.

## Significance engine

Significance is computed **on the device** for each drawn card and for the spread as a whole. It has two uses:

1. **Deterministic floor animations.** The client plays at least this level of special effect, even if the LLM forgets to ask for one.
2. **Context for the LLM.** The tool result tells the LLM that the card is important, so its performance can escalate.

### Card tiers (the `standard.v1` pack)

| Tier | Cards (examples) | Floor reveal style |
|------|------------------|--------------------|
| `fated` | Death, The Tower, The Devil, Wheel of Fortune, The Lovers | `dramatic` + signature effect (Tower: lightning, Death: veil sweep) |
| `luminous` | The Sun, The Star, The World, The Moon | `radiant` / `mystic` |
| `major` | All other Major Arcana | `dramatic` |
| `court` | Pages, Knights, Queens, Kings | `standard` + reader gaze cue |
| `pip` | Ace to Ten | `standard` (Aces get a small `spark`) |

Reversed cards add a modifier, for example the `inverted` shader tint.

### Spread patterns (computed after each draw)

- Majority Major Arcana ("fate is speaking loudly")
- Suit dominance, for example 2+ Cups ("matters of the heart")
- Repeated numbers (two Threes)
- All reversed, or no reversals
- Known pairings defined in the pack (The Lovers + Two of Cups, The Tower + The Star)

Patterns are returned in the `draw_card` tool result, so the LLM can weave them in ("*Two cups… the heart insists on being heard tonight*").

## Reading session state machine

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Intake: Begin (credit reserved)
    Intake --> Clarifying: question reading
    Intake --> Ritual: general reading
    Clarifying --> Ritual: question settled
    Ritual --> Dealing: shuffle + cut complete
    Dealing --> Revealing: all positions dealt face down
    Revealing --> Revealing: next card revealed + interpreted
    Revealing --> Synthesis: all cards revealed
    Synthesis --> FollowUp: end_reading called
    FollowUp --> FollowUp: question answered (budget left)
    FollowUp --> Closed: user leaves / budget spent
    Closed --> [*]: journal + reader memory saved

    Intake --> Failed: unrecoverable error
    Clarifying --> Failed
    Ritual --> Failed
    Dealing --> Failed
    Revealing --> Failed
    Synthesis --> Failed
    Failed --> [*]: credit released if not yet committed
```

- A **credit is reserved** on Begin. It is **committed when the second card is revealed** (for the single-card spread, when the synthesis is delivered). If the user quits or the reading fails before that, the credit is **released**. See [08](08-monetization.md).
- The phase is passed to the LLM through tool results and short mid-conversation system messages. The validator uses it to reject tools that are not allowed in the current phase.

## Card art and content sourcing

- **Placeholder art:** Pamela Colman Smith's 1909 Rider-Waite-Smith illustrations are in the public domain in the US (and in most jurisdictions now). Clean public-domain scans unblock engineering until the commissioned deck lands. Avoid the trademarked brand names associated with modern commercial editions.
- **POC and production:** an original, commissioned **painterly** 78-card deck (art direction decision A2) is a key differentiator. More decks per theme become an A/B variable. The `DeckPack` format makes each one a drop-in.
- **Meanings:** write our own structured corpus. A.E. Waite's *Pictorial Key to the Tarot* (1910, public domain) can seed it. The corpus is compact (~150–250 tokens per card per tradition). Only the drawn card's entry is sent to the LLM (in the `draw_card` result), not the whole corpus.
