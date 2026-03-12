//
//  AuthenticationModels.swift
//  pinterest-clone
//
//  Created by apple on 14.12.24.
//

import Foundation

// User Model
struct User: Codable, Identifiable {
    let id: Int
    let username: String
    let email: String
}

// Authentication Response Model
struct AuthenticationResponse: Codable {
    let user: User
    let token: String
}

// Register Request Model
struct RegisterRequest: Codable {
    let email: String
    let password: String
    let username: String
}

// Login Request Model
struct LoginRequest: Codable {
    let email: String
    let password: String
}
