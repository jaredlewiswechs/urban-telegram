import Foundation
import SwiftData
import FoundationModels
import Observation

@MainActor
@Observable
final class InkEngine {
    private(set) var isGenerating: Bool = false
    private(set) var streamingText: String = ""

    private var session: LanguageModelSession?

    var modelAvailability: SystemLanguageModel.Availability {
        SystemLanguageModel.default.availability
    }

    var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    static let defaultSystemPrompt = """
        You are a helpful, thoughtful assistant. Be concise but thorough. \
        When explaining concepts, use clear language. When asked for opinions, \
        be balanced. When uncertain, say so. Format responses with markdown \
        when it aids readability. Do not use emoji unless the user does first.
        """

    func createSession(systemPrompt: String? = nil) {
        let instructions = systemPrompt?.isEmpty == false ? systemPrompt! : Self.defaultSystemPrompt
        session = LanguageModelSession(instructions: instructions)
    }

    @discardableResult
    func send(
        message: String,
        in conversation: Conversation,
        context: ModelContext
    ) async throws -> String {
        guard isAvailable else {
            throw InkError.modelUnavailable
        }

        if session == nil {
            createSession(systemPrompt: conversation.systemPrompt)
        }

        let userMessage = Message(content: message, role: .user)
        conversation.messages.append(userMessage)
        conversation.updatedAt = Date()
        try context.save()

        isGenerating = true
        streamingText = ""
        defer {
            isGenerating = false
            streamingText = ""
        }

        guard let session else {
            throw InkError.modelUnavailable
        }

        do {
            let stream = session.streamResponse(to: message)
            for try await partial in stream {
                streamingText = partial.content
            }
        } catch {
            let errorMessage = handleGenerationError(error)
            let assistantMessage = Message(content: errorMessage, role: .assistant)
            conversation.messages.append(assistantMessage)
            conversation.updatedAt = Date()
            try context.save()
            throw InkError.generationFailed(errorMessage)
        }

        let responseText = streamingText
        let assistantMessage = Message(content: responseText, role: .assistant)
        conversation.messages.append(assistantMessage)
        conversation.updatedAt = Date()

        if conversation.messages.count <= 2 && conversation.title == "New Conversation" {
            let generatedTitle = await generateTitle(from: message)
            conversation.title = generatedTitle
        }

        try context.save()
        return responseText
    }

    private func generateTitle(from question: String) async -> String {
        do {
            let titleSession = LanguageModelSession(
                instructions: "Generate a 2-5 word title for a conversation. Reply with only the title, nothing else."
            )
            let response = try await titleSession.respond(to: question)
            let title = response.content
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\"", with: "")
            return String(title.prefix(50))
        } catch {
            return String(question.prefix(40))
        }
    }

    private func handleGenerationError(_ error: Error) -> String {
        resetSession()
        if error is LanguageModelSession.GenerationError {
            return "I can't respond to that. Please try a different question."
        }
        return "An unexpected error occurred."
    }

    func resetSession() {
        session = nil
    }
}
