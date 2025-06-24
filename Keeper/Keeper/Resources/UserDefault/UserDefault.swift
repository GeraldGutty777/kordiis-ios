//
//  Koordis.swift
//  Kordiis
//
//  Created by Ignacio Arias on 24/06/2025.
//

import Foundation

enum UserDefaultsKey {
    case currentLanguage, appFirstTimeUsed, currentUser

    private var key : String {
        switch self {
        case .currentLanguage: return "CURRENT_LANGUAGE"
        case .appFirstTimeUsed: return "APP_FIRST_TIME_USED"
        case .currentUser: return "CURRENT_USER"
        }
    }

    func getKey() -> String {
        guard let displayName = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String else { return "" }
        return "\(displayName)-\(self.key)"
    }
}

protocol UserDefaultsMappeable {
    var userDefaults: UserDefaults { get }
}

extension UserDefaultsMappeable {
    var userDefaults: UserDefaults {
        return UserDefaults.standard
    }
}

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
