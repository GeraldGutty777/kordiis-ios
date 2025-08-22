//
//  KordiisNotification.swift
//  Kordiis
//
//  Created by Ignacio Arias on 19/08/2025.
//

import Foundation

struct KordiisNotification: Codable {

    var userFullname        : String?
    var room                : String?
    var userProfilePicture  : String?
    var type                : String?

    enum CodingKeys: String, CodingKey {
        case type
        case room
        case userFullname       = "User_fullname"
        case userProfilePicture = "User_profile_picture"
    }
}
