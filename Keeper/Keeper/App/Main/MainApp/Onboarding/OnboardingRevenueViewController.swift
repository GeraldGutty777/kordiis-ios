//
//  OnboardingRevenueViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 13/02/2025.
//

import UIKit

class OnboardingRevenueViewController: BaseViewController {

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
        titleLabel.text = "REVENUE_ONBOARDING_TITLE".localized
        descriptionLabel.text = "REVENUE_ONBOARDING_DESCRIPTION".localized
        skipButton.setTitle("SKIP_BUTTON".localized, for: .normal)
        
        stepsStackView.arrangedSubviews.forEach {
            $0.layer.cornerRadius = 2
        }
    }
    
    @IBAction private func nextStepTapped() {
        delegate?.goToNextStep(from: self)
    }
    
    @IBAction private func skipTapped() {
        self.delegate?.goToNextStep(from: self)
    }
}
