# ForteCoachKit

On-device LLM text generation for Forte (FOR-345, Phase 2 of engine-decision narration).

Host-agnostic: it knows nothing about Forte's `ProgressionNarrator` / `NarrationContext`. It exposes a small, constrained text generator that the host app wraps behind a protocol of its own. Everything runs **on device** — no network at inference time, no data leaves the phone.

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

[`mlx-swift-examples`](https://github.com/ml-explore/mlx-swift-examples) (`MLXLLM` + `MLXLMCommon`), which pulls `mlx-swift`, `swift-transformers`, `swift-jinja`. Requires Apple Silicon (real iOS device or Apple-Silicon Mac); MLX inference does **not** run on the iOS Simulator.

## Install

```swift
.package(url: "https://github.com/jacobandrews/ForteCoachKit.git", from: "0.1.0")
```

The package has its own GitHub repo and annotated semver tags. A host declares it by URL and version (in forte-ios: `project.yml`, `url:` + `exactVersion:`), never as a local `path:` dependency. forte-ios integrated `0.1.0` this way and later removed the narrator again, so its `main` does not declare the package; the repo stays as it is so the integration can be restored.

## Gotchas for the host app

- **Metal toolchain.** MLX compiles Metal shaders in the iOS build. The Metal toolchain is a separate Xcode component (since Xcode 26); without it the build fails with `cannot execute tool 'metal' due to missing Metal Toolchain`. Install it once per machine, CI included: `xcodebuild -downloadComponent MetalToolchain` (about 700 MB).
- **`pow` gets shadowed.** MLX pulls in swift-numerics, whose static `Double.pow` wins member lookup inside any `extension Double` / `Float` / `CGFloat` in a target that links this package. A bare `pow(x, y)` there fails with `static member 'pow' cannot be used on instance`. Write `Foundation.pow(x, y)`. The same can happen to `exp`, `log`, `sqrt`, `sin` and friends.
- **Device only.** MLX inference needs Metal on Apple silicon and does not run on the iOS Simulator. Verify on a real device.
- **Size.** MLX adds roughly 28 MB to the installed app. The model (~280 MB) is not in the binary: it is downloaded at runtime on the first `warmUp`.
