//
//  Custom+Buttons.swift
//  Keeper
//
//  Created by Matias Castillo on 08/02/2025.
//

import Foundation
import UIKit

final class WhiteButton: UIButton {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        buttonSetup()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        buttonSetup()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
    }
    
    private func buttonSetup() {
        titleLabel?.font = UIFont.init(fontName: .UrbanistSemiBold, size: 16)
        titleLabel?.textColor = .black
        backgroundColor = .white
        layer.cornerRadius = frame.height / 2
        
        setTitleColor(.black, for: .normal)
        setTitleColor(.black, for: .selected)
        setTitleColor(.black, for: .highlighted)
    }
}
