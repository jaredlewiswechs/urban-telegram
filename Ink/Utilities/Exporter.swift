import Foundation
import SwiftData

struct ExportData: Codable {
    let app: String
    let version: String
    let exportedAt: Date
    let device: String
    let conversations: [ExportedConversation]
}

struct ExportedConversation: Codable {
    let id: String
    let title: String
    let createdAt: Date
    let updatedAt: Date
    let systemPrompt: String?
    let messages: [ExportedMessage]
}

struct ExportedMessage: Codable {
    let role: String
    let content: String
    let timestamp: Date
}

enum Exporter {
    static func export(conversations: [Conversation]) throws -> Data {
        let exported = ExportData(
            app: "Ink",
            version: "1.0",
            exportedAt: Date(),
            device: deviceName(),
            conversations: conversations.map { conversation in
                ExportedConversation(
                    id: conversation.id.uuidString,
                    title: conversation.title,
                    createdAt: conversation.createdAt,
                    updatedAt: conversation.updatedAt,
                    systemPrompt: conversation.systemPrompt,
                    messages: conversation.sortedMessages.map { message in
                        ExportedMessage(
                            role: message.role.rawValue,
                            content: message.content,
                            timestamp: message.timestamp
                        )
                    }
                )
            }
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(exported)
    }

    private static func deviceName() -> String {
        #if os(iOS)
        return "iPhone"
        #elseif os(macOS)
        return "Mac"
        #else
        return "Apple Device"
        #endif
    }
}
