//
//  MeetSerbiaRoute.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 6. 3. 2026..
//
import Foundation

struct MeetSerbiaRoute: Identifiable, Codable, Equatable {
    var id: String = ""
    var titleEng: String = ""
    var titleLat: String = ""
    var titleCir: String = ""
    var location: String = ""
    var imageUrl: String = ""
    var category: String = ""
    var descriptionEng: String = ""
    var descriptionLat: String = ""
    var descriptionCir: String = ""
    var duration: String = ""
    var highlightsEng: String = ""
    var highlightsLat: String = ""
    var highlightsCir: String = ""
    var recommendedEng: String = ""
    var recommendedLat: String = ""
    var recommendedCir: String = ""
    var isFavorite: Bool = false
    var priority: Int = 0
    var waypoints: [RoutePoint] = []
    
    static func == (lhs: MeetSerbiaRoute, rhs: MeetSerbiaRoute) -> Bool {
            return lhs.id == rhs.id
        }
}

extension MeetSerbiaRoute {
    var title: String {
        localized(titleEng, titleLat, titleCir)
    }
    
    var routeDescription: String {
        localized(descriptionEng, descriptionLat, descriptionCir)
    }
    
    var highlights: String {
        localized(highlightsEng, highlightsLat, highlightsCir)
    }
    
    var recommended: String {
        localized(recommendedEng, recommendedLat, recommendedCir)
    }
    
    func toSavedRoute() -> SavedRoute {
        let savedRoute = SavedRoute(
            id: UUID().uuidString,
            predefinedId: id,
            name: title,
            routePoints: waypoints
        )
        
        return savedRoute
    }
}
