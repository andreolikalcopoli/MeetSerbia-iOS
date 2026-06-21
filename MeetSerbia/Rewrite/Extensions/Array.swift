//
//  Array.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//

import Foundation

extension Array where Element == RoutePoint {
    func toWaypoints() -> [WaypointWithName] {
        return self.map { routePoint in
            WaypointWithName(
                waypoint: CoordinateModel(lat: routePoint.latitude, lon: routePoint.longitude),
                name: routePoint.name,
                image: routePoint.imageUrl,
                id: routePoint.id
            )
        }
    }
}

extension Array where Element == WaypointWithName {
    func toRoutePoints() -> [RoutePoint] {
        return self.enumerated().map { index, waypoint in
            RoutePoint(
                id: waypoint.id ?? UUID().uuidString,
                order: index + 1,
                name: waypoint.name,
                imageUrl: waypoint.image ?? "",
                latitude: waypoint.waypoint.lat,
                longitude: waypoint.waypoint.lon
            )
        }
    }
}

extension Array where Element == Locality {
    func filterLocations(byCategory category: String) -> [Locality] {
        return self.filter { $0.category.contains(category)}
    }
    
    func filterLocations(byCategories categories: [String]) -> [Locality] {
        let lowercasedCategories = categories.map { $0.lowercased() }
        return self.filter { location in
            location.category.map { $0.lowercased() }.contains { lowercasedCategories.contains($0) }
        }
    }
    
    func filterLocations(byPoint lat: Double, lon: Double) -> [Locality] {
        return self.filter { location in
            location.lat == lat && location.lon == lon
        }
    }
}

extension Array where Element: Equatable {
    mutating func toggle(element: Element) {
        if let index = firstIndex(of: element) {
            remove(at: index)
        } else {
            append(element)
        }
    }
}
