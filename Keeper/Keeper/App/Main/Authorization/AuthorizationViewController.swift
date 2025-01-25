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

}

extension AuthorizationViewController: AuthorizationViewDelegate {
    func signUpTapped() {
        print("Sign up tapped")
    }
    
    func loginTapped() {
        print("Log in tapped")
    }
    
}
