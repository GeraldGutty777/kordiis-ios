//
//  Google.swift
//  Kordiis
//
//  Created by Ignacio Arias on 23/07/2025.
//

import Foundation
import UIKit

struct Token: Codable {
    var id: String?
    var token: String?
    var createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case token
        case createdAt
    }
}
