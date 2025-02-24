//
//  OnboardingAlertViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 13/02/2025.
//

import UIKit

class OnboardingAlertViewController: BaseViewController {

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var grantPermissionsButton: WhiteButton!
    @IBOutlet private weak var skipPermissionsButton: UIButton!
    
    private var permissionType: PermissionType = .cameraAndMicrophone
    
    weak var delegate: OnboardingNavigationDelegate?
    
    init(permissionType: PermissionType) {
        self.permissionType = permissionType
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.isHidden = true
    }
    
    private func configureView() {
        titleLabel.font = UIFont(fontName: .UrbanistMedium, size: 30)
        descriptionLabel.font = UIFont(fontName: .UrbanistRegular, size: 16)
        grantPermissionsButton.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        skipPermissionsButton.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)

        titleLabel.text = "ALERT_ONBOARDING_TITLE".localized
        grantPermissionsButton.setTitle("ALERT_GRANT_PERMISSIONS_BUTTON".localized, for: .normal)
        skipPermissionsButton.setTitle("ALERT_SKIP_PERMISSIONS_BUTTON".localized, for: .normal)
        
        switch permissionType {
        case .cameraAndMicrophone:
            descriptionLabel.text = "ALERT_ONBOARDING_DESCRIPTION".localized
        case .heartBeat:
            descriptionLabel.text = "ALERT_ONBOARDING_HEART_DESCRIPTION".localized
        case .contacts:
            descriptionLabel.text = "ALERT_ONBOARDING_CONTACTS_DESCRIPTION".localized
        }
    }
    
    @IBAction private func startTapped() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
    
    @IBAction private func skipTapped() {
        navigationController?.popViewController(animated: true)
    }

}
