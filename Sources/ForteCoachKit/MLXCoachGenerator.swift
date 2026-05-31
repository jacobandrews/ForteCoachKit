import Foundation
import MLXLLM
import MLXLMCommon

/// On-device text generator backed by a small MLX model (Qwen2.5-0.5B by
/// default). Host-agnostic — forte-ios wraps it behind its `CoachTextGenerator`
/// protocol.
///
/// An `actor` because it owns the loaded `ModelContainer` and must serialise
/// inference. The expensive `loadContainer` (first-run download + load) runs once
/// and is cached; each `generate` spins a cheap one-shot `ChatSession` over the
/// container so a per-call system prompt never bleeds state between calls
/// (`ChatSession.respond` resets to a single user message each call).
public actor MLXCoachGenerator {

    private let configuration: ModelConfiguration
    private let maxTokens: Int
    private let temperature: Float

    private var container: ModelContainer?
    private var loadFailed = false

    public init(
        configuration: ModelConfiguration = ForteCoachKit.defaultConfiguration(),
        maxTokens: Int = 120,
        temperature: Float = 0.4
    ) {
        self.configuration = configuration
        self.maxTokens = maxTokens
        self.temperature = temperature
    }

    /// True once the model is loaded and ready to generate.
    public var isReady: Bool { container != nil }

    /// `true` if a previous load attempt failed — the host should stay on the
    /// template narrator and not keep retrying within a session.
    public var hasFailed: Bool { loadFailed }

    /// Download (first run) + load the model. Idempotent; safe to call again.
    /// `progress` reports the download fraction in `0...1`. Returns `false` if
    /// loading failed (caller falls back to the template).
    @discardableResult
    public func warmUp(progress: (@Sendable (Double) -> Void)? = nil) async -> Bool {
        if container != nil { return true }
        if loadFailed { return false }
        do {
            container = try await LLMModelFactory.shared.loadContainer(
                configuration: configuration
            ) { p in progress?(p.fractionCompleted) }
            return true
        } catch {
            loadFailed = true
            return false
        }
    }

    /// Generate a response to `user` under the `system` instruction. Returns
    /// `nil` on any failure (not loaded, inference error) so the host falls back
    /// to its deterministic template.
    public func generate(system: String, user: String) async -> String? {
        guard await warmUp() else { return nil }
        guard let container else { return nil }
        var params = GenerateParameters()
        params.maxTokens = maxTokens
        params.temperature = temperature
        do {
            let session = ChatSession(
                container, instructions: system, generateParameters: params)
            return try await session.respond(to: user)
        } catch {
            return nil
        }
    }
}
