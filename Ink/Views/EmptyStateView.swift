import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Start a Conversation", systemImage: "bubble.left.and.text.bubble.right")
        } description: {
            Text("Select a conversation or create a new one.")
        }
    }
}
