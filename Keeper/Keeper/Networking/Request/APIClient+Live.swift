//
//  APIClient+Live.swift
//  Kordiis
//
//  Created by Ignacio Arias on 30/07/2025.
//

import Foundation

extension APIClient {
    enum Live {}
}

extension APIClient.Live {
    struct GetToken: APIRequest {
        typealias ResponseType = Token

        let roomName: String?
        let identity: String?

        var method: HTTPMethod { return .post }
        var path: String { "livekit/token" }

        var parameters: [String : Any?]? {
            return [
                "roomName" : roomName,
                "identity" : identity
            ]
        }
    }
}
