//
//  AuthRepository.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//

final class AuthRepository {
    private let network = NetworkService.shared
    
    func authenticateUser(token: String) async throws -> AuthTokens {
        let request = AuthRequest(accessToken: token)
        return try await network.post(endpoint: "/users/authenticate/firebase", body: request)
    }
    
    func createUser(_ user: RegisterUserRequest) async throws -> UserModel {
        return try await network.post(endpoint: "/users", body: user)
    }
}
