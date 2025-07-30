//
//  RegisterViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 30/01/2025.
//

import UIKit

final class RegisterViewController: BaseViewController {
    
    private lazy var registerView: RegisterView = RegisterView()
    private let presenter = RegisterPresenter()
    var onboardingCoordinator: OnboardingCoordinator?

    var onLoginTapped: ( () -> () )?
    
    override func loadView() {
        view = registerView
        registerView.delegate = self
        registerView.setupPresenter(presenter)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
}

extension RegisterViewController: RegisterViewDelegate {
    func createAccountTapped(firstname: String, lastname: String, email: String, password: String) {
        guard let nav = self.navigationController else { return }
        HUD.show()
        APIClient
            .Authentication
            .Register(firstName: firstname,
                      lastName: lastname,
                      email: email,
                      password: password)
            .dispatch { [weak self] result in
                HUD.dismiss()
                switch result {
                case .success(let user):
                    guard let self else { return }
                    user.save()
                    self.onboardingCoordinator = OnboardingCoordinator(navigationController: nav)
                    self.onboardingCoordinator?.start()
                case .failure(let failure):
                    self?.showError(failure: failure)
                }
            }
    }

    func signUpGoogleTapped() {
        print("Sign up Google")
        let vc = CustomTabBarController()
        NavigationHelper.setRoot(viewController: vc, animated: true)
    }

    func loginTapped() {
        onLoginTapped?()
    }
}
