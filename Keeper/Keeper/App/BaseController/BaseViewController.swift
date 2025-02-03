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
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barTintColor = .black
        navigationController?.navigationBar.backgroundColor = .black
        
        if let nav = self.navigationController, nav.viewControllers.count > 1 {
            let button = UIButton(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
            button.setImage(UIImage(systemName: "chevron.left"), for: .normal)
            button.addTarget(self, action: #selector(goBackAnimated), for: .touchUpInside)
            button.tintColor = .white
            button.backgroundColor = .clear
            button.layer.cornerRadius = 16
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor.systemGray2.cgColor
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
            
            let barButton = UIBarButtonItem(customView: button)
            self.navigationItem.leftBarButtonItems = [barButton]

        }
    }
  
    func showAlert(title: String? = "Keeper", message: String? = "Error",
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
    
    @objc private func goBackAnimated() {
        self.navigationController?.popViewController(animated: true)
    }
}
