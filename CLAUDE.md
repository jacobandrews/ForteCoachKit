# ForteCoachKit: agent brief

Read this first, whatever agent you are. `AGENTS.md` and `GEMINI.md` are symlinks to this file.

- **What:** Swift package for on-device LLM text generation: MLX running a small Qwen model, used to
  rephrase the progression engine's reasoning into coaching text. Host-agnostic, no Forte types.
- **Consumer:** built for `forte-ios`, through SPM **resolved from GitHub** (`jacobandrews/ForteCoachKit`), never from this
  folder. forte-ios has linked it and removed it again: read `forte-ios/project.yml` before assuming the app uses it.
- **Workspace:** read `../CLAUDE.md` (workspace brief: git workflow, access, handover log) too;
  Claude Code loads it on its own, other agents open it by hand.
- **Tracker:** Linear team FOR, shared with forte-ios. No Linear access: ask Mark for the ticket number.
- **Access:** `gh` for GitHub; without it commit locally and ask Mark to push. Repo wins over Notion.

## Commands and layout

`swift build` resolves and compiles the whole MLX dependency tree (slow, network on first run). No test target, and
inference only runs on Apple-silicon hardware: a green build proves compilation only. Swift tools 6.0; iOS 17, macOS 14.

```
Package.swift                                  library ForteCoachKit; mlx-swift-examples from 2.29.1 (MLXLLM, MLXLMCommon)
Sources/ForteCoachKit/ForteCoachKit.swift      namespace: defaultModelId, defaultConfiguration()
Sources/ForteCoachKit/MLXCoachGenerator.swift  the actor: warmUp(progress:), generate(system:user:), isReady, hasFailed
```

## Public API contract

- `MLXCoachGenerator` is an `actor`; `init(configuration:maxTokens:temperature:)` is cheap and loads nothing.
- **It never throws.** `warmUp` returns `false` and `generate` returns `nil` on any failure, so the host falls
  back to its own deterministic text. Keep that; `hasFailed` stops retries within a session.
- **Host-agnostic and on device.** No Forte types; the only network use is the first-run model download in `warmUp`.
- `ModelConfiguration` (from `MLXLMCommon`) is in public signatures, so a breaking MLX update breaks this API too.

## Release: how a change reaches forte-ios

1. Commit on a worktree branch (set the `README.md` install version to the tag you will cut), push, PR; Mark merges.
2. Annotated semver tag on the merged commit: `git tag -a X.Y.Z -m "release X.Y.Z"`, `git push origin X.Y.Z`.
3. On a forte-ios branch: set `ForteCoachKit` in `project.yml` (`url:` + `exactVersion:`), `xcodebuild -resolvePackageDependencies`.
4. No tag, no change in the app. Never move a tag. Full procedure: `/Developer/.claude/skills/spm-release/SKILL.md`.

## Gotchas (detail in `README.md`)

- **Metal toolchain:** the host's iOS build needs the separate Xcode component: `xcodebuild -downloadComponent MetalToolchain`.
- **`pow` shadowing:** swift-numerics (via MLX) shadows `pow` inside float-type extensions of any linking target: write `Foundation.pow(...)`.
- **Device only:** MLX does not run on the iOS Simulator; verify on a real device.
- `Package.resolved` is git-ignored: dependency versions are resolved by the host, from the `from:` floor.
