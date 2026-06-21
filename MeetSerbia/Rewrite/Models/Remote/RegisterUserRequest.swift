//
//  Untitled.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//

import Foundation

struct RegisterUserRequest: Codable {
    let username: String
    let firebaseToken: String
    let email: String
    let password: String
    let profileImageUrl: String
    let coverImageUrl: String?
    let notificationToken: String?
    let savedRoutes: [SavedRoute]
    let savedLocations: [SavedLocation]
}
