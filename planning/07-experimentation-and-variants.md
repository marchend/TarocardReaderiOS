# 07 — Experimentation & Variant System

Goal: A/B test app names, visual styles, personas, voices, reading types, LLM settings and paywalls **without shipping a new build**, and attribute every metric to the exact combination a user saw.

## Core concept: the Experience Variant

An **Experience Variant** is a small manifest that *composes packs*. Packs are the unit of content; variants are the unit of experimentation.

```mermaid
flowchart TB
    EV[Experience Variant<br/>exp_gothic_vesper_v2]
    EV --> BR[Brand pack<br/>in-app name, logo, splash, tagline]
    EV --> TH[Theme pack<br/>palette, type, table, backdrop, music, FX]
    EV --> DK[Deck pack<br/>card art + back]
    EV --> PE[Persona pack<br/>prompt layer, avatar, voice, expressions,<br/>canned lines, signature FX]
    EV --> RC[Reading catalog<br/>which reading types are offered]
    EV --> IP[Interpretation pack<br/>tradition]
    EV --> MC[Model config<br/>model, effort, length budget]
    EV --> PW[Paywall config<br/>products, layout, copy, free readings]
```

```json
{
  "id": "exp_gothic_vesper_v2",
  "schemaVersion": 1,
  "brand": "brand_midnight_parlour",
  "theme": "gothic_velvet",
  "deck": "rws_classic_gilded",
  "persona": "madame_vesper",
  "readingCatalog": ["three_card_ppf"],
  "interpretation": "rws.classic",
  "modelConfig": { "model": "claude-opus-5-5", "effort": "low", "maxSpokenWords": 1600 },
  "voiceConfig": { "provider": "elevenlabs", "modelTier": "expressive" },
  "paywall": "pw_packs_first_v1",
  "freeReadings": 1
}
```

All packs are **validated at load time** against JSON Schemas in `PackKit` (missing assets, unknown cue names, a Rive contract mismatch). If a variant fails validation it falls back to the default variant and logs `variant_invalid`, so a bad config never produces a broken app.

## Variant assignment

```mermaid
sequenceDiagram
    autonumber
    participant App
    participant VR as Variant Resolver
    participant RC as Remote Config (Firebase)
    participant PS as Pack Store
    participant AN as Analytics

    App->>VR: resolve() at launch
    VR->>VR: Load persisted assignment (sticky per install)
    alt first launch
        VR->>RC: fetch (timeout ~1.5 s, behind the splash)
        RC-->>VR: experience_variant_id, paywall_variant, ...
    else returning user
        VR->>RC: fetch in background, apply on NEXT launch
    end
    VR->>PS: load + validate packs for variant
    PS-->>VR: OK / invalid -> default variant
    VR->>AN: set user properties (variant ids, pack versions)
    VR-->>App: ResolvedExperience
```

- **Sticky:** a user stays in their variant across sessions. Changing persona or brand mid-relationship would confuse the user and pollute the data.
- **No flicker:** first-launch assignment happens behind the splash. Later config changes apply on the next cold launch.
- **Orthogonal parameters:** `experience_variant_id` (the creative bundle) is separate from `paywall_variant` and `model_config_variant`, so the business and quality tests can run independently of the creative tests.
- **Debug override:** a hidden menu in debug and TestFlight builds forces any variant or pack combination, and shows the active assignment.

## What can be tested where

Some things can only be tested **outside the app binary**. This matters most for the app name.

| What | In-app (Remote Config) | App Store | Notes |
|------|-----------------------|-----------|-------|
| Persona (humorous / serious / sultry) | ✅ | | Core test. Persona drives prompt, avatar, voice and FX together. |
| Visual theme, deck art | ✅ | Screenshots via PPO | |
| Voice / TTS provider / tier | ✅ | | |
| LLM model, effort, length | ✅ | | Watch quality guardrails and cost per reading |
| Paywall, pricing presentation, free readings | ✅ | | Prices themselves are set per product in App Store Connect |
| Reading catalog | ✅ | | |
| **In-app brand name** (splash, parlour sign) | ✅ | | Does *not* change the home-screen name |
| **Home-screen app name** | ❌ | ❌ | Fixed per build (`CFBundleDisplayName`) |
| **App Store name** | ❌ | ❌ Not testable through Product Page Optimization | Test names **before launch** (see below) |
| App icon | ⚠️ Alternate icons exist, but switching shows a system alert | ✅ Product Page Optimization (icon, screenshots, previews) | |
| Positioning / audience messaging | | ✅ Custom Product Pages linked from ads | |

### Recommended approach to testing the app name

1. **Pre-launch:** run small paid-social campaigns or landing-page "fake door" tests with different names and creative, and measure click-through and sign-up rates. This is cheap and fast.
2. **At launch:** pick the winning name. Use App Store **Product Page Optimization** to test icon and screenshots that express each *brand angle*, and **Custom Product Pages** for ad campaigns aimed at different audiences (fun vs. spiritual vs. romantic).
3. **In-app:** brand-pack variants test the *experience* brand (the parlour's name, the reader's billing). Keep it consistent with the store name to avoid confusion.
4. **Radical divergence** (for example a completely different brand for the sultry persona) is better tested as a **separate app listing** later, which the pack architecture makes cheap.

## Analytics: events and metrics

Every event carries the **variant context** (variant id + pack ids/versions + app version) as user properties, so any metric can be broken down by variant.

### Core event taxonomy (POC)

| Event | Key parameters |
|-------|---------------|
| `app_open` | cold/warm |
| `reading_started` | reading_type, intent (general/question), is_free |
| `ritual_completed` | kind, duration_s |
| `card_revealed` | position, card_id, tier, reveal_style, llm_style_vs_floor |
| `reading_completed` | duration_s, turns, follow_ups_used |
| `reading_failed` | phase, reason (network / refusal / invalid_tools / tts) |
| `follow_up_asked` | index |
| `perf_gap` | max_silent_gap_ms, ttfa_ms (time to first audio) |
| `cost_sample` | input_tokens, cached_tokens, output_tokens, tts_chars, est_cost_usd |
| `paywall_viewed` / `purchase_started` / `purchase_completed` | paywall_variant, product_id |
| `reading_rated` | stars (1–5), persona |
| `summary_shared` | (post-POC) |

### Decision metrics per test type

| Test | Primary metric | Guardrails |
|------|----------------|-----------|
| Persona / theme / brand | Reading completion → paid conversion; D7 retention | Rating, failure rate, cost per reading |
| Model config | Reading rating, completion | Cost per reading, time to first audio, cue validity |
| Voice tier | Reading rating, completion | TTS cost per reading |
| Paywall | Revenue per install (D7/D30) | Refund rate, rating |

## Keeping combinations under control

Packs make it easy to create huge numbers of combinations. Rules of thumb:

- Test **curated bundles** (a coherent persona + theme + voice + brand) rather than a full factorial. The persona and its look must feel like one character.
- Run **at most 2–3 concurrent experiments** on orthogonal parameters until volume supports more.
- Each persona/reading-type combination is its own prompt-cache prefix and needs its own eval-harness pass. Count that as part of the cost of each new arm.

## Pack delivery

| Stage | Delivery |
|-------|----------|
| POC | All packs bundled in the app. Remote Config only *selects* between them. |
| Production v1 | Bundled defaults + downloadable packs (Apple Background Assets or a CDN), signed and versioned, validated before activation. New personas ship without App Review, **as long as they only use capabilities already in the binary** (new content, not new code). |
