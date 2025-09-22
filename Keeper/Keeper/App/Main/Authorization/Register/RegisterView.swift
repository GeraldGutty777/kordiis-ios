//
//  RegisterView.swift
//  Keeper
//
//  Created by Matias Castillo on 30/01/2025.
//

import UIKit

protocol RegisterViewDelegate: AnyObject {
    func createAccountTapped(firstname: String, lastname: String, email: String, password: String)
    func signUpGoogleTapped()
    func loginTapped()
    func addPictureTapped()
}

protocol RegisterViewProtocol: AnyObject {
    func updateCreateAccountButton(isEnabled: Bool)
}

final class RegisterView: UIView, RegisterViewProtocol {

    weak var delegate: RegisterViewDelegate?
    private var presenter: RegisterPresenterProtocol?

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

    lazy private var containerDataNameView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerDataLastNameView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerNameView: UIView = {
        let view = UIView(frame: .zero)
        return view
    }()

    lazy private var containerLastNameView: UIView = {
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

    lazy private var signUpTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "SIGN_UP".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 24)
        label.textColor = .white90
        return label
    }()

    lazy private var freeTrialLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "FREE_TRIAL".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 16)
        label.textColor = .grey90
        return label
    }()

    lazy private var picture: UIButton = {
        let button = UIButton(frame: .zero)
        button.setImage(.icOptionCamera, for: .normal)
        button.layer.cornerRadius = 50
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.cgColor
        return button
    }()

    lazy private var nameTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "TITLE_NAME".localized
        label.font = UIFont.init(fontName: .UrbanistMedium, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var lastnameTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "TITLE_LAST_NAME".localized
        label.font = UIFont.init(fontName: .UrbanistMedium, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var emailTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "TITLE_EMAIL".localized
        label.font = UIFont.init(fontName: .UrbanistMedium, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var passwordTitleLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "TITLE_PASSWORD".localized
        label.font = UIFont.init(fontName: .UrbanistMedium, size: 14)
        label.textColor = .white80
        return label
    }()

    lazy private var nameTextField: UITextField = {
        let textField = UITextField(frame: .zero)
        textField.attributedPlaceholder = NSAttributedString(
            string: "ENTER_NAME".localized,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.blue60]
        )
        textField.font = UIFont.init(fontName: .UrbanistMedium, size: 16)
        textField.textColor = .blue60
        textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        return textField
    }()

    lazy private var lastnameTextField: UITextField = {
        let textField = UITextField(frame: .zero)
        textField.attributedPlaceholder = NSAttributedString(
            string: "ENTER_LAST_NAME".localized,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.blue60]
        )
        textField.font = UIFont.init(fontName: .UrbanistMedium, size: 16)
        textField.textColor = .blue60
        textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        return textField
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

    lazy private var passwordRestrictionLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "RESTRICTION_PASSWORD".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 14)
        label.textColor = .darkGrey90
        return label
    }()

    lazy private var accountLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.text = "ALREADY_AN_ACCOUNT".localized
        label.font = UIFont.init(fontName: .UrbanistRegular, size: 14)
        label.textColor = .darkGrey90
        return label
    }()

    lazy private var createAccountButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setTitle("CREATE_ACCOUNT_BUTTON".localized, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        return button
    }()

    lazy private var googleButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setImage(UIImage(named: "google_ic"), for: .normal)
        button.setTitle("   " + "CREATE_ACCOUNT_GOOGLE".localized, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        return button
    }()

    lazy private var accountButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.setTitle("LOG_IN".localized, for: .normal)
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

    func setupPresenter(_ presenter: RegisterPresenterProtocol) {
        self.presenter = presenter
        presenter.attachView(self)
    }

    func updateCreateAccountButton(isEnabled: Bool) {
        createAccountButton.isEnabled = isEnabled
        createAccountButton.alpha = isEnabled ? 1.0 : 0.5
    }

    private func setupView() {
        setupConstraints()
        setupStyles()
        setupActions()
        setupObserver()
    }

    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        containerView.translatesAutoresizingMaskIntoConstraints = false
        picture.translatesAutoresizingMaskIntoConstraints = false
        dataStackView.translatesAutoresizingMaskIntoConstraints = false
        containerNameView.translatesAutoresizingMaskIntoConstraints = false
        containerLastNameView.translatesAutoresizingMaskIntoConstraints = false
        containerEmailView.translatesAutoresizingMaskIntoConstraints = false
        containerPasswordView.translatesAutoresizingMaskIntoConstraints = false
        signUpTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        freeTrialLabel.translatesAutoresizingMaskIntoConstraints = false
        nameTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        lastnameTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        emailTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        passwordTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        lastnameTextField.translatesAutoresizingMaskIntoConstraints = false
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        passwordTextField.translatesAutoresizingMaskIntoConstraints = false
        passwordRestrictionLabel.translatesAutoresizingMaskIntoConstraints = false
        accountLabel.translatesAutoresizingMaskIntoConstraints = false
        createAccountButton.translatesAutoresizingMaskIntoConstraints = false
        googleButton.translatesAutoresizingMaskIntoConstraints = false
        accountButton.translatesAutoresizingMaskIntoConstraints = false
        appImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false

        self.addSubviews([backgroundImageView, scrollView])
        scrollView.addSubview(containerView)
        containerView.addSubviews([appImageView, picture, signUpTitleLabel, freeTrialLabel, dataStackView, createAccountButton, googleButton, accountLabel, accountButton])
        dataStackView.addArrangeSubviews([containerDataNameView, containerDataLastNameView, containerDataEmailView, containerDataPasswordView])
        containerDataNameView.addSubviews([nameTitleLabel, containerNameView])
        containerDataLastNameView.addSubviews([lastnameTitleLabel, containerLastNameView])
        containerDataEmailView.addSubviews([emailTitleLabel, containerEmailView])
        containerDataPasswordView.addSubviews([passwordTitleLabel, containerPasswordView, passwordRestrictionLabel])
        containerNameView.addSubview(nameTextField)
        containerLastNameView.addSubview(lastnameTextField)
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
            appImageView.bottomAnchor.constraint(equalTo: signUpTitleLabel.topAnchor, constant: -24),
            appImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            appImageView.heightAnchor.constraint(equalToConstant: 32),
            appImageView.widthAnchor.constraint(equalToConstant: 32)
        ])

        NSLayoutConstraint.activate([
            signUpTitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            signUpTitleLabel.bottomAnchor.constraint(equalTo: freeTrialLabel.topAnchor, constant: -8),
        ])

        NSLayoutConstraint.activate([
            freeTrialLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            freeTrialLabel.bottomAnchor.constraint(equalTo: picture.topAnchor, constant: -16),
        ])

        NSLayoutConstraint.activate([
            picture.bottomAnchor.constraint(equalTo: dataStackView.topAnchor, constant: -16),
            picture.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            picture.heightAnchor.constraint(equalToConstant: 100),
            picture.widthAnchor.constraint(equalToConstant:  100),
        ])

        NSLayoutConstraint.activate([
            dataStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            dataStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            dataStackView.bottomAnchor.constraint(equalTo: createAccountButton.topAnchor, constant: -24),
        ])

        NSLayoutConstraint.activate([
            nameTitleLabel.topAnchor.constraint(equalTo: containerDataNameView.topAnchor, constant: 0),
            nameTitleLabel.bottomAnchor.constraint(equalTo: containerNameView.topAnchor, constant: -6),
            nameTitleLabel.leadingAnchor.constraint(equalTo: containerDataNameView.leadingAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            containerNameView.leadingAnchor.constraint(equalTo: containerDataNameView.leadingAnchor, constant: 0),
            containerNameView.trailingAnchor.constraint(equalTo: containerDataNameView.trailingAnchor, constant: 0),
            containerNameView.bottomAnchor.constraint(equalTo: containerDataNameView.bottomAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            nameTextField.leadingAnchor.constraint(equalTo: containerNameView.leadingAnchor, constant: 14),
            nameTextField.trailingAnchor.constraint(equalTo: containerNameView.trailingAnchor, constant: -14),
            nameTextField.topAnchor.constraint(equalTo: containerNameView.topAnchor, constant: 10),
            nameTextField.bottomAnchor.constraint(equalTo: containerNameView.bottomAnchor, constant: -10)
        ])

        NSLayoutConstraint.activate([
            lastnameTitleLabel.topAnchor.constraint(equalTo: containerDataLastNameView.topAnchor, constant: 0),
            lastnameTitleLabel.bottomAnchor.constraint(equalTo: containerLastNameView.topAnchor, constant: -6),
            lastnameTitleLabel.leadingAnchor.constraint(equalTo: containerDataLastNameView.leadingAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            containerLastNameView.leadingAnchor.constraint(equalTo: containerDataLastNameView.leadingAnchor, constant: 0),
            containerLastNameView.trailingAnchor.constraint(equalTo: containerDataLastNameView.trailingAnchor, constant: 0),
            containerLastNameView.bottomAnchor.constraint(equalTo: containerDataLastNameView.bottomAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            lastnameTextField.leadingAnchor.constraint(equalTo: containerLastNameView.leadingAnchor, constant: 14),
            lastnameTextField.trailingAnchor.constraint(equalTo: containerLastNameView.trailingAnchor, constant: -14),
            lastnameTextField.topAnchor.constraint(equalTo: containerLastNameView.topAnchor, constant: 10),
            lastnameTextField.bottomAnchor.constraint(equalTo: containerLastNameView.bottomAnchor, constant: -10)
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
            containerPasswordView.bottomAnchor.constraint(equalTo: passwordRestrictionLabel.topAnchor, constant: -6)
        ])

        NSLayoutConstraint.activate([
            passwordTextField.leadingAnchor.constraint(equalTo: containerPasswordView.leadingAnchor, constant: 14),
            passwordTextField.trailingAnchor.constraint(equalTo: containerPasswordView.trailingAnchor, constant: -14),
            passwordTextField.topAnchor.constraint(equalTo: containerPasswordView.topAnchor, constant: 10),
            passwordTextField.bottomAnchor.constraint(equalTo: containerPasswordView.bottomAnchor, constant: -10)
        ])

        NSLayoutConstraint.activate([
            passwordRestrictionLabel.leadingAnchor.constraint(equalTo: containerDataPasswordView.leadingAnchor, constant: 0),
            passwordRestrictionLabel.trailingAnchor.constraint(equalTo: containerDataPasswordView.trailingAnchor, constant: 0),
            passwordRestrictionLabel.bottomAnchor.constraint(equalTo: containerDataPasswordView.bottomAnchor, constant: 0)
        ])

        NSLayoutConstraint.activate([
            createAccountButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            createAccountButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            createAccountButton.bottomAnchor.constraint(equalTo: googleButton.topAnchor, constant: -16),
            createAccountButton.heightAnchor.constraint(equalToConstant: 48)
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
        backgroundColor = .black
        scrollView.backgroundColor = .clear
        scrollView.contentInsetAdjustmentBehavior = .never
        createAccountButton.backgroundColor = .white

        containerNameView.layer.cornerRadius = 8
        containerLastNameView.layer.cornerRadius = 8
        containerEmailView.layer.cornerRadius = 8
        containerPasswordView.layer.cornerRadius = 8
        createAccountButton.layer.cornerRadius = 24
        googleButton.layer.cornerRadius = 24
        
        containerNameView.layer.borderColor = UIColor.blue50.cgColor
        containerLastNameView.layer.borderColor = UIColor.blue50.cgColor
        containerEmailView.layer.borderColor = UIColor.blue50.cgColor
        containerPasswordView.layer.borderColor = UIColor.blue50.cgColor
        googleButton.layer.borderColor = UIColor.grey90.cgColor
        containerNameView.layer.borderWidth = 1
        containerLastNameView.layer.borderWidth = 1
        containerEmailView.layer.borderWidth = 1
        containerPasswordView.layer.borderWidth = 1
        googleButton.layer.borderWidth = 1
    }

    private func setupActions() {
        createAccountButton.addTarget(self, action: #selector(createAccountButtonPressed), for: .touchUpInside)
        googleButton.addTarget(self, action: #selector(signUpGoogleButtonPressed), for: .touchUpInside)
        accountButton.addTarget(self, action: #selector(accountLoginButtonPressed), for: .touchUpInside)
        picture.addTarget(self, action: #selector(addPictureButtonPress), for: .touchUpInside)
    }

    private func setupObserver() {
        
    }

    @objc private func textFieldDidChange(_ textField: UITextField) {
        if textField == nameTextField || textField == lastnameTextField {
            presenter?.updateName(textField.text ?? "")
        } else if textField == emailTextField {
            presenter?.updateEmail(textField.text ?? "")
        } else if textField == passwordTextField {
            presenter?.updatePassword(textField.text ?? "")
        }
    }

    @objc private func createAccountButtonPressed() {
        guard let firstname = nameTextField.text,
                let lastname = lastnameTextField.text,
                let email = emailTextField.text,
                let password = passwordTextField.text else { return }
        delegate?.createAccountTapped(firstname: firstname, lastname: lastname, email: email.lowercased(), password: password)
    }

    @objc private func signUpGoogleButtonPressed() {
        delegate?.signUpGoogleTapped()
    }

    @objc private func accountLoginButtonPressed() {
        delegate?.loginTapped()
    }

    @objc private func addPictureButtonPress() {
        delegate?.addPictureTapped()
    }

    func setupImage(image: UIImage) {
        picture.setImage(image, for: .normal)
        picture.layer.cornerRadius = picture.bounds.height / 2
        picture.clipsToBounds = true
    }
}
