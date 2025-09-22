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

    @IBAction func saveButtonAction(_ sender: Any) {
        guard let pass = currentPassword.text, let new = newPassword.text, let repeatPass = repeatPassword.text, !pass.isEmpty, !new.isEmpty, !repeatPass.isEmpty, new == repeatPass else { return }
        APIClient
            .Authentication
            .ChangePassword(currentPassword: pass, newPassword: new)
            .dispatch { [weak self] result in
                switch result {
                case .success(_):
                    self?.showAlert(message: "New password saved") {
                        self?.navigationController?.popViewController(animated: true)
                    }
                case .failure(let failure):
                    self?.showError(failure: failure)
                }
            }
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
