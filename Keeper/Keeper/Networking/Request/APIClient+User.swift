//
//  APIClient+User.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import Foundation

extension APIClient {
    enum Authentication {}
}

extension APIClient.Authentication {
    struct Register: APIRequest {
        typealias ResponseType = User

        var firstName: String?
        var lastName: String?
        var email: String?
        var password: String?

        var method: HTTPMethod { return .post }
        var path: String { "register" }

        var parameters: [String : Any?]? {
            return [
                "first_name" : firstName,
                "last_name" : lastName,
                "email" : email,
                "password" : password,
            ]
        }
    }

    struct Login: APIRequest {
        typealias ResponseType = User

        var email: String?
        var password: String?

        var method: HTTPMethod { return .post }
        var path: String { "login" }

        var parameters: [String : Any?]? {
            return [
                "email" : email,
                "password" : password
            ]
        }
    }

    struct EditProfile: APIRequest {
        typealias ResponseType = User

        var fullName:       String?
        var email:          String?
        var phoneNumber:    String?
        var profilePicture: String?
        var bannerPicture:  String?
        var gender:         String?

        var method: HTTPMethod { return .post }
        var path: String { "edit_user" }

        var parameters: [String : Any?]? {
            return [
                "fullname"        : fullName,
                "email"           : email,
                "phone_number"    : phoneNumber,
                "profile_picture" : profilePicture,
                "banner_picture"  : bannerPicture,
                "gender"          : gender
                
            ]
        }
    }
}
