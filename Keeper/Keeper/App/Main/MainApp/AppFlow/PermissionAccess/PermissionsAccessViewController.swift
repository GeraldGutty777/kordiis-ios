//
//  PermissionsAccessViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 28/02/2025.
//

import UIKit

class PermissionsAccessViewController: BaseViewController {
    
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var cameraAccessImage: UIImageView!
    @IBOutlet private weak var healthAccessImage: UIImageView!
    @IBOutlet private weak var contactsAccessImage: UIImageView!
    @IBOutlet private weak var accessButton: WhiteButton!
    
    @IBOutlet private var accessLabels: [UILabel]!
    
    let permissionAllowed = PermissionsHelper.shared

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
        accessLabels.forEach { $0.font = UIFont(fontName: .UrbanistRegular, size: 16) }
        accessButton.setTitle("ALERT_GRANT_PERMISSIONS_BUTTON".localized, for: .normal)

        if permissionAllowed.checkCameraAndMicroPhonePermissions() {
            cameraAccessImage.image = UIImage(named: "success_ic")
        }
        
        if permissionAllowed.checkHealthKitPermission() {
            healthAccessImage.image = UIImage(named: "success_ic")
        }
        
        if permissionAllowed.checkContactPermission() {
            contactsAccessImage.image = UIImage(named: "success_ic")
        }
    }
    
    @IBAction private func permissionTapped() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }

}
