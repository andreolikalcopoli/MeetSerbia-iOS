//
//  LocalitiesMapView.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 5. 2026..
//

import SwiftUI
import MapboxMaps
import CoreLocation

struct LocalitiesMapView: UIViewControllerRepresentable {
    let localities: [Locality]
    let onSelectLocality: (Locality) -> Void

    func makeUIViewController(context: Context) -> LocalitiesMapController {
        let controller = LocalitiesMapController()
        controller.onSelectLocality = onSelectLocality
        return controller
    }

    func updateUIViewController(
        _ uiViewController: LocalitiesMapController,
        context: Context
    ) {
        uiViewController.updateLocalities(localities)
    }
}
