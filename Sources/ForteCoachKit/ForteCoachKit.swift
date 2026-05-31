import Foundation
import MLXLMCommon

/// On-device LLM text generation for Forte (FOR-345, Phase 2).
///
/// Host-agnostic: knows nothing about `ProgressionNarrator`/`NarrationContext`
/// (those are forte-ios types). It exposes a generic constrained text generator
/// that the host wraps in a `CoachTextGenerator` adapter. Runs a small MLX model
/// (Qwen2.5-0.5B-Instruct, 4-bit) entirely on device.
public enum ForteCoachKit {
    /// Default model: ~0.5B params, 4-bit quant (~280MB). Ample for the narrow
    /// rephrasing task and small enough for on-device download + inference.
    public static let defaultModelId = "mlx-community/Qwen2.5-0.5B-Instruct-4bit"

    /// MLX model configuration for the default model.
    public static func defaultConfiguration() -> ModelConfiguration {
        ModelConfiguration(id: defaultModelId)
    }
}
