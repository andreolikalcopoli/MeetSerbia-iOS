//
//  MapViewModel.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 15.8.24..
//

import Foundation
import UIKit
import MapboxMaps

class MapViewModel {
    var annotationsUpdateCallback: (([PointAnnotation]) -> Void)?
    
    func addAnnotations(locations: [Locality], tolls: [Toll], userDefLanguageKey: String) {
        var annotationsToAdd: [PointAnnotation] = []
        
        for item in locations {
            let coordinate = CLLocationCoordinate2D(latitude: item.lat, longitude: item.lon)
            var pointAnnotation = PointAnnotation(coordinate: coordinate)
            pointAnnotation.image = item.resolveMapPin()
            pointAnnotation.iconAnchor = .bottom
            pointAnnotation.iconSize = .maximum(0.45, 0.45)
            
            if userDefLanguageKey == "en" {
                pointAnnotation.userInfo = item.images.isEmpty ?
                    ["name": item.nameEng] :
                    ["name": item.nameEng, "image": item.images[0]]
            } else if userDefLanguageKey == "sr-Latn" {
                pointAnnotation.userInfo = item.images.isEmpty ?
                    ["name": item.nameLat] :
                    ["name": item.nameLat, "image": item.images[0]]
            } else {
                pointAnnotation.userInfo = item.images.isEmpty ?
                ["name": item.nameCir] :
                    ["name": item.nameCir, "image": item.images[0]]
            }
            
            annotationsToAdd.append(pointAnnotation)
        }
        
        for tl in tolls {
            let coordinate = CLLocationCoordinate2D(latitude: tl.lat, longitude: tl.lon)
            var pointAnnotation = PointAnnotation(coordinate: coordinate)
            pointAnnotation.image = .init(image: UIImage(named: "toll")!, name: tl.nameLat)
            pointAnnotation.userInfo = userDefLanguageKey == "en" ?
                ["name": tl.nameEng] :
                userDefLanguageKey == "sr-Latn" ?
                ["name": tl.nameLat] :
                ["name": tl.nameCir]
            
            pointAnnotation.iconAnchor = .bottom
            pointAnnotation.iconSize = .maximum(0.4, 0.4)
            annotationsToAdd.append(pointAnnotation)
        }
        
        // Notify the view controller of the new annotations
        annotationsUpdateCallback?(annotationsToAdd)
    }
}
