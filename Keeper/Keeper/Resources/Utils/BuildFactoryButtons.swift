//
//  BuildFactoryButtons.swift
//  Keeper
//
//  Created by Matias Castillo on 10/04/2025.
//

import Foundation

import UIKit

enum BuildFactoryButtons {
    static func buildTitle(text: String, color: UIColor = .white, customFont: UIFont? = UIFont(fontName: .UrbanistMedium, size: 30)) -> UILabel {
        
        let textLabel = UILabel()
        textLabel.text = text
        textLabel.textColor = color
        textLabel.font = customFont
        
        return textLabel
    }
}
