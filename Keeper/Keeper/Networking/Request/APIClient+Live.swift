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
        let type: TokenType?

        var method: HTTPMethod { return .post }
        var path: String { "livekit/token" }

        var parameters: [String : Any?]? {
            return [
                "roomName"  : roomName,
                "identity"  : identity,
                "type_event": type?.rawValue
            ]
        }
    }

    struct KickLive: APIRequest {
        typealias ResponseType = GenericResponse

        let roomName: String?
        let identity: String?

        var method: HTTPMethod { return .post }
        var path: String { "livekit/kick" }

        var parameters: [String : Any?]? {
            return [
                "roomName"  : roomName,
                "identity"  : identity,
            ]
        }
    }

    struct GetParticipants: APIRequest {
        typealias ResponseType = [User]

        let roomName: String?

        var method: HTTPMethod { return .post }
        var path: String { "livekit/participants" }

        var parameters: [String : Any?]? {
            return [
                "roomName"  : roomName,
            ]
        }
    }
}

enum TokenType: String {
    case smart = "smart_event", live = "live_event"
}
