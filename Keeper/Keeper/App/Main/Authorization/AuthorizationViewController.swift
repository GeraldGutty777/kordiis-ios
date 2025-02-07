//
//  AuthorizationViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

class AuthorizationViewController: BaseViewController {
    
    private lazy var authView: AuthorizationView = AuthorizationView()
    
    override func loadView() {
        view = authView
        authView.delegate = self
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }

}

extension AuthorizationViewController: AuthorizationViewDelegate {
    func signUpTapped() {
        let vc = RegisterViewController()
        vc.onLoginTapped = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
            
            self?.loginTapped()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func loginTapped() {
        let vc = LoginViewController()
        vc.onSignUpTapped = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
            
            self?.signUpTapped()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}
