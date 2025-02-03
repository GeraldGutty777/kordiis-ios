//
//  FontNames.swift
//  Keeper
//
//  Created by Matias Castillo on 30/01/2025.
//

import UIKit

extension UIFont {
    enum FontNames: String {
        case UrbanistBlack = "Urbanist-Black"
        case UrbanistBlackItalic = "Urbanist-BlackItalic"
        case UrbanistBold = "Urbanist-Bold"
        case UrbanistBoldItalic = "Urbanist-BoldItalic"
        case UrbanistExtraBold = "Urbanist-ExtraBold"
        case UrbanistExtraBoldItalic = "Urbanist-ExtraBoldItalic"
        case UrbanistExtraLight = "Urbanist-ExtraLight"
        case UrbanistExtraLightItalic = "Urbanist-ExtraLightItalic"
        case UrbanistItalic = "Urbanist-Italic"
        case UrbanistLight = "Urbanist-Light"
        case UrbanistLightItalic = "Urbanist-LightItalic"
        case UrbanistMedium = "Urbanist-Medium"
        case UrbanistMediumItalic = "Urbanist-MediumItalic"
        case UrbanistRegular = "Urbanist-Regular"
        case UrbanistSemiBold = "Urbanist-SemiBold"
        case UrbanistSemiBoldItalic = "Urbanist-SemiBoldItalic"
        case UrbanistThin = "Urbanist-Thin"
        case UrbanistThinItalic = "Urbanist-ThinItalic"
    }
}

extension UIFont {
    convenience init(fontName: FontNames, size: CGFloat) {
        self.init(name: fontName.rawValue, size: size)!
    }
    
    static func printAllFonts() {
        let fontFamilyNames = UIFont.familyNames
        for familyName in fontFamilyNames {
            print("------------------------------")
            print("Font Family Name = [\(familyName)]")
            let names = UIFont.fontNames(forFamilyName: familyName)
            print("Font Names = [\(names)]")
        }
    }
}
