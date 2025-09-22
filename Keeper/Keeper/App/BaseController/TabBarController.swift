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
    func didLongapCenterButton()
}

class CustomTabBar: UIView {

    weak var delegate: CustomTabBarDelegate?

    private let blurEffectView: UIVisualEffectView = {
        let blurEffect = UIBlurEffect(style: .dark)
        let view = UIVisualEffectView(effect: blurEffect)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let blurEffectSettingsView: UIVisualEffectView = {
        let blurEffect = UIBlurEffect(style: .dark)
        let view = UIVisualEffectView(effect: blurEffect)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let blurEffectOptionsView: UIVisualEffectView = {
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

    private let containerSettingsView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    private let containerOptionsView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    let centerButton: UIButton = {
        let button = UIButton(type: .custom)
//        button.backgroundColor = .red90
        button.layer.cornerRadius = 30
//        button.contentEdgeInsets = .init(top: 10, left: 10, bottom: 10, right: 10)
//        button.imageView?.contentMode = .scaleAspectFill
        button.setImage(.playIc, for: .normal)
        return button
    }()

    private let micIcon: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "mic.fill"))
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let volIcon: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "ic_volume"))
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let micLabel: UILabel = {
        let label = UILabel()
        label.text = "iPhone Mic"
        label.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        label.textColor = .darkGrey90
        return label
    }()

    private let startEventLabel: UILabel = {
        let label = UILabel()
        label.text = "Start Event"
        label.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        label.textColor = .white80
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
        button.setImage(UIImage(named: "gear_ic"), for: .normal)
        button.tintColor = .white
        return button
    }()

    private let menuButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "list_ic"), for: .normal)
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
        label.isHidden = false
        return label
    }()

    let haptic = UISelectionFeedbackGenerator()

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
        containerSettingsView.layer.cornerRadius = 20
        containerOptionsView.layer.cornerRadius = 20

        micStackView.addArrangedSubview(volIcon)
        micStackView.addArrangedSubview(micIcon)
        micStackView.addArrangedSubview(micLabel)

        addSubview(blurEffectView)
        addSubview(micStackView)
        addSubviews([containerSettingsView, containerOptionsView])
        containerSettingsView.addSubviews([blurEffectSettingsView, settingsButton])
        containerOptionsView.addSubviews([blurEffectOptionsView, menuButton])
        addSubview(centerViewButton)
        centerViewButton.addSubview(centerButton)
        addSubview(badgeLabel)
        addSubview(startEventLabel)

        // Acción rápida: touchUpInside
        centerButton.addTarget(self, action: #selector(centerButtonTapped), for: .touchUpInside)

        // Acción larga: Long Press de 3 segundos
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(longPressAction(_:)))
        longPress.minimumPressDuration = 3
        centerButton.addGestureRecognizer(longPress)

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
        startEventLabel.translatesAutoresizingMaskIntoConstraints = false
        containerSettingsView.translatesAutoresizingMaskIntoConstraints = false
        containerOptionsView.translatesAutoresizingMaskIntoConstraints = false
        blurEffectOptionsView.translatesAutoresizingMaskIntoConstraints = false
        blurEffectSettingsView.translatesAutoresizingMaskIntoConstraints = false

        centerButton.layer.masksToBounds = true
        containerSettingsView.layer.masksToBounds = true
        containerSettingsView.clipsToBounds = true
        containerOptionsView.layer.masksToBounds = true
        containerOptionsView.clipsToBounds = true
        badgeLabel.layer.masksToBounds = true
        badgeLabel.clipsToBounds = true

        NSLayoutConstraint.activate([
            blurEffectView.topAnchor.constraint(equalTo: topAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: bottomAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: trailingAnchor),

            centerViewButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerViewButton.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -30),
            centerViewButton.widthAnchor.constraint(equalToConstant: 70),
            centerViewButton.heightAnchor.constraint(equalToConstant: 70),

            centerButton.leadingAnchor.constraint(equalTo: centerViewButton.leadingAnchor, constant: 6),

            centerButton.trailingAnchor.constraint(equalTo: centerViewButton.trailingAnchor, constant: -6),
            centerButton.topAnchor.constraint(equalTo: centerViewButton.topAnchor, constant: 6),
            centerButton.bottomAnchor.constraint(equalTo: centerViewButton.bottomAnchor, constant: -6),

            startEventLabel.centerXAnchor.constraint(equalTo: centerViewButton.centerXAnchor),
            startEventLabel.topAnchor.constraint(equalTo: centerViewButton.bottomAnchor, constant: 8),

            micStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            micStackView.bottomAnchor.constraint(equalTo: centerButton.bottomAnchor, constant: 15),

            containerSettingsView.trailingAnchor.constraint(equalTo: menuButton.leadingAnchor, constant: -15),
            containerSettingsView.heightAnchor.constraint(equalToConstant: 40),
            containerSettingsView.widthAnchor.constraint(equalToConstant: 40),
            containerSettingsView.bottomAnchor.constraint(equalTo: centerButton.bottomAnchor, constant: 15),

            blurEffectSettingsView.trailingAnchor.constraint(equalTo: containerSettingsView.trailingAnchor, constant:  0),
            blurEffectSettingsView.leadingAnchor.constraint(equalTo: containerSettingsView.leadingAnchor, constant:  0),
            blurEffectSettingsView.topAnchor.constraint(equalTo: containerSettingsView.topAnchor, constant:  0),
            blurEffectSettingsView.bottomAnchor.constraint(equalTo: containerSettingsView.bottomAnchor, constant:  0),

            settingsButton.centerXAnchor.constraint(equalTo: containerSettingsView.centerXAnchor),
            settingsButton.centerYAnchor.constraint(equalTo: containerSettingsView.centerYAnchor),

            containerOptionsView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            containerOptionsView.heightAnchor.constraint(equalToConstant: 40),
            containerOptionsView.widthAnchor.constraint(equalToConstant: 40),
            containerOptionsView.bottomAnchor.constraint(equalTo: centerButton.bottomAnchor, constant: 15),

            blurEffectOptionsView.trailingAnchor.constraint(equalTo: containerOptionsView.trailingAnchor, constant:  0),
            blurEffectOptionsView.leadingAnchor.constraint(equalTo: containerOptionsView.leadingAnchor, constant:  0),
            blurEffectOptionsView.topAnchor.constraint(equalTo: containerOptionsView.topAnchor, constant:  0),
            blurEffectOptionsView.bottomAnchor.constraint(equalTo: containerOptionsView.bottomAnchor, constant:  0),

            menuButton.centerXAnchor.constraint(equalTo: containerOptionsView.centerXAnchor),
            menuButton.centerYAnchor.constraint(equalTo: containerOptionsView.centerYAnchor),

            badgeLabel.topAnchor.constraint(equalTo: containerOptionsView.topAnchor, constant: -5),
            badgeLabel.trailingAnchor.constraint(equalTo: containerOptionsView.trailingAnchor, constant: 5),
            badgeLabel.widthAnchor.constraint(equalToConstant: 20),
            badgeLabel.heightAnchor.constraint(equalToConstant: 20),
        ])
    }

    @objc private func centerButtonTapped() {
        haptic.prepare()
        haptic.selectionChanged()
        delegate?.didTapCenterButton()
    }

    @objc func longPressAction(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            haptic.prepare()
            haptic.selectionChanged()
            delegate?.didLongapCenterButton()
        }
    }

    @objc private func tabTapped(_ sender: UIButton) {
        if sender == settingsButton {
            if settingsButton.currentImage == UIImage(systemName: "xmark") {
                settingsButton.setImage(UIImage(named: "gear_ic"), for: .normal)
                delegate?.didSelectTab(0)
            } else {
                settingsButton.setImage(UIImage(systemName: "xmark"), for: .normal)
                menuButton.setImage(UIImage(named: "list_ic"), for: .normal) // Reset menu icon if needed
                delegate?.didSelectTab(1)

                if menuButton.currentImage == UIImage(systemName: "xmark") {
                    menuButton.setImage(UIImage(named: "list_ic"), for: .normal)
                }
            }
        } else if sender == menuButton {
            if menuButton.currentImage == UIImage(systemName: "xmark") {
                menuButton.setImage(UIImage(named: "list_ic"), for: .normal)
                delegate?.didSelectTab(0)
            } else {
                menuButton.setImage(UIImage(systemName: "xmark"), for: .normal)
                settingsButton.setImage(UIImage(named: "gear_ic"), for: .normal)
                delegate?.didSelectTab(2)

                if menuButton.currentImage == UIImage(systemName: "xmark") {
                    settingsButton.setImage(UIImage(named: "gear_ic"), for: .normal)
                }
            }
        }
    }
}



class CustomTabBarController: UITabBarController, CustomTabBarDelegate {

    let customTabBar = CustomTabBar()
    private var centerButtonTapped = false

    override func viewDidLoad() {
        super.viewDidLoad()

        let profileVC = UINavigationController(rootViewController: SettingsViewController())
        let someOtherVC = UINavigationController(rootViewController: ActiveCameraViewController())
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
        if centerButtonTapped {
            centerButtonTapped = false
            NotificationCenter.default.post(name: .buttonCameraFinish, object: nil)
            self.customTabBar.centerButton.setImage(.playIc, for: .normal)
        } else {
            centerButtonTapped = true
            NotificationCenter.default.post(name: .buttonCameraPress, object: nil)
            self.customTabBar.centerButton.setImage(.stopIc, for: .normal)
        }
    }

    func didLongapCenterButton() {
        NotificationCenter.default.post(name: .buttonCameraLongPress, object: nil)
    }
}
