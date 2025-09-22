//
//  ProfileViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 22/02/2025.
//

import UIKit

class ProfileViewController: BaseViewController {

    @IBOutlet private weak var containerImageView: UIView!
    @IBOutlet private weak var containerRecView: UIView!
    @IBOutlet private weak var containerStorageView: UIView!
    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var notificationView: UIView!
    @IBOutlet private weak var profileImageView: UIImageView!
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLimitLabel: UILabel!
    @IBOutlet private weak var profileNameLabel: UILabel!
    @IBOutlet private weak var notificationLabel: UILabel!

    @IBOutlet private var containerStackViews: [UIView]!
    @IBOutlet private var containerImagesViews: [UIView]!
    @IBOutlet private var titleStackLabels: [UILabel]!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        configureUser()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        (tabBarController as? CustomTabBarController)?.customTabBar.isHidden = false
        (tabBarController as? CustomTabBarController)?.customTabBar.isUserInteractionEnabled = true
    }

    private func configureUser() {
        profileNameLabel.text = User.current?.accountName
        guard let image = User.current?.picture, let url = URL(string: image) else { return }
        profileImageView.setImageFromURL(url)
    }

    private func configureView() {
        containerImageView.layer.cornerRadius = containerImageView.frame.width / 2
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2

        containerRecView.layer.cornerRadius = 8
        containerStorageView.layer.cornerRadius = 8
        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        notificationView.layer.cornerRadius = notificationView.frame.width / 2
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor

        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLimitLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        profileNameLabel.font = UIFont(fontName: .UrbanistMedium, size: 36)
        notificationLabel.font = UIFont(fontName: .UrbanistBold, size: 12)

        containerStackViews.forEach { $0.layer.cornerRadius = 16 }
        containerImagesViews.forEach { $0.layer.cornerRadius = 8 }
        titleStackLabels.forEach { $0.font = UIFont(fontName: .UrbanistSemiBold, size: 18) }
    }

    @IBAction private func notificationTapped() {
        let vc = NotificationsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction private func recordingsTapped() {
        let vc = RecordingsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction private func communityVideosTapped() {
        
    }

    @IBAction private func personalDetailsTapped() {
        let vc = PersonalDetailsViewController()
        vc.userUpdated = {
            self.configureUser()
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction private func emergencyContactsTapped() {
        let vc = EmergencyContactsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction private func supportCenterTapped() {
        
    }

    @IBAction private func termsAndPrivacyTapped() {
        let vc = TermsAndPrivacyViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction private func signoutTapped() {
        if let user = User.current, let id = user.id, let token = user.accessToken {
            HUD.show()
            APIClient.Authentication.Logout(userID: id, token: token)
                .dispatch { result in
                    HUD.dismiss()
                    User.current?.clear()
                    NotificationCenter.default.post(name: .cancelAll, object: nil)
                    NavigationHelper.goToAuthorization()
                }
        } else {
            User.current?.clear()
            NotificationCenter.default.post(name: .cancelAll, object: nil)
            NavigationHelper.goToAuthorization()
        }
    }
}
