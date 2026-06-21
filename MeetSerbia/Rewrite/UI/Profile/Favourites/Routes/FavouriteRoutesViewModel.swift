//
//  FavouriteRoutesViewModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 6. 2026..
//

import SwiftUI
import CoreLocation
import MapboxDirections

@MainActor
final class FavouriteRoutesViewModel: ObservableObject {
    
    @Published var routes: [SavedRoute]
    @Published var toastMessage: String?
    
    private let networking = NetworkService.shared
    private let locationManager = CLLocationManager()
    
    init(routes: [SavedRoute]) {
        self.routes = routes
    }
    
    func deleteRoute(_ route: SavedRoute) async {
        do {
            try await networking.removeFavouriteRoute(routeId: route.id ?? "")
            routes.removeAll { $0.id == route.id }
            toastMessage = LocalizationManager.shared.localizeString(localizableString: "route_removed")
        } catch {
            toastMessage = LocalizationManager.shared.localizeString(localizableString: "error_removing_route")
        }
    }
    
    func openRoute(_ route: SavedRoute) {        
        guard !route.routePoints.isEmpty else {
            toastMessage = LocalizationManager.shared.localizeString(localizableString: "someRoutesBadFormat")
            return
        }
        
        let points = route.routePoints
        let waypoints = points.map {
            Waypoint(
                coordinate: LocationCoordinate2D(
                    latitude: $0.latitude,
                    longitude: $0.longitude
                )
            )
        }
        
        guard let travelVC = UIStoryboard(name: "Main", bundle: .main)
            .instantiateViewController(withIdentifier: "TravelVC") as? TravelViewController else {
            return
        }
        
        travelVC.favouriteNavigation = true
        travelVC.currentLatitude = points.first?.latitude ?? 0.0
        travelVC.currentLongitude = points.first?.longitude ?? 0.0
        travelVC.selectedLocationEnd = LocalManager.shared.allLocations.first {
            $0.lat == waypoints.last?.coordinate.latitude &&
            $0.lon == waypoints.last?.coordinate.longitude
        }
        travelVC.savedRoute = convertSavedRouteToCustomRoute(route)
        
        NavigationHelper.presentFromTopViewController(
            travelVC,
            fullScreen: true
        )
    }
    
    private func convertSavedRouteToCustomRoute(_ savedRoute: SavedRoute) -> CustomRoute {
        let waypoints = savedRoute.routePoints.map {
            WaypointWithName(
                waypoint: CoordinateModel(lat: $0.latitude, lon: $0.longitude),
                name: $0.name,
                image: $0.imageUrl.isEmpty ? nil : $0.imageUrl,
                id: $0.id
            )
        }
        
        return CustomRoute(
            name: savedRoute.name,
            points: waypoints,
            id: savedRoute.id
        )
    }
}
