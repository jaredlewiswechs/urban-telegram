import Foundation

enum InkError: LocalizedError {
    case modelUnavailable
    case generationFailed(String)
    case contextOverflow

    var errorDescription: String? {
        switch self {
        case .modelUnavailable:
            return "Apple Intelligence is not available on this device."
        case .generationFailed(let reason):
            return "Generation failed: \(reason)"
        case .contextOverflow:
            return "The conversation has exceeded the context window."
        }
    }
}
