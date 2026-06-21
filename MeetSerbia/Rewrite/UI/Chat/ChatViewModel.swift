//
//  ChatViewModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//

import Swift
import Foundation

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var chatItems: [ChatItem] = []
    @Published var input: String = ""
    @Published var isAwaitingResponse = false
    @Published var isGeneratingRoute = false
    @Published var routeToStart: MeetSerbiaRoute?

    /// Once summarization happens, this holds the condensed context.
    /// All future conversation history starts from this point.
    private var activeSummary: SummarizationMessage?

    private let repository = ChatRepository.shared
    private let gpsStatusChecker = GpsStatusChecker()
    
    func startMonitoring() {
        gpsStatusChecker.startMonitoring()
    }

    func sendMessage(text: String, shouldSendCoordinates: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let history = makeConversationHistoryDTO()
        let suggestedLocations = makeSuggestedLocationsDTO()

        let userMessage = ChatMessage(role: .user, text: trimmed, hasTravelIntent: false, suggestedLocations: suggestedLocations)
        chatItems.append(.message(userMessage))
        input = ""

        isAwaitingResponse = true
        
        var userLat: Double? = nil
        var userLon: Double? = nil
        if shouldSendCoordinates {
            let location = gpsStatusChecker.currentLocation
            userLat = location?.coordinate.latitude ?? 0.0
            userLon = location?.coordinate.longitude ?? 0.0
        }

        Task {
            do {
                let request = ChatMessageDTO(
                    currentMessage: trimmed,
                    conversationHistory: history,
                    previousSuggestedLocations: makePreviousMessageSuggestedLocationsDTO(),
                    userLat: userLat,
                    userLon: userLon
                )

                let response = try await repository.sendChatMessage(request)

                let assistantMessage = ChatMessage(role: .assistant, text: response.reply, hasTravelIntent: response.hasTravelIntent, suggestedLocations: response.suggestedLocations, askingForOrigin: response.askingForOrigin ?? false)
                chatItems.append(.message(assistantMessage))
            } catch {
                let errorMessage = ChatMessage(
                    role: .assistant,
                    text: LocalizationManager.shared.localizeString(localizableString: "somethingWentWrong"),
                    hasTravelIntent: false,
                    suggestedLocations: []
                )
                chatItems.append(.message(errorMessage))
            }

            isAwaitingResponse = false
        }
    }
    
    // MARK: - Send User Location
    
    func sendCurrentLocationAsOrigin() {
        guard let lastUserMessage = chatItems.reversed().compactMap({
            if case .message(let msg) = $0, msg.role == .user { return msg.text }
            return nil
        }).first else { return }

        sendMessage(text: lastUserMessage, shouldSendCoordinates: true)
    }

    // MARK: - Summarization

    func summarize(from message: ChatMessage) {
        isAwaitingResponse = true

        Task {
            do {
                let location = gpsStatusChecker.currentLocation
                let dto = ChatSummarizationDTO(
                    conversationHistory: [
                        ChatHistoryDTO(
                            role: "assistant",
                            content: message.text,
                        )
                    ],
                    suggestedLocations: message.suggestedLocations,
                    userLat: location?.coordinate.latitude ?? 0.0,
                    userLon: location?.coordinate.longitude ?? 0.0
                )

                let response = try await repository.requestSummarization(dto)

                let summary = SummarizationMessage(
                    reply: response.reply,
                    origin: response.origin,
                    destination: response.destination,
                    waypoints: response.waypoints
                        .sorted { $0.order < $1.order }
                        .map {
                            SuggestedRouteWaypoint(
                                name: $0.name,
                                lat: $0.lat,
                                lon: $0.lon,
                                order: $0.order
                            )
                        }
                )

                activeSummary = summary
                chatItems.append(.summarization(summary))
            } catch {
                print("❌ summarize error: \(error)")
                let errorMessage = ChatMessage(
                    role: .assistant,
                    text: LocalizationManager.shared.localizeString(localizableString: "somethingWentWrong"),
                    hasTravelIntent: false,
                    suggestedLocations: []
                )
                chatItems.append(.message(errorMessage))
            }

            isAwaitingResponse = false
        }
    }

    /// Called from the summarization bubble when user fills in missing origin/destination
    func updateSummarization(origin: String? = nil, destination: String? = nil) {
        guard var summary = activeSummary else { return }

        if let origin = origin {
            summary.origin = origin
        }
        if let destination = destination {
            summary.destination = destination
        }

        activeSummary = summary

        // Update the item in the list so the UI refreshes
        if let index = chatItems.firstIndex(where: {
            if case .summarization(let s) = $0 { return s.id == summary.id }
            return false
        }) {
            chatItems[index] = .summarization(summary)
        }
    }

    // MARK: - Conversation History

    /// Builds conversation history for the API.
    /// If a summary exists, start from the summary + only messages after it.
    private func makeConversationHistoryDTO() -> [ChatHistoryDTO] {
        if let summary = activeSummary {
            // Find where the summarization sits in chatItems
            guard let summaryIndex = chatItems.firstIndex(where: {
                if case .summarization(let s) = $0 { return s.id == summary.id }
                return false
            }) else {
                return fullConversationHistory()
            }

            // Start with the summary as an assistant message
            var history: [ChatHistoryDTO] = [
                ChatHistoryDTO(role: "assistant", content: summary.reply)
            ]

            // Append only messages after the summary
            let afterSummary = chatItems.suffix(from: chatItems.index(after: summaryIndex))
            for item in afterSummary {
                if case .message(let message) = item {
                    history.append(ChatHistoryDTO(
                        role: message.role == .user ? "user" : "assistant",
                        content: message.text
                    ))
                }
            }

            return history
        }

        return fullConversationHistory()
    }

    private func fullConversationHistory() -> [ChatHistoryDTO] {
        chatItems.compactMap { item in
            switch item {
            case .message(let message):
                return ChatHistoryDTO(
                    role: message.role == .user ? "user" : "assistant",
                    content: message.text
                )
            case .summarization:
                return nil
            }
        }
    }
    
    private func makeSuggestedLocationsDTO() -> [SuggestedLocationDTO] {
        let relevantItems: ArraySlice<ChatItem>

        if let summary = activeSummary,
           let summaryIndex = chatItems.firstIndex(where: {
               if case .summarization(let s) = $0 { return s.id == summary.id }
               return false
           }) {
            relevantItems = chatItems.suffix(from: chatItems.index(after: summaryIndex))
        } else {
            relevantItems = chatItems[...]
        }

        var seenIds = Set<String>()
        var locations: [SuggestedLocationDTO] = []

        for item in relevantItems {
            guard case .message(let message) = item else { continue }

            for location in message.suggestedLocations {
                guard !seenIds.contains(location.id) else { continue }

                seenIds.insert(location.id)
                locations.append(location)
            }
        }

        return locations
    }
    
    private func makePreviousMessageSuggestedLocationsDTO() -> [SuggestedLocationDTO] {
        for item in chatItems.reversed() {
            if case .message(let message) = item,
               message.role == .assistant,
               !message.suggestedLocations.isEmpty {
                return message.suggestedLocations
            }
        }

        return []
    }
    
    func startRouteFromSummary(_ summary: SummarizationMessage) {
        let payload = SuggestedRouteChatPayload(
            routeId: UUID().uuidString,
            type: "ai_generated",
            title: "\(summary.origin) → \(summary.destination)",
            description: summary.reply,
            duration: "",
            highlights: "",
            imageUrl: nil,
            waypoints: summary.waypoints
        )
        routeToStart = payload.toMeetSerbiaRoute()
    }
    
    func resetConversation() {
        chatItems.removeAll()
        input = ""
        isAwaitingResponse = false
        isGeneratingRoute = false
        activeSummary = nil
        routeToStart = nil
    }
}
