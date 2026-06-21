//
//  ViewModel.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 14.8.24..
//

import Foundation
import Foundation
import UIKit
import Firebase

class ViewModel{
    func getDisplayNameData(location:DataModel) -> String{
        switch UserDefaultsManager.language {
        case "sr-RS":
            return location.category
        case "en":
            return location.categoryEng
        case "sr-Latn":
            return location.categoryLat
        default:
            return location.category
        }
    }
    
    func getData() -> [DataModel]{
        return CategoryData().items
    }
    
    func setPlaceholder(searchBar:UISearchBar){
        if Constants().userDefLangugaeKey  == "en"{
            searchBar.setAttributedPlaceholder("Find Locality")
            
        } else if Constants().userDefLangugaeKey == "sr-Latn" {
            searchBar.setAttributedPlaceholder("Pronađi Lokalitet")
        }
        else {
            searchBar.setAttributedPlaceholder("Пронађи локалитет")
        }
    }
}
