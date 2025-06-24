//
//  AuthenticationManagment.swift
//  Kordiis
//
//  Created by Ignacio Arias on 24/06/2025.
//

import Foundation

final class AuthenticationManager {

    static let shared = AuthenticationManager()

    private let userDefaultsMapper = UserDefaultsMapper()

    private init() { }

    // MARK: Public Functions

    func isFirstTimeUsed() -> Bool {
        if let _ = userDefaultsMapper.getData(for: .appFirstTimeUsed) {
            return false
        } else {
            userDefaultsMapper.setData(for: .appFirstTimeUsed, data: true)
            return true
        }
    }

    func isLogged() -> Bool {
        if let _ = userDefaultsMapper.getData(for: .appFirstTimeUsed) {
            return false
        } else {
            userDefaultsMapper.setData(for: .appFirstTimeUsed, data: true)
            return true
        }
    }

}
