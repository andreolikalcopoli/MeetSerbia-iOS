//
//  CustomRoute.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 22.3.24..
//

import Foundation

struct CustomRoute: Codable {
    var name: String = ""
    var points: [WaypointWithName] = []
    var id: String? = ""
    
    // Codable conformance is automatically handled
    // Since WaypointWithName also needs to conform to Codable
    
    // Custom toDictionary function
    func toDictionary() -> [String: Any] {
        var dictionary: [String: Any] = [:]
        dictionary["name"] = name
        dictionary["points"] = points.map { $0.toDictionary() }
        if let id = id {
            dictionary["id"] = id
        }
        
        return dictionary
    }
}
