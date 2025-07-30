//
//  LoginView.swift
//  Keeper
//
//  Created by Matias Castillo on 31/01/2025.
//

import UIKit

protocol LoginViewDelegate: AnyObject {
    func loginTapped(email: String, password: String)
    func loginGoogleTapped()
    func forgotPasswordTapped()
    func signUpTapped()
}

protocol LoginViewProtocol: AnyObject {
    func updateLoginButton(isEnabled: Bool)
}

final class LoginView: UIView, LoginViewProtocol {

    weak var delegate: LoginViewDelegate?
    private var presenter: LoginPresenterProtocol?

    lazy private var scrollView: UIScrollView = {
        let scrollView = UIScrollView(frame: .zero)
        return scrollView
    }()

    lazy private var dataStackView: UIStackView = {
        let stackView = UIStackView(frame: .zero)
        stackView.axis = .vertical
        stackView.spacing = 32
        return stackView
    }()

    lazy private var containerView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerNameView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerDataEmailView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerEmailView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerDataPasswordView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerPasswordView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var rememberPasswordView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var loginTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "LOG_IN".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 24)
        label.textColor = .white90
        return label
    }()

    lazy private var welcomeBackLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "WELCOME_BACK_TITLE".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 16)
        label.textColor = .grey90
        return label
    }()

    lazy private var emailTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "TITLE_EMAIL_LOGIN".localized
        label.font = UIFont.init(fontName: .UrbanistMedium, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var passwordTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "TITLE_PASSWORD_LOGIN".localized
        label.font = UIFont.init(fontName: .UrbanistMedium, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var emailTextField: UITextField = {
        let textField = UITextField(frame: .zero)
        textField.attributedPlaceholder = NSAttributedString(
            string: "ENTER_EMAIL".localized,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.blue60]
        )
        textField.font = UIFont.init(fontName: .UrbanistMedium, size: 16)
        textField.textColor = .blue60
        textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        textField.textContentType = .emailAddress
        textField.keyboardType = .emailAddress
        textField.autocapitalizationType = .none
        return textField
    }()

    lazy private var passwordTextField: UITextField = {
        let textField = UITextField(frame: .zero)
        textField.attributedPlaceholder = NSAttributedString(
            string: "CREATE_PASSWORD".localized,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.blue60]
        )
        textField.font = UIFont.init(fontName: .UrbanistMedium, size: 16)
        textField.textColor = .blue60
        textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        textField.isSecureTextEntry = true
        return textField
    }()

    lazy private var rememberAccountLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "REMEBEMBER_LOGIN".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var accountLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "NOT_AN_ACCOUNT".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 14)
        label.textColor = .darkGrey90
        return label
    }()

    lazy private var loginButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setTitle("LOG_IN".localized, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        return button
    }()

    lazy private var googleButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setImage(UIImage(named: "google_ic"), for: .normal)
        button.setTitle("   " + "LOGIN_ACCOUNT_GOOGLE".localized, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        return button
    }()

    lazy private var accountButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setTitle("SIGN_UP".localized, for: .normal)
        button.setTitleColor(.white90, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistMedium, size: 14)
        return button
    }()

    lazy private var markButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setImage(UIImage(systemName: "square"), for: .normal)
        button.setImage(UIImage(systemName: "checkmark.square.fill"), for: .selected)
        button.tintColor = .white
        button.addTarget(self, action: #selector(toggleCheckbox), for: .touchUpInside)
        return button
    }()

    lazy private var forgotPasswordButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setTitle("FORGOT_PASSWORD".localized, for: .normal)
        button.setTitleColor(.white90, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistRegular, size: 14)
        return button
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

    func setupPresenter(_ presenter: LoginPresenterProtocol) {
        self.presenter = presenter
        presenter.attachView(self)
    }

    private func setupView() {
        setupConstraints()
        setupStyles()
        setupActions()
    }

    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        containerView.translatesAutoresizingMaskIntoConstraints = false
        dataStackView.translatesAutoresizingMaskIntoConstraints = false
        containerNameView.translatesAutoresizingMaskIntoConstraints = false
        containerEmailView.translatesAutoresizingMaskIntoConstraints = false
        containerPasswordView.translatesAutoresizingMaskIntoConstraints = false
        loginTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        welcomeBackLabel.translatesAutoresizingMaskIntoConstraints = false
        emailTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        passwordTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        passwordTextField.translatesAutoresizingMaskIntoConstraints = false
        accountLabel.translatesAutoresizingMaskIntoConstraints = false
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        googleButton.translatesAutoresizingMaskIntoConstraints = false
        accountButton.translatesAutoresizingMaskIntoConstraints = false
        appImageView.translatesAutoresizingMaskIntoConstraints = false
        rememberPasswordView.translatesAutoresizingMaskIntoConstraints = false
        markButton.translatesAutoresizingMaskIntoConstraints = false
        forgotPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        rememberAccountLabel.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false

        self.addSubviews([backgroundImageView, scrollView])
        scrollView.addSubview(containerView)
        containerView.addSubviews([appImageView, loginTitleLabel, welcomeBackLabel, dataStackView, rememberPasswordView, loginButton, googleButton, accountLabel, accountButton])
        dataStackView.addArrangeSubviews([containerDataEmailView, containerDataPasswordView])
        containerDataEmailView.addSubviews([emailTitleLabel, containerEmailView])
        containerDataPasswordView.addSubviews([passwordTitleLabel, containerPasswordView])
        rememberPasswordView.addSubviews([markButton, rememberAccountLabel, forgotPasswordButton])
        containerEmailView.addSubview(emailTextField)
        containerPasswordView.addSubview(passwordTextField)

        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: self.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        ])

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: self.safeAreaLayoutGuide.topAnchor, constant: 0),
            scrollView.bottomAnchor.constraint(equalTo: self.safeAreaLayoutGuide.bottomAnchor, constant: 0),
            scrollView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 0),
            scrollView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: 0),
        ])

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 0),
            containerView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: 0),
            containerView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 0),
            containerView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: 0),
            containerView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, multiplier: 1)
        ])

        NSLayoutConstraint.activate([
            appImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            appImageView.bottomAnchor.constraint(equalTo: loginTitleLabel.topAnchor, constant: -24),
            appImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            appImageView.heightAnchor.constraint(equalToConstant: 32),
            appImageView.widthAnchor.constraint(equalToConstant: 32)
        ])

        NSLayoutConstraint.activate([
            loginTitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            loginTitleLabel.bottomAnchor.constraint(equalTo: welcomeBackLabel.topAnchor, constant: -8),
        ])

        NSLayoutConstraint.activate([
            welcomeBackLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            welcomeBackLabel.bottomAnchor.constraint(equalTo: dataStackView.topAnchor, constant: -32),
        ])

        NSLayoutConstraint.activate([
            dataStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            dataStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            dataStackView.bottomAnchor.constraint(equalTo: rememberPasswordView.topAnchor, constant: -20),
        ])

        NSLayoutConstraint.activate([
            emailTitleLabel.topAnchor.constraint(equalTo: containerDataEmailView.topAnchor, constant: 0),
            emailTitleLabel.bottomAnchor.constraint(equalTo: containerEmailView.topAnchor, constant: -6),
            emailTitleLabel.leadingAnchor.constraint(equalTo: containerDataEmailView.leadingAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            containerEmailView.leadingAnchor.constraint(equalTo: containerDataEmailView.leadingAnchor, constant: 0),
            containerEmailView.trailingAnchor.constraint(equalTo: containerDataEmailView.trailingAnchor, constant: 0),
            containerEmailView.bottomAnchor.constraint(equalTo: containerDataEmailView.bottomAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            emailTextField.leadingAnchor.constraint(equalTo: containerEmailView.leadingAnchor, constant: 14),
            emailTextField.trailingAnchor.constraint(equalTo: containerEmailView.trailingAnchor, constant: -14),
            emailTextField.topAnchor.constraint(equalTo: containerEmailView.topAnchor, constant: 10),
            emailTextField.bottomAnchor.constraint(equalTo: containerEmailView.bottomAnchor, constant: -10)
        ])

        NSLayoutConstraint.activate([
            passwordTitleLabel.topAnchor.constraint(equalTo: containerDataPasswordView.topAnchor, constant: 0),
            passwordTitleLabel.bottomAnchor.constraint(equalTo: containerPasswordView.topAnchor, constant: -6),
            passwordTitleLabel.leadingAnchor.constraint(equalTo: containerDataPasswordView.leadingAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            containerPasswordView.leadingAnchor.constraint(equalTo: containerDataPasswordView.leadingAnchor, constant: 0),
            containerPasswordView.trailingAnchor.constraint(equalTo: containerDataPasswordView.trailingAnchor, constant: 0),
            containerPasswordView.bottomAnchor.constraint(equalTo: containerDataPasswordView.bottomAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            passwordTextField.leadingAnchor.constraint(equalTo: containerPasswordView.leadingAnchor, constant: 14),
            passwordTextField.trailingAnchor.constraint(equalTo: containerPasswordView.trailingAnchor, constant: -14),
            passwordTextField.topAnchor.constraint(equalTo: containerPasswordView.topAnchor, constant: 10),
            passwordTextField.bottomAnchor.constraint(equalTo: containerPasswordView.bottomAnchor, constant: -10)
        ])

        NSLayoutConstraint.activate([
            rememberPasswordView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            rememberPasswordView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            rememberPasswordView.bottomAnchor.constraint(equalTo: loginButton.topAnchor, constant: -40)
        ])

        NSLayoutConstraint.activate([
            markButton.leadingAnchor.constraint(equalTo: rememberPasswordView.leadingAnchor, constant: 0),
            markButton.topAnchor.constraint(equalTo: rememberPasswordView.topAnchor, constant: 0),
            markButton.bottomAnchor.constraint(equalTo: rememberPasswordView.bottomAnchor, constant: 0),
            markButton.widthAnchor.constraint(equalToConstant: 20),
            markButton.heightAnchor.constraint(equalToConstant: 20)
        ])

        NSLayoutConstraint.activate([
            rememberAccountLabel.leadingAnchor.constraint(equalTo: markButton.trailingAnchor, constant: 8),
            rememberAccountLabel.centerYAnchor.constraint(equalTo: markButton.centerYAnchor)
        ])

        NSLayoutConstraint.activate([
            forgotPasswordButton.trailingAnchor.constraint(equalTo: rememberPasswordView.trailingAnchor, constant: 0),
            forgotPasswordButton.centerYAnchor.constraint(equalTo: markButton.centerYAnchor)
        ])

        NSLayoutConstraint.activate([
            loginButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            loginButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            loginButton.bottomAnchor.constraint(equalTo: googleButton.topAnchor, constant: -16),
            loginButton.heightAnchor.constraint(equalToConstant: 48)
        ])

        NSLayoutConstraint.activate([
            googleButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            googleButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            googleButton.bottomAnchor.constraint(equalTo: accountLabel.topAnchor, constant: -32),
            googleButton.heightAnchor.constraint(equalToConstant: 48)
        ])

        NSLayoutConstraint.activate([
            accountLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor, constant: -20),
            accountLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])

        NSLayoutConstraint.activate([
            accountButton.centerYAnchor.constraint(equalTo: accountLabel.centerYAnchor),
            accountButton.leadingAnchor.constraint(equalTo: accountLabel.trailingAnchor, constant: 4)
        ])
    }

    private func setupStyles() {
        scrollView.backgroundColor = .clear
        scrollView.contentInsetAdjustmentBehavior = .never
        loginButton.backgroundColor = .white

        containerNameView.layer.cornerRadius = 8
        containerEmailView.layer.cornerRadius = 8
        containerPasswordView.layer.cornerRadius = 8
        loginButton.layer.cornerRadius = 24
        googleButton.layer.cornerRadius = 24

        containerNameView.layer.borderColor = UIColor.blue50.cgColor
        containerEmailView.layer.borderColor = UIColor.blue50.cgColor
        containerPasswordView.layer.borderColor = UIColor.blue50.cgColor
        googleButton.layer.borderColor = UIColor.grey90.cgColor
        containerNameView.layer.borderWidth = 1
        containerEmailView.layer.borderWidth = 1
        containerPasswordView.layer.borderWidth = 1
        googleButton.layer.borderWidth = 1
    }

    private func setupActions() {
        loginButton.addTarget(self, action: #selector(loginButtonPressed), for: .touchUpInside)
        googleButton.addTarget(self, action: #selector(loginGoogleButtonPressed), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(forgotPasswordButtonPressed), for: .touchUpInside)
        accountButton.addTarget(self, action: #selector(signUpButtonPressed), for: .touchUpInside)
    }

    func updateLoginButton(isEnabled: Bool) {
        loginButton.isEnabled = isEnabled
        loginButton.alpha = isEnabled ? 1.0 : 0.5
    }

    @objc private func textFieldDidChange(_ textField: UITextField) {
        if textField == emailTextField {
            presenter?.updateEmail(textField.text ?? "")
        } else if textField == passwordTextField {
            presenter?.updatePassword(textField.text ?? "")
        }
    }

    @objc private func loginButtonPressed() {
        guard let email = emailTextField.text, let password = passwordTextField.text else { return }
        delegate?.loginTapped(email: email.lowercased(), password: password.lowercased())
    }

    @objc private func loginGoogleButtonPressed() {
        delegate?.loginGoogleTapped()
    }

    @objc private func forgotPasswordButtonPressed() {
        delegate?.forgotPasswordTapped()
    }

    @objc private func signUpButtonPressed() {
        delegate?.signUpTapped()
    }

    @objc private func toggleCheckbox() {
        markButton.isSelected.toggle()
    }
}
