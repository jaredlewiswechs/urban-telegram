import SwiftUI
import SwiftData

@main
struct InkApp: App {
    @State private var engine = InkEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(engine)
        }
        .modelContainer(for: [Conversation.self, Message.self])
    }
}
