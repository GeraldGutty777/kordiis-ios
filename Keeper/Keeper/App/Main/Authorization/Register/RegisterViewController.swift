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
    func createAccountTapped() {
        guard let self = self.navigationController else { return }
        onboardingCoordinator = OnboardingCoordinator(navigationController: self)
        onboardingCoordinator?.start()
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
