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
        navigationController?.setNavigationBarHidden(false, animated: animated)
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
}
