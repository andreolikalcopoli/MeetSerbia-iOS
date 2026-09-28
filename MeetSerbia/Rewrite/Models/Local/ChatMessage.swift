//
//  ChatModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//
import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let role: ChatRole
    let text: String
    let hasTravelIntent: Bool
    let suggestedLocations: [SuggestedLocationDTO]
    var askingForOrigin: Bool = false
}

enum ChatRole {
    case user
    case assistant
}

//extension ChatMessage {
//    init(dto: ChatHistoryDTO) {
//        self.role = dto.role == "user" ? .user : .assistant
//        self.text = dto.content
//        self.hasTravelIntent = dto.hasTravelIntent
//    }
//}

enum ChatMessageContent: Equatable {
    case text(String)
    case suggestedRoute(SuggestedRouteChatPayload)
}

struct SummarizationMessage: Identifiable, Equatable {
    let id: String
    let reply: String
    var origin: String
    let originLat: Double?
    let originLon: Double?
    var destination: String
    let destinationLat: Double?
    let destinationLon: Double?
    let waypoints: [SuggestedRouteWaypoint]

    init(
        id: String = UUID().uuidString,
        reply: String,
        origin: String,
        originLat: Double? = nil,
        originLon: Double? = nil,
        destination: String,
        destinationLat: Double? = nil,
        destinationLon: Double? = nil,
        waypoints: [SuggestedRouteWaypoint]
    ) {
        self.id = id
        self.reply = reply
        self.origin = origin
        self.originLat = originLat
        self.originLon = originLon
        self.destination = destination
        self.destinationLat = destinationLat
        self.destinationLon = destinationLon
        self.waypoints = waypoints
    }

    var isMissingOrigin: Bool { origin.isEmpty }
    var isMissingDestination: Bool { destination.isEmpty }
    var isComplete: Bool { !isMissingOrigin && !isMissingDestination }
}

struct SuggestedRouteChatPayload: Equatable {
    let routeId: String
    let type: String
    let title: String
    let description: String
    let duration: String
    let highlights: String
    let imageUrl: String?
    let waypoints: [SuggestedRouteWaypoint]
}

extension SuggestedRouteChatPayload {
    func toMeetSerbiaRoute() -> MeetSerbiaRoute {
        var route = MeetSerbiaRoute()
        route.id = routeId
        route.titleLat = title
        route.titleEng = title
        route.titleCir = title
        route.descriptionLat = description
        route.descriptionEng = description
        route.descriptionCir = description
        route.duration = duration
        route.highlightsLat = highlights
        route.highlightsEng = highlights
        route.highlightsCir = highlights
        route.imageUrl = imageUrl ?? ""
        route.category = type
        route.waypoints = waypoints
            .sorted { $0.order < $1.order }
            .map { wp in
                RoutePoint(
                    id: UUID().uuidString,
                    order: wp.order,
                    name: wp.name,
                    imageUrl: "",
                    latitude: wp.lat,
                    longitude: wp.lon
                )
            }
        return route
    }
}

struct SuggestedRouteWaypoint: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let lat: Double
    let lon: Double
    let order: Int
}

enum ChatItem: Identifiable, Equatable {
    case message(ChatMessage)
//    case suggestedRoute(SuggestedRouteMessage)
    case summarization(SummarizationMessage)

    var id: String {
        switch self {
        case .message(let message):
            return message.id.uuidString
//        case .suggestedRoute(let route):
//            return route.id.uuidString
        case .summarization(let summary): return summary.id
        }
    }
}

struct SuggestedRouteMessage: Identifiable, Equatable {
    let id = UUID()
    let payload: SuggestedRouteChatPayload
}
