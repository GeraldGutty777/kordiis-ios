//
//  AuthorizationView.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

protocol AuthorizationViewDelegate: AnyObject {
    func signUpTapped()
    func loginTapped()
}

class AuthorizationView: UIView {
    
    weak var delegate: AuthorizationViewDelegate?
    
    lazy private var containerView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()
    
    lazy private var buttonsStackView: UIStackView = {
        let stackView = UIStackView(frame: .zero)
        stackView.spacing = 16
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        return stackView
    }()
    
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
    
    lazy private var signUpButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.layer.cornerRadius = 24
        button.setTitleColor(.black, for: .normal)
        button.backgroundColor = .white
        button.setTitle("SIGN_UP".localized, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        return button
    }()
    
    lazy private var loginButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.layer.cornerRadius = 24
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.grey90.cgColor
        button.setTitleColor(.white, for: .normal)
        button.setTitle("LOG_IN".localized, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        return button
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
        containerView.translatesAutoresizingMaskIntoConstraints = false
        keeperImage.translatesAutoresizingMaskIntoConstraints = false
        appImageView.translatesAutoresizingMaskIntoConstraints = false
        buttonsStackView.translatesAutoresizingMaskIntoConstraints = false
        signUpButton.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        self.addSubviews([backgroundImageView, containerView])
        containerView.addSubviews([appImageView, keeperImage, buttonsStackView])
        buttonsStackView.addArrangeSubviews([signUpButton, loginButton])
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: self.topAnchor, constant: 0),
            containerView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: 0),
            containerView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 0),
            containerView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: 0)
        ])
        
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
            appImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 80),
            appImageView.widthAnchor.constraint(equalToConstant: 54),
            appImageView.heightAnchor.constraint(equalToConstant: 54)
        ])
        
        NSLayoutConstraint.activate([
            signUpButton.heightAnchor.constraint(equalToConstant: 48)
        ])
        
        NSLayoutConstraint.activate([
            buttonsStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            buttonsStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            buttonsStackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
        
        setupActions()
    }
    
    private func setupActions() {
        signUpButton.addTarget(self, action: #selector(signUpButtonPressed), for: .touchUpInside)
        loginButton.addTarget(self, action: #selector(loginButtonPressed), for: .touchUpInside)

    }
    
    @objc private func signUpButtonPressed() {
        delegate?.signUpTapped()
    }
    
    @objc private func loginButtonPressed() {
        delegate?.loginTapped()
    }
}
