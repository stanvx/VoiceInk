import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - Availability

enum FoundationModelsAvailability: Equatable {
    case available
    case deviceNotEligible
    case appleIntelligenceNotEnabled
    case modelNotReady
    case unsupportedOS
    case unknown
}

// MARK: - Errors

enum FoundationModelsError: Error, LocalizedError {
    case unavailable(String)
    case generationFailed
    case systemPromptRequired
    case unsupportedOS

    var errorDescription: String? {
        switch self {
        case .unavailable(let reason):
            return "Apple On-Device AI is unavailable: \(reason)"
        case .generationFailed:
            return "Apple On-Device AI failed to generate a response."
        case .systemPromptRequired:
            return "A system prompt is required for enhancement."
        case .unsupportedOS:
            return "Apple On-Device AI requires macOS 26 or later."
        }
    }
}

// MARK: - Service

class FoundationModelsService {

    static func checkAvailability() -> FoundationModelsAvailability {
        #if canImport(FoundationModels)
        if #available(macOS 26, *) {
            switch SystemLanguageModel.default.availability {
            case .available:
                return .available
            case .unavailable(.deviceNotEligible):
                return .deviceNotEligible
            case .unavailable(.appleIntelligenceNotEnabled):
                return .appleIntelligenceNotEnabled
            case .unavailable(.modelNotReady):
                return .modelNotReady
            default:
                return .unknown
            }
        }
        #endif
        return .unsupportedOS
    }

    func enhance(_ text: String, withSystemPrompt systemPrompt: String?) async throws -> String {
        #if canImport(FoundationModels)
        if #available(macOS 26, *) {
            guard let systemPrompt = systemPrompt, !systemPrompt.isEmpty else {
                throw FoundationModelsError.systemPromptRequired
            }

            let availability = Self.checkAvailability()
            guard availability == .available else {
                switch availability {
                case .deviceNotEligible:
                    throw FoundationModelsError.unavailable("This device is not eligible for Apple Intelligence.")
                case .appleIntelligenceNotEnabled:
                    throw FoundationModelsError.unavailable("Apple Intelligence is not enabled. Please enable it in System Settings.")
                case .modelNotReady:
                    throw FoundationModelsError.unavailable("The on-device model is still loading. Please try again shortly.")
                default:
                    throw FoundationModelsError.unavailable("Apple On-Device AI is not available.")
                }
            }

            do {
                let session = LanguageModelSession(instructions: systemPrompt)
                let response = try await session.respond(to: text)
                return response.content
            } catch {
                throw FoundationModelsError.generationFailed
            }
        }
        #endif
        throw FoundationModelsError.unsupportedOS
    }
}
