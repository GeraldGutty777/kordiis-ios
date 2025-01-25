//
//  String+Localized.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

extension String {
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
}
