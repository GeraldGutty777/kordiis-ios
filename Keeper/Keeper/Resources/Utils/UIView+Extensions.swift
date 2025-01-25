//
//  UIView+Extensions.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

extension UIView {
    
    func addSubviews(_ views: [UIView]) {
        views.forEach {
            self.addSubview($0)
        }
    }
    
}

extension UIStackView {
    
    func addArrangeSubviews(_ views: [UIView]) {
        views.forEach {
            self.addArrangedSubview($0)
        }
    }
    
}
