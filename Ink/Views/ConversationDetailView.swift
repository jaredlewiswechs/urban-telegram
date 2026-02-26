import SwiftUI
import SwiftData

struct ConversationDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(InkEngine.self) private var engine
    @Bindable var conversation: Conversation
    @State private var messageText = ""
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        VStack(spacing: 0) {
            messageList
            InputBar(
                text: $messageText,
                isGenerating: engine.isGenerating,
                onSend: sendMessage
            )
        }
        .navigationTitle(conversation.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            engine.resetSession()
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage ?? "An error occurred.")
        }
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(conversation.sortedMessages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }

                    if engine.isGenerating {
                        if engine.streamingText.isEmpty {
                            TypingIndicator()
                                .id("typing")
                        } else {
                            StreamingBubble(text: engine.streamingText)
                                .id("streaming")
                        }
                    }
                }
                .padding(.vertical, 8)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: conversation.messages.count) {
                scrollToBottom(proxy: proxy)
            }
            .onChange(of: engine.streamingText) {
                if engine.isGenerating {
                    withAnimation(.easeOut(duration: 0.1)) {
                        proxy.scrollTo("streaming", anchor: .bottom)
                    }
                }
            }
        }
    }

    private func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messageText = ""

        Task {
            do {
                try await engine.send(message: text, in: conversation, context: context)
            } catch {
                if case InkError.generationFailed = error {
                    // Error already shown in conversation as assistant message
                } else {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        guard let lastMessage = conversation.sortedMessages.last else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(lastMessage.id, anchor: .bottom)
        }
    }
}

struct StreamingBubble: View {
    let text: String

    var body: some View {
        HStack {
            Text(text)
                .font(.body)
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .textSelection(.enabled)
            Spacer(minLength: 40)
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}
