# ForteCoachKit

On-device LLM text generation for Forte (FOR-345, Phase 2 of engine-decision narration).

Host-agnostic: it knows nothing about Forte's `ProgressionNarrator` / `NarrationContext`. It exposes a small, constrained text generator that forte-ios wraps behind its own `CoachTextGenerator` protocol. Everything runs **on device** — no network at inference time, no data leaves the phone.

## What it does

`MLXCoachGenerator` (an `actor`) loads a small MLX model and generates short text:

```swift
let engine = MLXCoachGenerator()                 // cheap — no load yet
await engine.warmUp { fraction in … }            // download (first run) + load
let text = await engine.generate(system: "…", user: "…")  // nil on any failure
```

- `warmUp()` downloads (first run) + loads the model; idempotent; reports download progress `0...1`.
- `generate(system:user:)` runs a one-shot `ChatSession` over the loaded model and returns the reply, or `nil` on any failure so the host falls back to its deterministic template.
- `hasFailed` lets the host stop retrying within a session.

## Model

Default: [`mlx-community/Qwen2.5-0.5B-Instruct-4bit`](https://huggingface.co/mlx-community/Qwen2.5-0.5B-Instruct-4bit) — ~0.5B params, 4-bit (~280 MB). Ample for constrained rephrasing, small enough for on-device download + inference. Override via `MLXCoachGenerator(configuration:)`.

Downloaded from the Hugging Face Hub on first `warmUp` into the app's cache (via `swift-transformers`' `HubApi`, used internally by MLX).

## Dependencies

[`mlx-swift-examples`](https://github.com/ml-explore/mlx-swift-examples) (`MLXLLM` + `MLXLMCommon`), which pulls `mlx-swift`, `swift-transformers`, `swift-jinja`. Requires Apple Silicon (real iОS device or Apple-Silicon Mac); MLX inference does **not** run on the iOS Simulator.

## Status

Local-path SPM dependency of forte-ios during development. Productionize per workspace §3 (own GitHub repo + annotated semver tag, switch the host `project.yml` from `path:` to `url:` + version) before shipping.
