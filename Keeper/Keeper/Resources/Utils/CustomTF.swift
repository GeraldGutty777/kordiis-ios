//
//  CustomTF.swift
//  Kordiis
//
//  Created by Ignacio Arias on 17/07/2025.
//

import UIKit

class CustomEmailTF: UITextField {

    override func awakeFromNib() {
        super.awakeFromNib()

        attributedPlaceholder = NSAttributedString(
            string: "ENTER_EMAIL".localized,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.blue60]
        )
        font = UIFont.init(fontName: .UrbanistMedium, size: 16)
        textColor = .blue60
        textContentType = .emailAddress
        keyboardType = .emailAddress
        autocapitalizationType = .none
        backgroundColor = .clear
        layer.borderWidth = 1
        layer.borderColor = UIColor.blue60.cgColor
        layer.cornerRadius = 8
    }
}

class CustomButton: UIButton {

    override func awakeFromNib() {
        super.awakeFromNib()

        setTitleColor(.black, for: .normal)
        backgroundColor = .white
        titleLabel?.font = .Urbanist.semibold(withSize: 16)
    }
}
