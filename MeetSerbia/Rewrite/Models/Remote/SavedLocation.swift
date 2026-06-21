//
//  SavedLocation.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//

import Foundation

struct SavedLocation: Codable {
    let id: String
    let createdAt: String
    let nameEng: String
    let nameLat: String
    let nameCir: String
    let descriptionEng: String
    let descriptionLat: String
    let descriptionCir: String
    let lat: Double
    let lon: Double
    let isAccessible: Bool
    let mainCategory: Category
    let categories: [Category]
    let subcategories: [String]
    let images: [String]
    let video: String
    let comments: [String]

    enum CodingKeys: String, CodingKey {
        case id, createdAt, nameEng, nameLat, nameCir,
             descriptionEng, descriptionLat, descriptionCir,
             lat, lon, isAccessible, mainCategory, categories,
             subcategories, images, video, comments
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.id = (try? container.decode(String.self, forKey: .id)) ?? "unknown_location_id"
        self.createdAt = (try? container.decode(String.self, forKey: .createdAt)) ?? ""
        self.nameEng = (try? container.decode(String.self, forKey: .nameEng)) ?? "Unnamed Location"
        self.nameLat = (try? container.decode(String.self, forKey: .nameLat)) ?? "Unnamed Location"
        self.nameCir = (try? container.decode(String.self, forKey: .nameCir)) ?? "Unnamed Location"
        self.descriptionEng = (try? container.decode(String.self, forKey: .descriptionEng)) ?? ""
        self.descriptionLat = (try? container.decode(String.self, forKey: .descriptionLat)) ?? ""
        self.descriptionCir = (try? container.decode(String.self, forKey: .descriptionCir)) ?? ""
        self.lat = (try? container.decode(Double.self, forKey: .lat)) ?? 0.0
        self.lon = (try? container.decode(Double.self, forKey: .lon)) ?? 0.0
        self.isAccessible = (try? container.decode(Bool.self, forKey: .isAccessible)) ?? false
        self.mainCategory = (try? container.decode(Category.self, forKey: .mainCategory)) ?? Category(id: "", nameEng: "", nameLat: "", nameCir: "", descriptionEng: "", descriptionLat: "", descriptionCir: "", lat: 0.0, lon: 0.0)
        self.categories = (try? container.decode([Category].self, forKey: .categories)) ?? []
        self.subcategories = (try? container.decode([String].self, forKey: .subcategories)) ?? []
        self.images = (try? container.decode([String].self, forKey: .images)) ?? []
        self.video = (try? container.decode(String.self, forKey: .video)) ?? ""
        self.comments = (try? container.decode([String].self, forKey: .comments)) ?? []
    }
}
