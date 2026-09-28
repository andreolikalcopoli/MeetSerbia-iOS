//
//  ChatMessageResponse.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 4. 2026..
//

import Foundation

struct ChatMessageDTO: Decodable, Encodable {
    let currentMessage: String
    let conversationHistory: [ChatHistoryDTO]
    let previousSuggestedLocations: [SuggestedLocationDTO]
    let userLat: Double?
    let userLon: Double?
    let language: String
}

struct ChatHistoryDTO: Decodable, Encodable {
    let role: String
    let content: String
}

struct ChatResponseDTO: Codable {
    let reply: String
    let suggestedLocations: [SuggestedLocationDTO]
    let hasTravelIntent: Bool
    let askingForOrigin: Bool?
}

struct ChatSummarizationDTO: Decodable, Encodable {
    let conversationHistory: [ChatHistoryDTO]
    let suggestedLocations: [SuggestedLocationDTO]
    let userLat: Double?
    let userLon: Double?
    let language: String
}

struct ChatSummarizationResponseDTO: Decodable, Encodable {
    let reply: String
    let origin: String
    let originLat: Double?
    let originLon: Double?
    let destination: String
    let destinationLat: Double?
    let destinationLon: Double?
    let waypoints: [SuggestedRouteWaypointDTO]
}

struct SuggestedLocationDTO: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let lat: Double
    let lon: Double
}

struct RouteSuggestRequestDTO: Codable {
    let currentMessage: String
}

struct RouteSuggestResponseDTO: Codable {
    let routes: [SuggestedRouteDTO]
}

struct SuggestedRouteDTO: Codable, Identifiable {
    let type: String
    let routeId: String?
    let title: String
    let description: String
    let duration: String
    let highlights: String
    let imageUrl: String?
    let waypoints: [SuggestedRouteWaypointDTO]

    var id: String { routeId ?? UUID().uuidString }
}

struct SuggestedRouteWaypointDTO: Codable {
    let name: String
    let lat: Double
    let lon: Double
    let order: Int
}
