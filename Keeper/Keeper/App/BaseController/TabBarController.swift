//
//  TabBarController.swift
//  Keeper
//
//  Created by Matias Castillo on 20/02/2025.
//

import UIKit

protocol CustomTabBarDelegate: AnyObject {
    func didSelectTab(_ index: Int)
    func didTapCenterButton()
}

class CustomTabBar: UIView {
    
    weak var delegate: CustomTabBarDelegate?
    
    private let blurEffectView: UIVisualEffectView = {
        let blurEffect = UIBlurEffect(style: .dark)
        let view = UIVisualEffectView(effect: blurEffect)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let centerViewButton: UIView = {
        let view = UIView()
        view.layer.borderWidth = 4
        view.layer.borderColor = UIColor.white.cgColor
        view.backgroundColor = .clear
        view.layer.cornerRadius = 35
        return view
    }()
    
    private let centerButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "record.circle"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = .red
        button.layer.cornerRadius = 30
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.3
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        return button
    }()
    
    private let micIcon: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "mic.fill"))
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let micLabel: UILabel = {
        let label = UILabel()
        label.text = "iPhone Mic"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .white
        return label
    }()
    
    private let micStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 5
        stack.alignment = .center
        return stack
    }()
    
    private let settingsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "gear"), for: .normal)
        button.tintColor = .white
        return button
    }()
    
    private let menuButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "line.horizontal.3"), for: .normal)
        button.tintColor = .white
        return button
    }()
    
    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.text = "2"
        label.font = .systemFont(ofSize: 12, weight: .bold)
        label.textColor = .white
        label.backgroundColor = .red
        label.textAlignment = .center
        label.layer.cornerRadius = 10
        label.clipsToBounds = true
        label.isHidden = false
        return label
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
        backgroundColor = UIColor.black.withAlphaComponent(0.8)
        layer.cornerRadius = 0
        
        micStackView.addArrangedSubview(micIcon)
        micStackView.addArrangedSubview(micLabel)
        
        addSubview(blurEffectView)
        addSubview(micStackView)
        addSubview(settingsButton)
        addSubview(centerViewButton)
        centerViewButton.addSubview(centerButton)
        addSubview(menuButton)
        menuButton.addSubview(badgeLabel)
        
        centerButton.addTarget(self, action: #selector(centerButtonTapped), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        menuButton.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        centerButton.translatesAutoresizingMaskIntoConstraints = false
        micStackView.translatesAutoresizingMaskIntoConstraints = false
        settingsButton.translatesAutoresizingMaskIntoConstraints = false
        menuButton.translatesAutoresizingMaskIntoConstraints = false
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        centerViewButton.translatesAutoresizingMaskIntoConstraints = false
        centerButton.layer.masksToBounds = true
        
        NSLayoutConstraint.activate([
            blurEffectView.topAnchor.constraint(equalTo: topAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: bottomAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            centerViewButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerViewButton.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -25),
            centerViewButton.widthAnchor.constraint(equalToConstant: 70),
            centerViewButton.heightAnchor.constraint(equalToConstant: 70),
            
            centerButton.leadingAnchor.constraint(equalTo: centerViewButton.leadingAnchor, constant: 6),
            
            centerButton.trailingAnchor.constraint(equalTo: centerViewButton.trailingAnchor, constant: -6),
            centerButton.topAnchor.constraint(equalTo: centerViewButton.topAnchor, constant: 6),
            centerButton.bottomAnchor.constraint(equalTo: centerViewButton.bottomAnchor, constant: -6),
            
            micStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            micStackView.bottomAnchor.constraint(equalTo: centerButton.bottomAnchor),
            
            settingsButton.trailingAnchor.constraint(equalTo: menuButton.leadingAnchor, constant: -15),
            settingsButton.bottomAnchor.constraint(equalTo: centerButton.bottomAnchor),
            
            menuButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            menuButton.bottomAnchor.constraint(equalTo: centerButton.bottomAnchor),
            
            badgeLabel.topAnchor.constraint(equalTo: menuButton.topAnchor, constant: -5),
            badgeLabel.trailingAnchor.constraint(equalTo: menuButton.trailingAnchor, constant: 5),
            badgeLabel.widthAnchor.constraint(equalToConstant: 20),
            badgeLabel.heightAnchor.constraint(equalToConstant: 20),
        ])
    }
    
    @objc private func centerButtonTapped() {
        delegate?.didTapCenterButton()
    }
    
    @objc private func tabTapped(_ sender: UIButton) {
        if sender == settingsButton {
            delegate?.didSelectTab(1)
        } else if sender == menuButton {
            delegate?.didSelectTab(2)
        }
    }
}



class CustomTabBarController: UITabBarController, CustomTabBarDelegate {

    private let customTabBar = CustomTabBar()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let profileVC = UIViewController()
        let someOtherVC = UIViewController()
        let menuVC = ProfileViewController()
        
        self.viewControllers = [someOtherVC, profileVC, menuVC]

        self.view.backgroundColor = .clear
        setCustomTabBar()
    }
    
    private func setCustomTabBar() {
        customTabBar.delegate = self
        customTabBar.frame = CGRect(x: 0, y: view.frame.height - 70, width: view.frame.width, height: 70)
        view.addSubview(customTabBar)
    }
    
    func didSelectTab(_ index: Int) {
        selectedIndex = index
    }
    
    func didTapCenterButton() {
        print("Center button tapped")
    }
}
