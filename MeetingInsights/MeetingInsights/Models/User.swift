//
//  User.swift
//  MeetingInsights
//
//  User model matching backend schema
//

import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let email: String
    let orgId: Int
    let role: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case orgId = "org_id"
        case role
    }
}

struct TokenResponse: Codable {
    let accessToken: String
    let tokenType: String
    let user: User
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case user
    }
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct SignupRequest: Codable {
    let email: String
    let password: String
    let orgName: String?
    
    enum CodingKeys: String, CodingKey {
        case email
        case password
        case orgName = "org_name"
    }
}

