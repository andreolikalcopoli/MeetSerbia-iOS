//
//  TravelViewModel.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 25.11.24..
//

import UIKit
import CoreLocation
import MapboxDirections
import MapboxMaps

class TravelViewModel {
    let kilometersPerDegreeLatitude: Double = 111.0
    
    func getSelectedLocation(selectedLocationText: String) -> Locality {
        return LocalManager.shared.allLocations.first {
            $0.localizedNameForCurrentLanguage.lowercased() == selectedLocationText.lowercased()
        }!
    }
    
    func getProximityAnnotationsForTwoLocations(start: Point, end: Point, radius: Double) -> ([Locality], [Toll]) {
        // Calculate the midpoint between start and end
        let midLatitude = (start.coordinates.latitude + end.coordinates.latitude) / 2
        let midLongitude = (start.coordinates.longitude + end.coordinates.longitude) / 2
        
        // Convert radius from kilometers to degrees
        let radiusInDegreesLatitude = radius / kilometersPerDegreeLatitude
        let radiusInDegreesLongitude = radius / (cos(midLatitude * .pi / 180) * kilometersPerDegreeLatitude)
        
        let west = midLongitude - radiusInDegreesLongitude
        let east = midLongitude + radiusInDegreesLongitude
        let south = midLatitude - radiusInDegreesLatitude
        let north = midLatitude + radiusInDegreesLatitude
        
        var proximityAnnotations: [Locality] = []
        var proximityTolls: [Toll] = []
        
        for annotation in LocalManager.shared.allLocations {
            let annotationCoordinate = CLLocationCoordinate2D(latitude: annotation.lat, longitude: annotation.lon)
            if (annotationCoordinate.longitude > west && annotationCoordinate.longitude < east &&
                annotationCoordinate.latitude > south && annotationCoordinate.latitude < north) {
                proximityAnnotations.append(annotation)
            }
        }
        for toll in LocalManager.shared.allTolls {
            let tollCoordinate = CLLocationCoordinate2D(latitude: toll.lat, longitude: toll.lon)
            if (tollCoordinate.longitude > west && tollCoordinate.longitude < east &&
                tollCoordinate.latitude > south && tollCoordinate.latitude < north) {
                proximityTolls.append(toll)
            }
        }
        
        return (proximityAnnotations, proximityTolls)
    }
    
    func getProximityAnnotations(start: Point, end: Point, oneMore: Point, radius: Double) -> ([Locality], [Toll]) {
        let midLatitude = (start.coordinates.latitude + end.coordinates.latitude + oneMore.coordinates.latitude) / 3
        let midLongitude = (start.coordinates.longitude + end.coordinates.longitude + oneMore.coordinates.longitude) / 3
        
        let radiusInDegreesLatitude = radius / kilometersPerDegreeLatitude
        let radiusInDegreesLongitude = radius / (cos(midLatitude * .pi / 180) * kilometersPerDegreeLatitude)
        
        let west = midLongitude - radiusInDegreesLongitude
        let east = midLongitude + radiusInDegreesLongitude
        let south = midLatitude - radiusInDegreesLatitude
        let north = midLatitude + radiusInDegreesLatitude
        
        var proximityAnnotations: [Locality] = []
        var proximityTolls: [Toll] = []
        
        for annotation in LocalManager.shared.allLocations {
            let annotationCoordinate = CLLocationCoordinate2D(latitude: annotation.lat, longitude: annotation.lon)
            if (annotationCoordinate.longitude > west && annotationCoordinate.longitude < east &&
                annotationCoordinate.latitude > south && annotationCoordinate.latitude < north) {
                proximityAnnotations.append(annotation)
            }
        }
        for toll in LocalManager.shared.allTolls {
            let tollCoordinate = CLLocationCoordinate2D(latitude: toll.lat, longitude: toll.lon)
            if (tollCoordinate.longitude > west && tollCoordinate.longitude < east &&
                tollCoordinate.latitude > south && tollCoordinate.latitude < north) {
                proximityTolls.append(toll)
            }
        }
        
        return (proximityAnnotations, proximityTolls)
    }
    
    func mapRoutePointsToWaypointWithName(_ points: [RoutePoint]) -> [WaypointWithName] {
        return points
            .sorted { $0.order < $1.order }
            .map {
                WaypointWithName(
                    waypoint: CoordinateModel(lat: $0.latitude, lon: $0.longitude),
                    name: $0.name,
                    image: $0.imageUrl,
                    id: $0.id
                )
            }
    }
    
    func mapRoutePointsToWaypoints(_ points: [RoutePoint]) -> [Waypoint] {
        return points
            .sorted { $0.order < $1.order }
            .map {
                Waypoint(
                    coordinate: LocationCoordinate2D(
                        latitude: $0.latitude,
                        longitude: $0.longitude
                    )
                )
            }
    }
}
