//
//  SavedRoute.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//

import Foundation

struct SavedRoute: Codable, Identifiable {
    let id: String?
    let name: String
    let routePoints: [RoutePoint]

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case points
        case routePoints
    }

    init(
        id: String?,
        name: String,
        routePoints: [RoutePoint]
    ) {
        self.id = id
        self.name = name
        self.routePoints = routePoints
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decodeIfPresent(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)

        if let points = try container.decodeIfPresent([RoutePoint].self, forKey: .points) {
            routePoints = points
        } else if let routePoints = try container.decodeIfPresent([RoutePoint].self, forKey: .routePoints) {
            self.routePoints = routePoints
        } else {
            routePoints = []
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encodeIfPresent(id, forKey: .id)
        try container.encode(name, forKey: .name)

        // IMPORTANT:
        // iOS property stays routePoints,
        // but JSON sent to backend is "points".
        try container.encode(routePoints, forKey: .points)
    }
}
