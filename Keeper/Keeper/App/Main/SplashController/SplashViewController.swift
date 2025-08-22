//
//  SplashViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

class SplashViewController: BaseViewController {

    private lazy var splashView: SplashView = SplashView()

    override func loadView() {
        view = splashView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        APIClient.Authentication.RegisterDeviceToken(userID: User.current?.id).dispatch { _ in }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            if User.current != nil {
                NavigationHelper.toHome()
            } else {
                NavigationHelper.goToAuthorization()
            }
        })
    }

}
