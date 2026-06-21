//
//  AuthRequest.swift
//  mts Meet Serbia
//
//  Created by Nemanja ducic on 28.3.25..
//
import Foundation

struct AuthRequest: Codable {
    var accessToken: String
    
    init(accessToken: String) {
        self.accessToken = accessToken
    }
}
