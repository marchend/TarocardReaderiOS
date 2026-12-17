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
