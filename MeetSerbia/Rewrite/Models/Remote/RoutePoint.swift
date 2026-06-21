//
//  RoutePoint.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//

import Foundation

struct RoutePoint: Codable {
    let id: String
    let order: Int
    let name: String
    let imageUrl: String
    let latitude: Double
    let longitude: Double

    enum CodingKeys: String, CodingKey {
        case id, order, name, imageUrl, latitude, longitude
    }

    init(id: String = UUID().uuidString, order: Int = 0, name: String = "Unnamed Point", imageUrl: String = "", latitude: Double = 0.0, longitude: Double = 0.0) {
        self.id = id
        self.order = order
        self.name = name
        self.imageUrl = imageUrl
        self.latitude = latitude
        self.longitude = longitude
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? container.decode(String.self, forKey: .id)) ?? "unknown_point_id"
        self.order = (try? container.decode(Int.self, forKey: .order)) ?? 0
        self.name = (try? container.decode(String.self, forKey: .name)) ?? "Unnamed Point"
        self.imageUrl = (try? container.decode(String.self, forKey: .imageUrl)) ?? ""
        self.latitude = (try? container.decode(Double.self, forKey: .latitude)) ?? 0.0
        self.longitude = (try? container.decode(Double.self, forKey: .longitude)) ?? 0.0
    }
}
