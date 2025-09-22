//
//  APIClient+Location.swift
//  Kordiis
//
//  Created by Ignacio Arias on 19/08/2025.
//

import Foundation

extension APIClient {
    enum Location {}
}

extension APIClient.Location {
    struct UpdateLocation: APIRequest {
        typealias ResponseType = User

        let latitude: Double?
        let longitude: Double?

        var method: HTTPMethod { return .post }
        var path: String { "update_location" }
        var log: Bool = false

        var parameters: [String : Any?]? {
            return [
                "current_lat" : latitude,
                "current_long" : longitude
            ]
        }
    }
}
