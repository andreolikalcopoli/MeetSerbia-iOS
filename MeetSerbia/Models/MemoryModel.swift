//
//  MemoryModel.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 14.3.23..
//

import Foundation
import UIKit

struct MemoryModel: Codable {
    var description: String
    var location: String
    var id: String
    var image: String?  // Changed from UIImage? to String?
    var createdAtUtc: String?

    // Custom initializer
    init(description: String, location: String, id: String, image: String?, createdAtUtc: String?) {
        self.description = description
        self.location = location
        self.id = id
        self.image = image
        self.createdAtUtc = createdAtUtc
    }

    // CodingKeys
    enum CodingKeys: String, CodingKey {
        case description, location, id, image, createdAtUtc
    }
}
