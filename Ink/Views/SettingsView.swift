import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var conversations: [Conversation]
    @AppStorage("systemPrompt") private var systemPrompt = ""
    @AppStorage("responseStyle") private var responseStyle: Double = 0.5
    @State private var showDeleteConfirmation = false
    @State private var showExportSheet = false
    @State private var exportURL: URL?

    var body: some View {
        Form {
            Section("AI Behavior") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("System Prompt")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $systemPrompt)
                        .frame(minHeight: 80)
                        .font(.body)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Response Style")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Text("Focused")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Slider(value: $responseStyle, in: 0...1)
                        Text("Creative")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Conversations") {
                LabeledContent("Count", value: "\(conversations.count)")
                LabeledContent("Messages", value: "\(totalMessages)")

                Button("Export All Conversations") {
                    exportConversations()
                }

                Button("Delete All Conversations", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }

            Section("About") {
                LabeledContent("Version", value: "1.0")
                Text("All conversations are stored on this device. Nothing is sent to any server, ever.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        .confirmationDialog(
            "Delete all conversations?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All", role: .destructive) {
                deleteAllConversations()
            }
        } message: {
            Text("This can't be undone.")
        }
        .sheet(isPresented: $showExportSheet) {
            if let url = exportURL {
                ShareSheet(url: url)
            }
        }
    }

    private var totalMessages: Int {
        conversations.reduce(0) { $0 + $1.messages.count }
    }

    private func exportConversations() {
        do {
            let data = try Exporter.export(conversations: conversations)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Ink-Export.json")
            try data.write(to: url)
            exportURL = url
            showExportSheet = true
        } catch {
            // Export failed silently
        }
    }

    private func deleteAllConversations() {
        for conversation in conversations {
            context.delete(conversation)
        }
        try? context.save()
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
