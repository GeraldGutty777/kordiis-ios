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
}

//"User": {
//      "properties": {
//        "password": {
//          "type": "string",
//          "format": "password",
//          "example": "examplePassword"
//        },
//        "device_type": {
//          "type": "string",
//          "example": "android"
//        },
//        "device_token": {
//          "type": "string",
//          "format": "uuid",
//          "example": "d290f1ee-6c54-4b01-90e6-d701748f0851"
//        },
//        "created_datetime": {
//          "type": "string",
//          "format": "int32",
//          "example": "2016-08-29T09:12:33.001Z"
//        },
//        "updated_datetime": {
//          "type": "string",
//          "format": "int32",
//          "example": "2016-08-29T09:12:33.001Z"
//        },
//      }
//    },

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
