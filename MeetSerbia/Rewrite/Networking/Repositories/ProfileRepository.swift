//
//  ProfileRepository.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//

final class ProfileRepository {
    private let network = NetworkService.shared
    
    func updateUser(userId: String, user: UserModel) async throws {
        try await network.put(endpoint: "/users/\(userId)", body: user, headers: network.authorizedHeaders())
    }
    
    func deleteUser(userId: String) async throws {
        try await network.delete(endpoint: "/users/\(userId)", headers: network.authorizedHeaders())
    }
}
