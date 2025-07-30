//
//  RecoverPasswordViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 17/07/2025.
//

import UIKit

class RecoverPasswordViewController: BaseViewController {

    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var emailTF: CustomEmailTF!

    override func viewDidLoad() {
        super.viewDidLoad()

        updateContinueButton(isEnabled: false)
    }

    private func updateContinueButton(isEnabled: Bool) {
        continueButton.isEnabled = isEnabled
        continueButton.alpha = isEnabled ? 1.0 : 0.5
    }

    @IBAction func emailTFEditingEnd(_ sender: Any) {
        updateContinueButton(isEnabled: emailTF.text?.isValidEmail == true)
    }

    @IBAction func continueButtonAction(_ sender: Any) {
        guard let email = emailTF.text else { return }
        HUD.show()
        APIClient.Authentication.ForgotPassword(email: email)
            .dispatch { [weak self] result in
                HUD.dismiss()
                switch result {
                case .success(let success):
                    let vc = CheckInboxViewController()
                    self?.navigationController?.pushViewController(vc, animated: true)
                case .failure(let failure):
                    self?.showError(failure: failure)
                }
            }
    }
}
