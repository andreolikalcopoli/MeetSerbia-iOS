//
//  Location.swift
//  mts Meet Serbia
//
//  Created by Nemanja ducic on 1.4.25..
//


import Foundation

// Main Location Model
struct Location: Codable {
    let id: String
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
    let subcategories: [String] // Assuming subcategories are strings
    let images: [MSImage]
    let videos: [MSVideo]
}

// Category Model
struct Category: Codable {
    let id: String
    let nameEng: String
    let nameLat: String
    let nameCir: String
    let descriptionEng: String?
    let descriptionLat: String?
    let descriptionCir: String?
    let lat: Double
    let lon: Double
}

// Image Model
struct MSImage: Codable {
    let id: String
    let url: String
    let description: String?
    let order: Int
}

// Video Model
struct MSVideo: Codable {
    let id: String
    let url: String
    let description: String?
    let order: Int
}
