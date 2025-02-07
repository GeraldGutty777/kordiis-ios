//
//  SplashView.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

class SplashView: UIView {
    
    lazy private var keeperImage: UIImageView = {
        let imageView = UIImageView(frame: .zero)
        imageView.image = UIImage(named: "splashTitleApp_ic")
        return imageView
    }()
    
    lazy private var appImageView: UIImageView = {
        let imageView = UIImageView(frame: .zero)
        imageView.image = UIImage(named: "splashApp_ic")
        return imageView
    }()
    
    lazy private var backgroundImageView: UIImageView = {
        let imageView = UIImageView(frame: .zero)
        imageView.image = UIImage(named: "background_ic")
        imageView.contentMode = .scaleAspectFill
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
        keeperImage.translatesAutoresizingMaskIntoConstraints = false
        appImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        self.addSubviews([backgroundImageView, appImageView, keeperImage])
        
        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: self.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        ])
        
        NSLayoutConstraint.activate([
            keeperImage.centerXAnchor.constraint(equalTo: centerXAnchor, constant: 30),
            keeperImage.centerYAnchor.constraint(equalTo: appImageView.centerYAnchor)
        ])
        
        NSLayoutConstraint.activate([
            appImageView.trailingAnchor.constraint(equalTo: keeperImage.leadingAnchor, constant: -12.5),
            appImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            appImageView.widthAnchor.constraint(equalToConstant: 54),
            appImageView.heightAnchor.constraint(equalToConstant: 54)
        ])
    }
}
