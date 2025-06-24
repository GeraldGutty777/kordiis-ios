//
//  UIFonts+Extension.swift
//  Kordiis
//
//  Created by Ignacio Arias on 24/06/2025.
//

import UIKit

extension UIFont {
    struct Urbanist {
        static func regular(withSize size: CGFloat) -> UIFont {
            return UIFont(name: "Urbanist-Regular", size: size)!
        }

        static func medium(withSize size: CGFloat) -> UIFont {
            return UIFont(name: "Urbanist-Medium", size: size)!
        }

        static func semibold(withSize size: CGFloat) -> UIFont {
            return UIFont(name: "Urbanist-SemiBold", size: size)!
        }

        static func bold(withSize size: CGFloat) -> UIFont {
            return UIFont(name: "Urbanist-Bold", size: size)!
        }
    }
}
