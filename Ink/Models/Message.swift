import Foundation
import SwiftData

@Model
final class Message {
    var id: UUID
    var content: String
    var roleRawValue: String
    var timestamp: Date
    var conversation: Conversation?

    var role: MessageRole {
        get { MessageRole(rawValue: roleRawValue) ?? .user }
        set { roleRawValue = newValue.rawValue }
    }

    init(content: String, role: MessageRole) {
        self.id = UUID()
        self.content = content
        self.roleRawValue = role.rawValue
        self.timestamp = Date()
    }
}

enum MessageRole: String, Codable, Sendable {
    case user
    case assistant
    case system
}
