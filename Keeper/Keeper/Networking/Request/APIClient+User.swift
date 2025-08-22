//
//  APIClient+User.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import Foundation
import FirebaseMessaging
import Alamofire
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

    static func EditUser(
        userID: String? = nil,
        name: String? = nil,
        lastname: String? = nil,
        picture: String? = nil,
        completion: ((_ user: User?, _ error: Error?) -> Void)? ) {

        let url = APIClient.BASE_URL + "edit_user"
            let headers: HTTPHeaders = [ "Content-Type": "multipart/form-data",
                                         "Authorization" : "\(User.current?.accessToken ?? "")" ]

        AF.upload(multipartFormData: { mfd in

            if let dataID = userID?.data(using: .utf8) {
                mfd.append(dataID, withName: "id")
            }

            if let dataName = name?.data(using: .utf8) {
                mfd.append(dataName, withName: "first_name")
            }
            
            if let dataName = lastname?.data(using: .utf8) {
                mfd.append(dataName, withName: "last_name")
            }

            if let picture {
                    if let imageData = Data(base64Encoded: picture, options: .ignoreUnknownCharacters),
                       let image = UIImage(data: imageData),
                       let jpegData = image.jpegData(compressionQuality: 1) {
                        mfd.append(jpegData, withName: "photos", fileName: "image.jpg", mimeType: "image/jpeg")
                    } else {
                        print("Failed to process image")
                    }
            }

        }, to: url, method: .post, headers: headers)
        .responseData { (result) in
            switch result.result {
            case .success(let upload):
                let decoder = JSONDecoder()
                do {
                    let user = try decoder.decode(User.self, from: upload)
                    if user.id != nil {
                        completion?(user, nil)
                    } else {
                        completion?(nil, nil)
                    }
                } catch {
                    print("parsing error")
                    completion?(nil, nil)
                }
            case .failure(_) : break
            }
        }
    }
}
