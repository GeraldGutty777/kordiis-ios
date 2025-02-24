//
//  OnboardingContactsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 13/02/2025.
//

import UIKit
import Contacts

class OnboardingContactsViewController: BaseViewController {

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var skipButton: UIButton!
    @IBOutlet private weak var stepsStackView: UIStackView!
    
    weak var delegate: OnboardingNavigationDelegate?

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
        skipButton.titleLabel?.font = UIFont(fontName: .UrbanistRegular, size: 16)
        titleLabel.text = "CONTACT_ONBOARDING_TITLE".localized
        descriptionLabel.text = "CONTACT_ONBOARDING_DESCRIPTION".localized
        skipButton.setTitle("SKIP_BUTTON".localized, for: .normal)
        
        stepsStackView.arrangedSubviews.forEach {
            $0.layer.cornerRadius = 2
        }
    }
        
    func requestContactsAccess() {
        let store = CNContactStore()
        let status = CNContactStore.authorizationStatus(for: .contacts)

        switch status {
        case .authorized:
            delegate?.goToNextStep(from: self)

        case .notDetermined:
            store.requestAccess(for: .contacts) { granted, error in
                DispatchQueue.main.async {
                    if granted {
                        self.delegate?.goToNextStep(from: self)
                    } else {
                        self.delegate?.openAlertStep(from: self, permissionType: .contacts)
                    }
                }
            }

        case .denied, .restricted:
            delegate?.openAlertStep(from: self, permissionType: .contacts)
            
        default:
            break
        }
    }

    
    @IBAction private func nextStepTapped() {
        requestContactsAccess()
    }
    
    @IBAction private func skipTapped() {
        self.delegate?.goToNextStep(from: self)
    }

}
