//
//  ChatRepository.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 4. 2026..
//

import Foundation

final class ChatRepository {
    static let shared = ChatRepository()
    private let network = NetworkService.shared

    private init() {}

    func sendChatMessage(_ request: ChatMessageDTO) async throws -> ChatResponseDTO {
        try await network.sendChatMessage(request)
    }
    
    func requestSummarization(_ request: ChatSummarizationDTO) async throws -> ChatSummarizationResponseDTO {
        try await network.requestSummarization(request)
    }

    func suggestRoutes(for message: String) async throws -> RouteSuggestResponseDTO {
        let request = RouteSuggestRequestDTO(currentMessage: message)
        return try await network.suggestRoutes(request)
    }
}
