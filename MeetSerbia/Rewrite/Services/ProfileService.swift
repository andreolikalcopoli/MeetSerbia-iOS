//
//  ProfileService.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//

final class ProfileService {
    static let shared = ProfileService()
    
    private let repository: ProfileRepository
    
    init(repository: ProfileRepository = ProfileRepository()) {
        self.repository = repository
    }
    
    func updateProfile(userId: String, user: UserModel) async throws {
        try await repository.updateUser(userId: userId, user: user)
    }
    
    func deleteProfile(userId: String) async throws {
        try await repository.deleteUser(userId: userId)
    }
}
