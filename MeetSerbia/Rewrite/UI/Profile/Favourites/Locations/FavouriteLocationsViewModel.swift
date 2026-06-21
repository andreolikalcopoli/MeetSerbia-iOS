//
//  FavouriteLocationsViewModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 8. 6. 2026..
//

import SwiftUI

@MainActor
final class FavouriteLocationsViewModel: ObservableObject {
    
    @Published var locations: [Locality]
    
    private let networking = NetworkService.shared
    
    init(locations: [Locality]) {
        self.locations = locations
    }
    
    func localizedName(for location: Locality) -> String {
        switch UserDefaultsManager.language {
        case "en":
            return location.nameEng
        case "sr-Latn":
            return location.nameLat
        case "sr-RS":
            return location.nameCir
        default:
            return location.nameCir
        }
    }
    
    func openLocation(_ location: Locality) {
        guard let vc = UIStoryboard(name: "Main", bundle: .main)
            .instantiateViewController(withIdentifier: "locationDescVC") as? LocationDescriptionViewController else {
            return
        }
        
        vc.id = location.id
        vc.long = location.lon
        vc.lat = location.lat
        
        NavigationHelper.presentFromTopViewController(vc, fullScreen: true)
    }
    
    func openMap() {
        guard let vc = UIStoryboard(name: "Main", bundle: .main)
            .instantiateViewController(withIdentifier: "FavouriteMapVC") as? FavouriteMapViewController else {
            return
        }
        
        vc.reciverdLocations = locations
        NavigationHelper.presentFromTopViewController(vc, fullScreen: true)
    }
}
