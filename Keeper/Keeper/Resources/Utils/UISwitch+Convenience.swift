//
//  UISwitch+Convenience.swift
//  Keeper
//
//  Created by Matias Castillo on 25/03/2025.
//

import Foundation
import UIKit

extension UISwitch {
    func set(width: CGFloat = 33, height: CGFloat = 18) {
        let standardHeight: CGFloat = height
        let standardWidth: CGFloat = width

        let heightRatio = height / standardHeight
        let widthRatio = width / standardWidth

        transform = CGAffineTransform(scaleX: 0.75, y: 0.70)
    }
}
