//
//  PersonalDetailsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 24/04/2025.
//

import UIKit

class PersonalDetailsViewController: BaseViewController {

    @IBOutlet private weak var containerBottomView: UIView!
    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var sleepContainerView: UIView!
    @IBOutlet private weak var storageContainerView: UIView!
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLabel: UILabel!
    @IBOutlet private weak var sleepSwitchView: UISwitch!

    @IBOutlet private weak var nameTF: UITextField!
    @IBOutlet private weak var lastnameTF: UITextField!
    @IBOutlet private weak var emailTF: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        backButtonTitle = "Personal details"

        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        sleepContainerView.layer.cornerRadius = 8
        storageContainerView.layer.cornerRadius = 8
        containerBottomView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor
        containerBottomView.layer.cornerRadius = 8

        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        sleepSwitchView.set()

        nameTF.configureGrayBorder()
        lastnameTF.configureGrayBorder()
        emailTF.configureGrayBorder()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        (tabBarController as? CustomTabBarController)?.customTabBar.isHidden = true
        (tabBarController as? CustomTabBarController)?.customTabBar.isUserInteractionEnabled = false
    }

    @IBAction private func changePasswordTapped() {
        let vc = ChangePasswordViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction private func deleteAccountTapped() {
        let vc = DeleteAccountViewController()
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

}

extension UITextField {
    func configureGrayBorder() {
        layer.cornerRadius = 8
        layer.borderColor = UIColor.grey90.cgColor
        layer.borderWidth = 1
    }
}
