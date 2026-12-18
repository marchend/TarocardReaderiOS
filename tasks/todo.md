# Task: Architecture + POC roadmap planning docs

Goal: a `planning/` folder of Markdown docs with Mermaid diagrams that lays out the architecture and the epic-level roadmap to a working POC, committed to the repo.

- [x] Read the current Claude API constraints that shape the design (tool use, streaming, Opus 5.5 behaviour, caching, refusals)
- [x] Product vision, pillars, POC scope (`planning/01-product-vision.md`)
- [x] System architecture, modules, deployment (`planning/02-architecture-overview.md`)
- [x] Tarot domain + data-driven reading engine (`planning/03-tarot-domain-and-reading-engine.md`)
- [x] AI Reader "Director" protocol: tools, stage-direction markup, prompts (`planning/04-ai-reader-director-protocol.md`)
- [x] Stage, animation, effects, reader avatar (`planning/05-stage-animation-and-effects.md`)
- [x] Voice / TTS pipeline + sync (`planning/06-voice-and-audio.md`)
- [x] Experimentation + variant system (`planning/07-experimentation-and-variants.md`)
- [x] Monetization (`planning/08-monetization.md`)
- [x] Security, safety, App Store compliance (`planning/09-security-safety-compliance.md`)
- [x] Roadmap + epics (`planning/10-roadmap-and-epics.md`)
- [x] Decisions log + open questions (`planning/11-decisions-and-open-questions.md`)
- [x] Index (`planning/README.md`)
- [x] Validate every Mermaid diagram renders (mermaid-cli)
- [x] Commit

## Review

See the commit message and `planning/README.md`. All Mermaid blocks were rendered with `@mermaid-js/mermaid-cli` to confirm they parse.

---

# Task: Apply product-owner answers + Jira backlog (2026-12-18)

- [x] Push planning docs to origin/main
- [x] Propagate answers A1–A10 through planning docs (personas, 3 spreads + `select_spread`, reader memory, credit commit at 2nd reveal, captions-only, subscription parked, adult rating, polish-over-reach devices)
- [x] Author backlog as data: `planning/jira/backlog.json` (15 epics, 124 stories, incl. C1-02 art/audio asset list)
- [x] `planning/jira/jira_backlog.py`: render Markdown, check credentials, idempotent create (epics → stories with parent links, story points if the field exists)
- [x] Render `planning/12-backlog.md`; re-validate all Mermaid diagrams
- [x] Create issues in Jira project AIT (AIT-1..AIT-139: 15 epics, 124 stories; points kept in descriptions, no points field on the project)

## Review

Dry run and payload validation pass locally (all 124 Atlassian Document Format descriptions build). The live `create` has not run yet. It needs an Atlassian API token, which the user puts in `~/.config/ait-jira/credentials.env`.
