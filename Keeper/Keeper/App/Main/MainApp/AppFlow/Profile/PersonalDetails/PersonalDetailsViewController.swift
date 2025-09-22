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

    @IBOutlet private weak var picture: UIImageView!
    @IBOutlet private weak var nameTF: UITextField!
    @IBOutlet private weak var lastnameTF: UITextField!
    @IBOutlet private weak var emailTF: UITextField!

    var userUpdated: (() -> Void)?

    private var pictureSelected: String?

    override func viewDidLoad() {
        super.viewDidLoad()

        configureViews()
        configureUser()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        (tabBarController as? CustomTabBarController)?.customTabBar.isHidden = true
        (tabBarController as? CustomTabBarController)?.customTabBar.isUserInteractionEnabled = false
    }

    private func configureViews() {
        backButtonTitle = "Personal details"

        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        sleepContainerView.layer.cornerRadius = 8
        storageContainerView.layer.cornerRadius = 8
        containerBottomView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor
        containerBottomView.layer.cornerRadius = 8
        picture.layer.cornerRadius = picture.bounds.height / 2

        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        sleepSwitchView.set()

        nameTF.configureGrayBorder()
        lastnameTF.configureGrayBorder()
        emailTF.configureGrayBorder()
        emailTF.isUserInteractionEnabled = false
    }

    private func configureUser() {
        guard let user = User.current else { return }
        nameTF.text = user.firstName ?? ""
        lastnameTF.text = user.lastName ?? ""
        emailTF.text = user.email ?? ""
        guard let image = user.picture, let url = URL(string: image) else {
            picture.image = .usersIc
            return
        }
        picture.setImageFromURL(url)
    }

    @IBAction func pickButtonAction(_ sender: Any) {
        PhotoFileSelectionActionSheet.show(on: self, onImageSelected: { [weak self] image in
            guard let self = self, let image = image else { return }

            if let base64Image = image.convertImageToBase64String() {
                self.pictureSelected = base64Image
            }

            picture.image = image
            picture.layer.cornerRadius = picture.bounds.height / 2
        })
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

    @IBAction func saveButtonAction(_ sender: Any) {
        guard let userID = User.current?.id, let name = nameTF.text, !name.isEmpty, let lastname = lastnameTF.text, !lastname.isEmpty else { return }
        HUD.show()
        APIClient
            .Authentication
            .EditProfile(id: userID, name: name, lastname: lastname, picture: pictureSelected)
            .dispatch(completion: { [weak self] result in
                HUD.dismiss()
                switch result {
                case .success(let user):
                    user.save()
                    self?.pictureSelected = nil
                    self?.userUpdated?()
                    self?.navigationController?.popViewController(animated: true)
                case .failure(let failure):
                    print(failure)
                }
            })
    }
}

extension UITextField {
    func configureGrayBorder() {
        layer.cornerRadius = 8
        layer.borderColor = UIColor.grey90.cgColor
        layer.borderWidth = 1
    }
}
