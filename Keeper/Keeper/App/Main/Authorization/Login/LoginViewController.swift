//
//  LoginViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 31/01/2025.
//

import UIKit

final class LoginViewController: BaseViewController {
    
    private lazy var loginView: LoginView = LoginView()
    private let presenter = LoginViewPresenter()

    var onSignUpTapped: ( () -> () )?
    
    override func loadView() {
        view = loginView
        loginView.delegate = self
        loginView.setupPresenter(presenter)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
}

extension LoginViewController: LoginViewDelegate {
    func loginTapped(email: String, password: String) {
        HUD.show()
        APIClient.Authentication.Login(email: email, password: password)
            .dispatch { [weak self] result in
                HUD.dismiss()
                switch result {
                case .success(let user):
                    user.save()
                    let vc = CustomTabBarController()
                    NavigationHelper.setRoot(viewController: vc, animated: true)
                case .failure(let failure):
                    self?.showError(failure: failure)
                }
            }
    }

    func loginTapped() {
//        if PermissionsHelper.shared.checkAllPermissions() {
        let vc = CustomTabBarController()
        NavigationHelper.setRoot(viewController: vc, animated: true)
//        }
    }

    func loginGoogleTapped() {
        print("Login Google")
        let vc = CustomTabBarController()
        NavigationHelper.setRoot(viewController: vc, animated: true)
    }

    func forgotPasswordTapped() {
//        print("Forgot Password")
        let vc = RecoverPasswordViewController()
        self.navigationController?.pushViewController(vc, animated: true)
    }

    func signUpTapped() {
        onSignUpTapped?()
    }
}
