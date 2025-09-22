//
//  User.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import Foundation
import UIKit

struct User: Codable, UserDefaultsMappeable {
    var id: String?
    var accessToken: String?
    var email: String?
    var firstName: String?
    var lastName: String?
    var googleID: String?
    var latitude: Float?
    var longitude: Float?
    var picture: String?
    var terms: Bool?
    var policy: Bool?
    var subscribed: Bool?

    var accountName: String {
        return (firstName ?? "") + " " + (lastName ?? "")
    }

    enum CodingKeys: String, CodingKey {
        case id
        case accessToken    = "access_token"
        case email
        case firstName      = "first_name"
        case lastName       = "last_name"
        case googleID       = "google_id"
        case latitude       = "current_lat"
        case longitude      = "current_long"
        case picture        = "profile_picture"
        case terms
        case policy
        case subscribed
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(String.self, forKey: .id)
        self.accessToken = try container.decodeIfPresent(String.self, forKey: .accessToken)
        self.email = try container.decodeIfPresent(String.self, forKey: .email)
        self.firstName = try container.decodeIfPresent(String.self, forKey: .firstName)
        self.lastName = try container.decodeIfPresent(String.self, forKey: .lastName)
        self.googleID = try container.decodeIfPresent(String.self, forKey: .googleID)
        self.latitude = try container.decodeIfPresent(Float.self, forKey: .latitude)
        self.longitude = try container.decodeIfPresent(Float.self, forKey: .longitude)
        self.picture = try container.decodeIfPresent(String.self, forKey: .picture)
        self.terms = try container.decodeIfPresent(Bool.self, forKey: .terms)
        self.policy = try container.decodeIfPresent(Bool.self, forKey: .policy)
        self.subscribed = try container.decodeIfPresent(Bool.self, forKey: .subscribed)
    }
}


extension User {
    func clear() {
        User.current = nil
    }
    
    func isGuestUser() -> Bool {
        return User.current?.id == nil ? true : false
    }
}


struct UserToken: Codable {
    var id: String?
    var createdAt: String?
    var userID: String?
    var updatedAt: String?
    var deviceToken: String?
    var deviceType: String?

    enum CodingKeys: String, CodingKey {
        case id
        case deviceType     = "device_type"
        case userID         = "user_id"
        case createdAt
        case updatedAt
        case deviceToken    = "device_token"
    }
}
