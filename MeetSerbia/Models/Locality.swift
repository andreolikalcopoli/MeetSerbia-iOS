//
//  LocationModel.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 20.3.23..
//

import Foundation
import MapboxCommon
import MapboxMaps
import UIKit

struct Locality: Codable {
    let id: String
    let nameLat: String
    let nameCir: String
    let nameEng: String
    let descriptionCir: String
    let descriptionEng: String
    let descriptionLat: String
    var category: [String]
    let images: [String]
    let video: String
    let lat: Double
    let lon: Double
    let subcat: [String]
    var primaryCategory: String
    var isAccessible: Bool
    var priority: Int
    // Memberwise initializer
      init(
          id: String,
          nameLat: String,
          nameCir: String,
          nameEng: String,
          descriptionCir: String,
          descriptionEng: String,
          descriptionLat: String,
          category: [String],
          images: [String],
          video: String,
          lat: Double,
          lon: Double,
          subcat: [String],
          primaryCategory: String,
          isAccessible: Bool,
          priority: Int
      ) {
          self.id = id
          self.nameLat = nameLat
          self.nameCir = nameCir
          self.nameEng = nameEng
          self.descriptionCir = descriptionCir
          self.descriptionEng = descriptionEng
          self.descriptionLat = descriptionLat
          self.category = category
          self.images = images
          self.video = video
          self.lat = lat
          self.lon = lon
          self.subcat = subcat
          self.primaryCategory = primaryCategory
          self.isAccessible = isAccessible
          self.priority = priority
      }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        category = try container.decodeIfPresent([String].self, forKey: .category) ?? []
        descriptionCir = try container.decodeIfPresent(String.self, forKey: .descriptionCir) ?? ""
        descriptionEng = try container.decodeIfPresent(String.self, forKey: .descriptionEng) ?? ""
        descriptionLat = try container.decodeIfPresent(String.self, forKey: .descriptionLat) ?? ""
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? ""
        images = try container.decodeIfPresent([String].self, forKey: .images) ?? ["", ""]
        video = try container.decodeIfPresent(String.self, forKey: .video) ?? ""
        lat = try container.decodeIfPresent(Double.self, forKey: .lat) ?? 0.0
        lon = try container.decodeIfPresent(Double.self, forKey: .lon) ?? 0.0
        subcat = try container.decodeIfPresent([String].self, forKey: .subcat) ?? []
        nameCir = try container.decodeIfPresent(String.self, forKey: .nameCir) ?? ""
        nameEng = try container.decodeIfPresent(String.self, forKey: .nameEng) ?? ""
        nameLat = try container.decodeIfPresent(String.self, forKey: .nameLat) ?? ""
        primaryCategory = try container.decodeIfPresent(String.self, forKey: .primaryCategory) ?? ""
        isAccessible = try container.decodeIfPresent(Bool.self, forKey: .isAccessible) ?? false
        priority = try container.decodeIfPresent(Int.self, forKey: .priority) ?? 0
    }

    func toDictionary() -> [String: Any] {
        return [
            "category": category.isEmpty ? [] : category,
            "descriptionCyrillic": descriptionCir,
            "descriptionEnglish": descriptionEng,
            "descriptionLatin": descriptionLat,
            "id": id,
            "images": images.isEmpty ? ["", ""] : images,
            "lat": lat,
            "lon": lon,
            "nameCyrillic": nameCir,
            "nameEnglish": nameEng,
            "nameLatin": nameLat,
            "subcat": subcat.isEmpty ? [] : subcat,
            "video": video,
            "primaryCategory": primaryCategory,
            "isAccessible": isAccessible,
            "priority": priority
        ]
    }
}
struct ImageModel: Codable {
    let id: String
    let url: String
    let description: String
    let order: Int
    
    enum CodingKeys: String, CodingKey {
        case id, url, description, order
    }
}

extension Locality {
    var localizedName: String {
        switch Constants().userDefLangugaeKey {
        case "en": return nameEng
        case "sr-Latn": return nameLat
        default: return nameCir
        }
    }
    
    var localizedImage: String? {
        return images.first
    }
    
    func resolveMapPin() -> PointAnnotation.Image? {
        let pinName: String
        
        if subcat.contains("mobilna telefonija") {
            pinName = "mts_pin"
        } else if nameLat == Constants.VRNJACKA_BANJA {
            pinName = "pin_vrnjacka_banja"
        } else if nameLat == Constants.TRIGLAV {
            pinName = "triglav_ruma"
        } else if nameLat == Constants.RUMA {
            pinName = "pin_ruma"
        } else {
            pinName = Utils().getPinForCategory(category: primaryCategory)
        }
        
        return UIImage(named: pinName).map { .init(image: $0, name: id) }
    }
    
    var localizedNameForCurrentLanguage: String {
        switch LocalizationManager.shared.currentLanguage {
        case "en":
            return nameEng
        case "sr-Latn":
            return nameLat
        default:
            return nameCir
        }
    }
}
