//
//  ChangePasswordViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 24/04/2025.
//

import UIKit

class ChangePasswordViewController: BaseViewController {

    @IBOutlet weak var currentPassword: UITextField!
    @IBOutlet weak var newPassword: UITextField!
    @IBOutlet weak var repeatPassword: UITextField!
    @IBOutlet weak var saveChanges: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        currentPassword.configureGrayBorder()
        newPassword.configureGrayBorder()
        repeatPassword.configureGrayBorder()
        saveChanges.configureBorderButton()
        cancelButton.configureBorderButton()
    }

    @IBAction private func dismissTapped() {
        self.navigationController?.popViewController(animated: true)
    }

}

extension UIButton {
    func configureBorderButton() {
        layer.cornerRadius = bounds.height / 2
        layer.borderColor = UIColor.grey90.cgColor
        layer.borderWidth = 1
    }
}
