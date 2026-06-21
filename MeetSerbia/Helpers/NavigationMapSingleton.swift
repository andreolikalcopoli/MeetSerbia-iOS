//
//  NavigationMapSingleton.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 31.5.24..
//

import Foundation
import MapboxNavigationCore
import MapboxNavigationUIKit
import CoreLocation
import MapboxDirections

@MainActor
class NavigationMapSingleton {
    static let shared = NavigationMapSingleton()

    let mapboxNavigationProvider = MapboxNavigationProvider(
          coreConfig: .init(
            locationSource: .live,
            locale: Locale(identifier: "en")
          )
           
      )
    lazy var mapboxNavigation = mapboxNavigationProvider.mapboxNavigation
    lazy var directions = Directions.shared // This is needed for route calculation

    func reroute(to waypoints: [Waypoint], completion: @escaping (Result<RouteResponse, Error>) -> Void) {
        let routeOptions = NavigationRouteOptions(waypoints: waypoints)

        NavigationMapSingleton.shared.directions.calculate(routeOptions) { result in
            switch result {
            case .success(let routeResponse):
                completion(.success(routeResponse))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
