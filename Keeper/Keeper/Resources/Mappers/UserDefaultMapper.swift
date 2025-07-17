//
//  UserDefaultMapper.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import Foundation

final class UserDefaultsMapper : UserDefaultsMappeable {
    
    func getData(for key: UserDefaultsKey) -> Any? {
        if let savedString = userDefaults.object(forKey: key.getKey()) {
            return savedString
        } else {
            return nil
        }
    }
    
    func setData(for key: UserDefaultsKey, data: Any) {
        userDefaults.set(data, forKey: key.getKey())
    }
    
    func removeData(for key: UserDefaultsKey) {
        userDefaults.removeObject(forKey: key.getKey())
    }
}

extension UserDefaultsMappeable where Self: Codable {
    static var userDefaultsKey: String {
        guard let displayName = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String else { return "" }
        return "\(displayName)_CURRENT_\(String(describing: self))".uppercased()
    }
    
    static var current: Self? {
        get {
            guard
                let userJSON = UserDefaults.standard.object(forKey: userDefaultsKey),
                let userData = try? JSONSerialization.data(withJSONObject: userJSON, options: [])
            else { return nil }
            
            return try? JSONDecoder().decode(Self.self, from: userData)
        }
        set {
            guard
                let data = try? JSONEncoder().encode(newValue),
                let objectJSON = try? JSONSerialization.jsonObject(with: data, options: [])
            else {
                UserDefaults.standard.set(nil, forKey: userDefaultsKey)
                return
            }
            
            UserDefaults.standard.set(objectJSON, forKey: userDefaultsKey)
        }
    }
    
    func save() {
        Self.current = self
    }
    
    func clear() {
        Self.current = nil
    }
}
