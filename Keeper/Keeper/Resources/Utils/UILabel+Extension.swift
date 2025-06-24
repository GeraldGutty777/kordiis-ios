//
//  UILabel+Extension.swift
//  Kordiis
//
//  Created by Ignacio Arias on 24/06/2025.
//

import UIKit

final class UrbanistRegularLabel: UILabel {

    @IBInspectable var size: CGFloat = 1 {
        didSet {
            configureFontWihSize()
        }
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func configureFontWihSize() {
        font = .Urbanist.regular(withSize: size)
    }
}

final class UrbanistMediumLabel: UILabel {

    @IBInspectable var size: CGFloat = 1 {
        didSet {
            configureFontWihSize()
        }
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func configureFontWihSize() {
        font = .Urbanist.medium(withSize: size)
    }
}

final class UrbanistSemiboldLabel: UILabel {

    @IBInspectable var size: CGFloat = 1 {
        didSet {
            configureFontWihSize()
        }
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func configureFontWihSize() {
        font = .Urbanist.semibold(withSize: size)
    }
}

final class UrbanistBoldLabel: UILabel {

    @IBInspectable var size: CGFloat = 1 {
        didSet {
            configureFontWihSize()
        }
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func configureFontWihSize() {
        font = .Urbanist.bold(withSize: size)
    }
}
