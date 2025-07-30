//
//  BaseViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit
import Combine

class BaseViewController: UIViewController {
    
    var cancellables = Set<AnyCancellable>()
    var backButtonTitle = ""
  
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupCustomBack()
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }    
    
    private func setupCustomBack() {
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.barTintColor = .clear
        navigationController?.navigationBar.backgroundColor = .clear
        
        if let nav = self.navigationController, nav.viewControllers.count > 1 {
            let button = UIButton(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
            button.setImage(UIImage(named: "arrow_back_ic"), for: .normal)
            button.addTarget(self, action: #selector(goBackAnimated), for: .touchUpInside)
            button.backgroundColor = .bgBlack10
            button.layer.cornerRadius = 16
            let helperView = UIView()
            button.addSubview(helperView)
            helperView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                helperView.heightAnchor.constraint(equalToConstant: 10),
                helperView.widthAnchor.constraint(equalToConstant: 10),
                helperView.trailingAnchor.constraint(equalTo: button.trailingAnchor),
                helperView.topAnchor.constraint(equalTo: button.topAnchor),
                button.heightAnchor.constraint(equalToConstant: 32),
                button.widthAnchor.constraint(equalToConstant: 32)
            ])
            
            let backTitle = UIBarButtonItem(customView: BuildFactoryButtons.buildTitle(text: backButtonTitle))
            let barButton = UIBarButtonItem(customView: button)
            self.navigationItem.leftBarButtonItems = [barButton, backTitle]
        }
    }
  
    func showAlert(title: String? = "Kordiis", message: String? = "Error",
                   buttonText: String? = "OK", completion: (() -> Void)? = nil, cancelButton: Bool? = false, cancelCompletion: (() -> Void)? = nil) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        if cancelButton! {
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in cancelCompletion?() })
            alertController.addAction(cancelAction)
        }
        
        let buttonAction = UIAlertAction(title: buttonText, style: .default, handler: { _ in completion?() })
        alertController.addAction(buttonAction)
        
        present(alertController, animated: true)
    }

    func showError(failure: any Error) {
        if let error = failure as? APIError, let message = error.message?.first {
            self.showAlert(message: message)
        } else {
            self.showAlert()
        }
    }
    
    @objc private func goBackAnimated() {
        self.navigationController?.popViewController(animated: true)
    }
}
