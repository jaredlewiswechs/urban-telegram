import SwiftUI
import SwiftData

struct ConversationListView: View {
    @Environment(\.modelContext) private var context
    @Environment(InkEngine.self) private var engine
    @Query(sort: \Conversation.updatedAt, order: .reverse)
    private var conversations: [Conversation]
    @State private var searchText = ""
    @State private var selectedConversation: Conversation?
    @State private var showSettings = false

    var body: some View {
        NavigationSplitView {
            sidebar
                .navigationTitle("Ink")
                .searchable(text: $searchText, prompt: "Search conversations")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button(action: newConversation) {
                            Image(systemName: "square.and.pencil")
                        }
                    }
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gear")
                        }
                    }
                }
                .sheet(isPresented: $showSettings) {
                    NavigationStack {
                        SettingsView()
                    }
                }
        } detail: {
            if let conversation = selectedConversation {
                ConversationDetailView(conversation: conversation)
            } else {
                EmptyStateView()
            }
        }
    }

    @ViewBuilder
    private var sidebar: some View {
        if filteredConversations.isEmpty && searchText.isEmpty {
            ContentUnavailableView {
                Label("No Conversations", systemImage: "bubble.left.and.bubble.right")
            } description: {
                Text("Start a conversation")
            } actions: {
                Button("New Conversation", action: newConversation)
                    .buttonStyle(.borderedProminent)
            }
        } else if filteredConversations.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else {
            List(selection: $selectedConversation) {
                ForEach(sortedGroupKeys, id: \.self) { group in
                    if let items = groupedConversations[group], !items.isEmpty {
                        Section(group) {
                            ForEach(items) { conversation in
                                NavigationLink(value: conversation) {
                                    ConversationCell(conversation: conversation)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        deleteConversation(conversation)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var filteredConversations: [Conversation] {
        if searchText.isEmpty {
            return conversations
        }
        return conversations.filter { conversation in
            conversation.title.localizedCaseInsensitiveContains(searchText) ||
            conversation.messages.contains { message in
                message.content.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    private var groupedConversations: [String: [Conversation]] {
        DateGrouping.group(filteredConversations, by: \.updatedAt)
    }

    private var sortedGroupKeys: [String] {
        DateGrouping.sortedGroupKeys.filter { groupedConversations[$0] != nil }
    }

    private func newConversation() {
        let conversation = Conversation()
        context.insert(conversation)
        try? context.save()
        selectedConversation = conversation
    }

    private func deleteConversation(_ conversation: Conversation) {
        if selectedConversation?.id == conversation.id {
            selectedConversation = nil
        }
        context.delete(conversation)
        try? context.save()
    }
}

struct ConversationCell: View {
    let conversation: Conversation

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(conversation.title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text(conversation.updatedAt, style: .relative)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(conversation.preview)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 2)
    }
}
