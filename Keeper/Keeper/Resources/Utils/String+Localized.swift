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

extension String {
    var isValidEmail: Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: self) && isEmpty == false
    }
}

class LocalizedLabel: UILabel {
    
    @IBInspectable var uppercased: Bool = false
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.text = uppercased ? text?.localized.uppercased() : text?.localized
    }
}
