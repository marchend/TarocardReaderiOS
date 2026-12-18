# 08 — Monetization

## Model: one currency, three ways to get it

Everything is priced in **Readings**. Each purchase type grants Readings, and starting a reading spends one. This keeps the paywall, the ledger and the experiments simple, and lets us test single readings vs. packs vs. subscriptions without changing reading logic.

| Product | StoreKit type | Grants | Notes |
|---------|---------------|--------|-------|
| Single reading | Consumable | 1 Reading | Impulse purchase after the free reading |
| Pack (5 / 10) | Consumable | 5 / 10 Readings | Per-reading discount |
| Monthly subscription | Auto-renewable | N Readings per period + perks | **Parked** until the POC produces cost-per-reading data (decision A5). A fair-use cap, not "unlimited". |
| Captions-only reading (candidate) | Consumable | 1 captions-only Reading | A cheaper tier without voice (decision A8). Price set once the TTS cost share is known. |
| Free reading(s) | — | 1 on first install (variant-controlled) | Try before you buy |

Follow-up questions are included per reading (`followUpPolicy.includedFollowUps`). Whether the 10-card Celtic Cross costs more than one Reading is decided once the POC has cost data per spread.

### Pricing hypotheses (to be validated, not decided)

Price points depend on measured cost per reading (LLM + TTS, see [04](04-ai-reader-director-protocol.md) and [06](06-voice-and-audio.md)) after Apple's 15–30% commission. The POC's job is to produce the cost number. Starting hypotheses for paywall tests:

| Product | Hypothesis price | Effective per reading |
|---------|------------------|-----------------------|
| Single | $2.99 | $2.99 |
| 5-pack | $9.99 | $2.00 |
| Subscription (30/month) | $9.99 / month | ≤ $0.33 if fully used. Model typical use, not maximum use. |

## Entitlements and the credit ledger

```mermaid
flowchart LR
    SK[StoreKit 2<br/>Transaction.updates<br/>currentEntitlements] --> ES[Entitlement Service]
    FR[Free reading grant<br/>variant-controlled] --> ES
    ES --> L[(Credit Ledger<br/>append-only, SwiftData)]
    L --> M[iCloud KVS mirror<br/>+ Keychain checksum]
    ES --> Q{canStartReading?}
    Q -->|yes| RS[Reading Session<br/>reserve credit]
    Q -->|no| PW[Paywall<br/>variant-driven]
```

### Ledger entries (append-only; the balance is derived)

| Entry | When | Idempotency key |
|-------|------|-----------------|
| `grant.purchase` | Consumable transaction verified (StoreKit 2 JWS) | `transaction.id` |
| `grant.subscription_period` | A new subscription period is detected | `originalTransactionId + periodStart` |
| `grant.free` | First launch (variant) | `install_id` |
| `reserve` | Reading begins | `session_id` |
| `commit` | Second card revealed (single-card spread: synthesis delivered) | `session_id` |
| `release` | The user quits or the reading fails before the commit point | `session_id` |

A transaction is `finish()`-ed **only after** its grant is written to the ledger. That way an app crash between purchase and grant is recovered by `Transaction.updates` on the next launch.

### The credit lifecycle within a reading

```mermaid
stateDiagram-v2
    [*] --> Available
    Available --> Reserved: reading_started
    Reserved --> Spent: second card revealed
    Reserved --> Available: quit or failure before the second reveal (released)
    Spent --> [*]
```

**Decision A4:** a reading counts once the second card is revealed. A single-card reading counts when its synthesis is delivered. This stops users fishing for a good first card for free, and stays fair to someone who leaves right away or hits an error.

## No-backend trade-offs (POC) and the production path

| Concern | POC (device only) | Production |
|---------|-------------------|------------|
| Receipt validation | StoreKit 2 verifies the transaction signature on the device | RevenueCat (managed) or the key proxy validates server-side |
| Consumable balance integrity | Local ledger + Keychain checksum. A jailbroken device could tamper with it, which is acceptable for a POC. | The server-side ledger lives next to the LLM proxy. The **proxy refuses LLM calls without a reserved credit**, which protects the key and revenue in one place. |
| Balance across devices / reinstall | iCloud KVS mirror (best effort) | Server ledger keyed to an App Store account token / anonymous user id |
| Subscription status | `Transaction.currentEntitlements` | RevenueCat entitlements + webhooks |
| Paywall experiments | Remote Config `paywall_variant` | RevenueCat Paywalls/Experiments, or keep Remote Config |

**Recommendation:** in the POC, use StoreKit 2 directly behind a `StoreGateway` protocol (a fast, free and complete sandbox with an Xcode StoreKit configuration file). Before public launch, move to RevenueCat behind the same protocol and enforce credits at the proxy (see [09](09-security-safety-compliance.md)).

## App Store rules to respect

- Digital content (readings) **must** be sold through In-App Purchase. Rules on external purchase links differ by region and have changed recently, so check the current guidelines before using one. The POC uses In-App Purchase only.
- Subscriptions need clear terms on the paywall (price, period, what's included, auto-renewal, links to Terms and Privacy).
- "Restore Purchases" must exist. It restores subscriptions. Consumables are not restorable by Apple's design, so say so clearly on the paywall.
- Don't hide the price or use countdown pressure tactics. App Review and user trust both punish dark patterns.

## Paywall placement (variant-controlled)

- **After the free reading's summary card.** This is peak delight, and the most natural moment to sell.
- **When tapping Begin with no credits.**
- **An in-persona sales pitch** (post-POC experiment): the reader offers a "deeper reading" in character. This is powerful but must stay clearly honest and must never imply bad fortune if the user doesn't buy (see [09](09-security-safety-compliance.md)).
