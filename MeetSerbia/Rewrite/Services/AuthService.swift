//
//  AuthService.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//

import FirebaseAuth

enum AuthError: Error {
    case emailAlreadyExists
    case invalidEmail
    case weakPassword
    case userNotFound
    case wrongPassword
    case unknown

    var localizedKey: String {
        switch self {
        case .emailAlreadyExists: return "email_already_exists"
        case .invalidEmail: return "invalidEmail"
        case .weakPassword: return "weakPassword"
        case .userNotFound, .wrongPassword, .unknown: return "wrongCredentials"
        }
    }
}

final class AuthService {
    static let shared = AuthService()
    private let repository: AuthRepository
    
    init(repository: AuthRepository = AuthRepository()) {
        self.repository = repository
    }
    
    /// Registers user in Firebase, authenticates with backend, then creates user in backend.
    func registerUser(email: String, password: String, name: String, completion: @escaping (Result<UserModel, AuthError>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let code = (error as NSError?)?.code,
               let authCode = AuthErrorCode(rawValue: code) {
                switch authCode {
                case .emailAlreadyInUse: completion(.failure(.emailAlreadyExists))
                case .invalidEmail: completion(.failure(.invalidEmail))
                case .weakPassword: completion(.failure(.weakPassword))
                default: completion(.failure(.unknown))
                }
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(.unknown))
                return
            }
            
            user.getIDTokenForcingRefresh(true) { token, error in
                guard let token = token, error == nil else {
                    completion(.failure(.unknown))
                    return
                }
                
                Task {
                    do {
                        // Step 1: Create user in backend
                        let registerRequest = RegisterUserRequest(
                            username: name,
                            firebaseToken: user.uid,
                            email: email,
                            password: password,
                            profileImageUrl: "",
                            coverImageUrl: "",
                            notificationToken: "",
                            savedRoutes: [],
                            savedLocations: []
                        )
                        
                        let createdUser = try await self.repository.createUser(registerRequest)
                        
                        // Step 2: Authenticate with backend
                        let _ = try await self.repository.authenticateUser(token: token)
                        
                        completion(.success(createdUser))
                    } catch {
                        print("❌ Backend registration error: \(error.localizedDescription)")
                        completion(.failure(.unknown))
                    }
                }
            }
        }
    }
    
    
    /// Logs in user with Firebase, fetches ID token, and authenticates against backend
    func loginUser(email: String, password: String, completion: @escaping (Result<AuthTokens, AuthError>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let code = (error as NSError?)?.code,
               let authCode = AuthErrorCode(rawValue: code) {
                switch authCode {
                case .userNotFound: completion(.failure(.userNotFound))
                case .wrongPassword: completion(.failure(.wrongPassword))
                case .invalidEmail: completion(.failure(.invalidEmail))
                default: completion(.failure(.unknown))
                }
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(.unknown))
                return
            }
            
            user.getIDTokenForcingRefresh(true) { token, error in
                guard let token = token, error == nil else {
                    completion(.failure(.unknown))
                    return
                }
                
                Task {
                    do {
                        let authTokens = try await self.repository.authenticateUser(token: token)
                        completion(.success(authTokens))
                    } catch {
                        print("❌ Backend login error: \(error.localizedDescription)")
                        completion(.failure(.unknown))
                    }
                }
            }
        }
    }
}
