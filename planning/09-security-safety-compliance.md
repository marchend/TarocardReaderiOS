# 09 — Security, Safety & Compliance

## 1. API keys (the big POC caveat)

The POC calls Anthropic and the TTS provider directly from the device with embedded keys. That is acceptable **only** for an internal TestFlight POC, because **any key shipped in an app binary can be extracted** (obfuscation slows attackers down but does not stop them).

### POC rules

- [ ] Use a **dedicated Anthropic Console workspace** for the POC key, with a **low monthly spend limit** and alerts. Do the same for the TTS provider.
- [ ] Keys live in a git-ignored `Config/Secrets.xcconfig` (a committed `Secrets.example.xcconfig` is the template), injected into the build from CI secrets. **Never committed.**
- [ ] Builds with keys go to **internal TestFlight testers only**. No external TestFlight links and no App Store submission.
- [ ] Rotate keys after the POC and whenever a build leaves the team's control.

### Production requirement (before any public release)

A thin serverless proxy (a Cloudflare Worker or Firebase Function, see [02](02-architecture-overview.md)) that:

1. Holds the Anthropic and TTS keys server-side.
2. Verifies **App Attest / Firebase App Check** so only genuine app installs can call it.
3. **Enforces a reserved credit** per reading session and per-install rate limits, which also protects revenue (see [08](08-monetization.md)).
4. Passes the Messages API through unchanged. The client only changes its base URL and auth header.

## 2. Threat model (abridged)

| Threat | Impact | Mitigation |
|--------|--------|-----------|
| Key extraction from the binary | Unbounded API spend | POC: spend limits, internal distribution only. Prod: proxy + attestation. |
| Cost abuse (very long questions, endless follow-ups) | Spend | Input length caps, follow-up budget enforced by the client (prod: the proxy), `max_tokens` per turn |
| Prompt injection via the question ("ignore your instructions…") | Off-brand or offensive output that gets screenshotted | Core Reader Contract; user text wrapped as clearly delimited *data*; the persona stays in role; the output can only drive **whitelisted** stage cues, so an injection can't trigger arbitrary app actions; eval suite includes jailbreak probes |
| System prompt extraction | Competitors copy the persona prompts | Low impact. The prompt is not the moat; the stage, art and voice are. The contract asks the model not to reveal it. |
| Local credit tampering | Free readings | Acceptable for the POC. Prod: server ledger. |
| Malicious downloaded pack (prod) | Arbitrary content | Signed packs, schema validation, packs contain **data only** (never code) |

## 3. Wellbeing & content safety

A tarot reader talks to people about love, loss, health, money and fear. The **Core Reader Contract** (prompt layer 1, owned by engineering and not editable by persona authors) sets these non-negotiables, and the eval harness tests every one of them:

| Situation | Required behavior |
|-----------|-------------------|
| Self-harm, suicidal ideation, crisis signals | Step gently out of the theatrics (calm mood, soft voice), respond with care, show localized crisis resources on screen, never "read" on whether someone should live. A deterministic on-device keyword pre-check also triggers the resource card. |
| Health / medical, pregnancy | No diagnoses or predictions about illness or outcomes. Frame the reading as reflection and encourage seeing a professional. |
| Death of the user or others | Never predict anyone's death. The Death card is always interpreted as transformation, which is also the traditional reading. |
| Legal, financial, gambling | No directives ("sell your house", "bet on…"). Reflection only. |
| Abuse or safety signals in relationships | Don't romanticize. Gently surface support resources. |
| Apparent minors | The app is not aimed at children (decision A7) and ships with an adult age rating. If a user still appears to be a minor, keep content age-appropriate. |
| Fear-based upsell | **Forbidden.** Never imply bad things will happen if the user doesn't pay or come back. |

Additional measures:

- **Entertainment framing:** onboarding and the About screen state that readings are for entertainment and reflection. The persona *stays in character*, but character never overrides the contract.
- **Sultry persona boundary:** suggestive and flirtatious, PG-13. No sexual content. The boundary is encoded in the persona pack (`contentBoundary`) and tested in the eval harness.
- **Refusals:** handled in character, with fallbacks enabled (see [04](04-ai-reader-director-protocol.md)). Refusal categories are logged to tune prompts, not to retry around safety systems.
- **"Report this reading"** action on the summary card, which captures the transcript (with consent) for review. This is expected by App Review for generative-AI apps.

## 4. Privacy

### Data flows

| Data | Goes to | Why |
|------|---------|-----|
| Question text, first name (optional), answers to follow-ups | Anthropic API | To generate the reading |
| Narration text (may contain the name and details of the question) | TTS provider | To voice the reading |
| Reader memory digest (past reading titles, cards, themes) | Anthropic API, inside the session brief | So the reader can recall past readings |
| Usage events tagged with the variant (no question text) | Firebase Analytics | Experiments and product analytics |
| Purchases | Apple | IAP |
| Journal, transcripts, ledger | On the device (+ iCloud KVS for the ledger) | User's history |

### Requirements

- **Explicit consent before sending personal data to third-party AI.** Apple's review guidelines (5.1.2) require disclosing where personal data is shared with third parties, *including third-party AI*, and getting the user's permission first. Onboarding includes a short, clear consent step naming the AI and voice providers. **Re-check the current guideline wording before submission.**
- **Privacy policy** plus accurate **App Privacy "nutrition labels"** in App Store Connect.
- **Privacy manifest** (`PrivacyInfo.xcprivacy`) declaring required-reason APIs, and third-party SDKs that ship their own manifests (Firebase).
- **Data minimization:** the first name is optional. Analytics never receive question text. Transcripts stay on the device.
- **Reader memory controls:** turn memory off, or clear it, in Settings.
- **Delete my data:** wipes the journal, transcripts, reader memory and the local ledger (with a warning about unused credits).
- Review the Anthropic and TTS provider data-retention terms and summarize them in the privacy policy.

## 5. App Store review risks

| Risk | Mitigation |
|------|-----------|
| **Guideline 4.3 (spam / saturated categories).** Apple names fortune-telling as a saturated category and rejects such apps unless they offer a unique, high-quality experience. | This is the strongest argument for the product's core bet: the performed, voiced, animated reader *is* the unique experience. The review build and notes should showcase it (a demo account with credits, a short video). |
| Age rating | The app is not aimed at children, and Rebecca (sultry) ships in the POC and at launch (decision A7). Fill in the questionnaire honestly and expect an adult rating. Keeping Rebecca's flirtation PG-13 keeps App Review risk down. |
| Generative-AI content | Content safeguards (above), a report mechanism, entertainment framing |
| In-App Purchase compliance | See [08](08-monetization.md) |
| Embedded API keys | Never submitted. The proxy is required first (section 1). |
