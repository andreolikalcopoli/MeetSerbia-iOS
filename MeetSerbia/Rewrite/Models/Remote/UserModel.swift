//
//  UserModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//

struct UserModel: Codable {
    let id: String
    let username: String
    let firebaseToken: String?
    let email: String
    var profileImageUrl: String
    var coverImageUrl: String?
    let notificationToken: String?
    let savedRoutes: [SavedRoute]?
    var savedLocations: [SavedLocation]?
    
    enum CodingKeys: String, CodingKey {
        case id
        case username
        case firebaseToken
        case email
        case profileImageUrl
        case coverImageUrl
        case notificationToken
        case savedRoutes
        case savedLocations
    }
    
    init(
        id: String,
        username: String,
        firebaseToken: String?,
        email: String,
        profileImageUrl: String,
        coverImageUrl: String?,
        notificationToken: String?,
        savedRoutes: [SavedRoute]?,
        savedLocations: [SavedLocation]?
    ) {
        self.id = id
        self.username = username
        self.firebaseToken = firebaseToken
        self.email = email
        self.profileImageUrl = profileImageUrl
        self.coverImageUrl = coverImageUrl
        self.notificationToken = notificationToken
        self.savedRoutes = savedRoutes
        self.savedLocations = savedLocations
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = (try? container.decode(String.self, forKey: .id)) ?? ""
        username = (try? container.decode(String.self, forKey: .username)) ?? ""
        firebaseToken = try? container.decode(String.self, forKey: .firebaseToken)
        email = (try? container.decode(String.self, forKey: .email)) ?? ""
        profileImageUrl = (try? container.decode(String.self, forKey: .profileImageUrl)) ?? ""
        coverImageUrl = try? container.decode(String.self, forKey: .coverImageUrl)
        notificationToken = try? container.decode(String.self, forKey: .notificationToken)
        
        savedRoutes = container.decodeSafeArrayIfPresent(SavedRoute.self, forKey: .savedRoutes)
        savedLocations = try? container.decode([SavedLocation].self, forKey: .savedLocations)
    }
}
