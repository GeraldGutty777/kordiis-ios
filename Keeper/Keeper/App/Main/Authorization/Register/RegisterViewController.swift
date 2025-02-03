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
        print("Create account")
    }
    
    func signUpGoogleTapped() {
        print("Sign up Google")
    }
    
    func loginTapped() {
        onLoginTapped?()
    }
}
