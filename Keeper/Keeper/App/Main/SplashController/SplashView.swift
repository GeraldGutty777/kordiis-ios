//
//  SplashView.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

class SplashView: UIView {
    
    lazy private var titleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "APP_NAME".localized
        label.font = UIFont.boldSystemFont(ofSize: 48)
        label.textColor = .white
        return label
    }()
    
    lazy private var appImageView: UIImageView = {
        let imageView = UIImageView(frame: .zero)
        imageView.image = UIImage(named: "splashApp_ic")
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .black
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        appImageView.translatesAutoresizingMaskIntoConstraints = false
        
        self.addSubviews([appImageView,titleLabel])
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor, constant: 30),
            titleLabel.centerYAnchor.constraint(equalTo: appImageView.centerYAnchor)
        ])
        
        NSLayoutConstraint.activate([
            appImageView.trailingAnchor.constraint(equalTo: titleLabel.leadingAnchor, constant: -12.5),
            appImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            appImageView.widthAnchor.constraint(equalToConstant: 54),
            appImageView.heightAnchor.constraint(equalToConstant: 54)
        ])
    }
}
