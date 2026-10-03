# Development

## Description

Source-only previews, offline regressions and a copyable Orbit-Games Quiz companion example.

## Purpose

Keep test fixtures and author tooling out of runtime modules and published addons.

## Implementation

`Preview.lua` loads last inside the TOC's `@do-not-package@` block. `/ogdev games` supplies deterministic discovery listings through the shared setup shell; `/ogdev toasts` exercises the actual Quiz streak renderer and sound queue; `/ogdev off` cancels every preview. These commands are silent: the browser or toast HUD is their feedback, and an unavailable or unknown request leaves the current visual state unchanged.

[Tests](Tests/README.md) execute the production TOC in mocked Lua 5.1 runtimes. Install `python -m pip install -r Dev/Tests/requirements.txt`, then run `python -B -u Dev/Tests/run.py` and `stylua --check --output-format Summary .` from the addon root. [Examples](Examples/README.md) demonstrates `OrbitGames.Quiz:RegisterPack`.

## Gotchas

- The entire `Dev` folder is excluded by `.pkgmeta`; the TOC block independently removes the preview entry.
- Preview data never enters discovery packets, active sessions or SavedVariables.
- Source-only commands must not add a chat-frame output path that the packaged runtime does not have.
- Quiz toast previews refuse live membership and end through the renderer's queue-drained callback.
- The companion example is copied into an author's own project and depends on Orbit-Games; it is not a pack-submission workflow.
- Offline checks cannot certify rendered pixels, live realm delivery or SavedVariables disk timing.

## References

- [Quickstart](../Docs/QUICKSTART.md), [release packaging](../.github/workflows/README.md), [shared UI](../UI/README.md) and [Quiz mode](../Modes/Quiz/README.md).
