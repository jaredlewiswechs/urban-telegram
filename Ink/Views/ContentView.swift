import SwiftUI
import FoundationModels

struct ContentView: View {
    @Environment(InkEngine.self) private var engine

    var body: some View {
        Group {
            if SystemLanguageModel.default.isAvailable {
                ConversationListView()
            } else {
                unavailableView
            }
        }
    }

    @ViewBuilder
    private var unavailableView: some View {
        let message: String = {
            switch SystemLanguageModel.default.availability {
            case .available:
                return ""
            case .unavailable(let reason):
                switch reason {
                case .appleIntelligenceNotEnabled:
                    return "Enable Apple Intelligence in Settings > Apple Intelligence & Siri to use Ink."
                case .deviceNotEligible:
                    return "Ink requires a device that supports Apple Intelligence."
                case .modelNotReady:
                    return "Apple Intelligence is preparing. Please try again shortly."
                @unknown default:
                    return "Apple Intelligence is currently unavailable."
                }
            @unknown default:
                return "Apple Intelligence is currently unavailable."
            }
        }()

        ContentUnavailableView {
            Label("Apple Intelligence Required", systemImage: "brain")
        } description: {
            Text(message)
        }
    }
}
