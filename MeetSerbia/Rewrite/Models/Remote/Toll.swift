//
//  TollModel.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 20.6.23..
//

import Foundation

struct Toll: Codable {
    var lat: Double = 0.0
    var lon: Double = 0.0
    var nameCir: String = ""
    var nameEng: String = ""
    var nameLat: String = ""
}

extension Toll {
    var localizedName: String {
        switch Constants().userDefLangugaeKey {
        case "en": return nameEng
        case "sr-Latn": return nameLat
        default: return nameCir
        }
    }
}
