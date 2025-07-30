//
//  APIClient+Google.swift
//  Kordiis
//
//  Created by Ignacio Arias on 23/07/2025.
//

import Foundation

extension APIClient {
    enum Google {}
}

extension APIClient.Google {
    struct GetToken: APIRequest {
        typealias ResponseType = Token

        var method: HTTPMethod { return .get }
        var path: String { "oauth-token" }
    }

    struct YTUpload: APIRequest {
        typealias ResponseType = Token

        var method: HTTPMethod { return .post }
        var path: String { "oauth-token" }
    }
}
