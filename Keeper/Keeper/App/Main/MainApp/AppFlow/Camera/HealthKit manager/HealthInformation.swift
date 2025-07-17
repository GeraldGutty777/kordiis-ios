//
//  HealthInformation.swift
//  Kordiis
//
//  Created by Ignacio Arias on 14/07/2025.
//

import Foundation

final class HealthInformation: NSObject, NSCoding, NSSecureCoding {
    static var supportsSecureCoding = true

    init(date: Date, heartRate: Double) {
        self.date = date
        self.heartRate = heartRate
    }

    init(date: Date, heartRate: UInt8) {
        self.date = date
        self.heartRate = Double(heartRate)
    }

    var date: Date?
    var heartRate: Double?

    enum CodingKeys: String, CodingKey {
        case date                 = "date"
        case heartRate            = "heart_rate"
    }

    func encode(with coder: NSCoder) {
        coder.encode(date, forKey: CodingKeys.date.rawValue)
        coder.encode(heartRate, forKey: CodingKeys.heartRate.rawValue)
    }

    init?(coder decoder: NSCoder) {
        date = decoder.decodeObject(forKey: CodingKeys.date.rawValue) as! Date?
        heartRate = decoder.decodeObject(forKey: CodingKeys.heartRate.rawValue) as! Double?
    }
}
