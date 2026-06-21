//
//  MapBox.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 27. 4. 2026..
//

import UIKit
import MapboxMaps

extension CoordinateBounds {
    func contains(_ coordinate: CLLocationCoordinate2D) -> Bool {
        return (southwest.latitude <= coordinate.latitude && coordinate.latitude <= northeast.latitude) &&
        (southwest.longitude <= coordinate.longitude && coordinate.longitude <= northeast.longitude)
    }
}

extension MapView {
    func setupUserLocationPuck(size: CGSize = CGSize(width: 32, height: 32)) {
        guard let image = UIImage(named: "user_pin") else {
            print("❌ user_pin image not found")
            return
        }
        
        let resizedImage = image.resized(to: size)
        
        let config = Puck2DConfiguration(
            topImage: resizedImage,
            bearingImage: nil,
            shadowImage: nil
        )
        
        location.options.puckType = .puck2D(config)
    }
}
