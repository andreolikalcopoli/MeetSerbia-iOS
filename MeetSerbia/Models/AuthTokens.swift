//
//  AuthTokens.swift
//  mts Meet Serbia
//
//  Created by Nemanja ducic on 28.3.25..
//

import Foundation


struct AuthTokens: Codable {
    var token: String
    var refreshToken: String
    
    init(token: String, refreshToken: String) {
        self.token = token
        self.refreshToken = refreshToken
    }
}

// Define a custom APIError struct for decoding errors
struct APIError: Codable {
    var message: String
    
    init(message: String) {
        self.message = message
    }
}

// LoginResponse equivalent in Swift
struct LoginResponse: Codable {
    var authTokens: AuthTokens?
    var error: APIError?  // Use APIError instead of Error
    
    init(authTokens: AuthTokens? = nil, error: APIError? = nil) {
        self.authTokens = authTokens
        self.error = error
    }
}

