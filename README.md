# Tarot Reader (working title)

An iOS app where an AI psychic gives tarot readings. Plans, architecture and the POC backlog are in [`planning/`](planning/README.md).

## Getting started

Requirements: Xcode 26+, [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`). Optional: `xcbeautify` for tidier build output.

```bash
cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig   # then fill in your keys
make project                                                  # generates TarotReader.xcodeproj
open TarotReader.xcodeproj
```

`TarotReader.xcodeproj` is generated from `project.yml` and git-ignored. Run `make project` again after adding files or changing `project.yml`.

A debug build stops at launch with setup instructions if a key in `Secrets.xcconfig` is missing.

## Layout

| Path | What |
|------|------|
| `App/` | The app target: composition root only |
| `Packages/ReaderKit/` | One local package, one module per area (see [architecture](planning/02-architecture-overview.md#module--package-structure)) |
| `Config/` | Build settings. `Secrets.xcconfig` is git-ignored |
| `scripts/check-layering.sh` | Fails if `TarotDomain`, `PackKit` or `DirectorKit` import a UI framework |

## Commands

| Command | Does |
|---------|------|
| `make ci` | Everything a pull request must pass: lint, layering, build, tests |
| `make test` | All package tests on the first available iPhone simulator |
| `make format` | Rewrites Swift files with `swift format` |

To test one module: `cd Packages/ReaderKit && xcodebuild test -scheme ReaderKit-Package -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:CoreKitTests`.

## Secrets

Never commit keys. Locally they live in `Config/Secrets.xcconfig`. In CI they come from GitHub repository secrets, and the workflow writes `Secrets.xcconfig` at build time. Every pull request runs a gitleaks scan.

For the POC, the Anthropic key ships inside the app. Production moves it behind a key proxy ([planning/09](planning/09-security-safety-compliance.md)).

## CI

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`. Failures show up as annotations on the pull request, and the `.xcresult` bundle is attached as an artifact.

Repository secrets: `ANTHROPIC_API_KEY`, `ELEVENLABS_API_KEY`.

## TestFlight

`.github/workflows/testflight.yml` uploads every `main` build for internal testing only. The build number is the workflow run number. The workflow is off until you finish this setup:

1. In App Store Connect, create the app record with bundle id `com.marchend.tarotreader` (set in `Config/Base.xcconfig`).
2. In App Store Connect, go to Users and Access → Integrations, and create a Team API key with the App Manager role.
3. In GitHub, add these repository secrets:
   - `ASC_KEY_ID`
   - `ASC_ISSUER_ID`
   - `ASC_KEY_P8` (the full contents of the `.p8` file)
4. In GitHub, add these repository variables:
   - `APPLE_TEAM_ID`
   - `TESTFLIGHT_ENABLED` = `true`
5. In TestFlight, create an internal testing group with automatic distribution, and add yourself to it.
