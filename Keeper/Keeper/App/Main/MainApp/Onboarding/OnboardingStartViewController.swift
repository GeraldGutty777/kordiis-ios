//
//  OnboardingStartViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 08/02/2025.
//

import UIKit

class OnboardingStartViewController: BaseViewController {
    
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var startButton: WhiteButton!
    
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
        titleLabel.text = "WELCOME_ONBOARDING_TITLE".localized
        descriptionLabel.text = "WELCOME_ONBOARDING_DESCRIPTION".localized
        startButton.setTitle("WELCOME_ONBOARDING_START".localized, for: .normal)
    }
    
    @IBAction private func startTapped() {
        delegate?.goToNextStep(from: self)
    }

}
