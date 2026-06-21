//
//  WaypointWithName.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 8.7.24..
//

import Foundation
import MapboxCoreMaps
import CoreLocation
import Firebase
import MapboxCommon
import MapboxNavigationCore
import MapboxNavigationUIKit

struct WaypointWithName: Codable,Equatable {
    static func == (lhs: WaypointWithName, rhs: WaypointWithName) -> Bool {
        true
    }
    
    var waypoint: CoordinateModel
    var name: String = ""
    var image: String? = ""
    var id: String? = ""
    
    func toDictionary() -> [String: Any] {
        var dictionary: [String: Any] = [:]
        dictionary["waypoint"] = waypoint.toDictionary()
        dictionary["name"] = name
        if let image = image{
            dictionary["image"] = image
        }
        if let id = id {
            dictionary["id"] = id
        }
        return dictionary
    }
}
