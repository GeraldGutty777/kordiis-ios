//
//  APIClient+User.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import Foundation
import FirebaseMessaging
import UIKit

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
        var picture: String?

        var method: HTTPMethod { return .post }
        var path: String { "register" }

        var parameters: [String : Any?]? {
            return [
                "first_name" : firstName,
                "last_name" : lastName,
                "email" : email,
                "password" : password,
                "profile_picture" : picture,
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

        var id:             String?
        var name:           String?
        var lastname:       String?
        var phoneNumber:    String?
        var picture:        String?
        var terms:          Bool?
        var policy:         Bool?

        var method: HTTPMethod { return .post }
        var path: String { "edit_user" }

        var parameters: [String : Any?]? {
            return [
                "id"                : id,
                "first_name"        : name,
                "last_name"         : lastname,
                "phone_number"      : phoneNumber,
                "profile_picture"   : picture,
                "terms"             : terms,
                "policy"            : policy,
            ]
        }
    }

    struct Logout: APIRequest {
        typealias ResponseType = GenericResponse

        var userID: String?
        var token: String?

        var method: HTTPMethod { return .post }
        var path: String { "logout" }
    }

    struct RegisterDeviceToken: APIRequest {
        typealias ResponseType = GenericResponse

        var userID: String?

        var method: HTTPMethod { return .post }
        var path: String { "register_device_token" }

        var parameters: [String : Any?]? {
            return [
                "user_id" : userID,
                "device_token" : Messaging.messaging().fcmToken,
                "device_type" : "iOS",
            ]
        }
    }

    struct ForgotPassword: APIRequest {
        typealias ResponseType = GenericResponse

        var email: String?

        var method: HTTPMethod { return .post }
        var path: String { "forgot_password" }
        
        var parameters: [String : Any?]? {
            return [
                "email" : email,
            ]
        }
    }

    struct ChangePassword: APIRequest {
        typealias ResponseType = GenericResponse

        var currentPassword: String?
        var newPassword: String?

        var method: HTTPMethod { return .post }
        var path: String { "edit_password" }

        var parameters: [String : Any?]? {
            return [
                "current_password"  : currentPassword,
                "new_password"      : newPassword,
            ]
        }
    }

    struct DeleteAccount: APIRequest {
        typealias ResponseType = GenericResponse

        var email: String?

        var method: HTTPMethod { return .delete }
        var path: String { "forgot_password" }
        
        var parameters: [String : Any?]? {
            return [
                "email" : email,
            ]
        }
    }
}
