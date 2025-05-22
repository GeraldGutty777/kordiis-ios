//
//  TermsAndPrivacyViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 15/02/2025.
//

import UIKit
import Combine

class TermsAndPrivacyViewController: BaseViewController {
    
    @IBOutlet private weak var backButtonView: UIView!
    @IBOutlet private weak var termsView: UIView!
    @IBOutlet private weak var privacyView: UIView!
    @IBOutlet private weak var containerTextView: UIView!
    @IBOutlet private weak var termsAndConditionStack: UIStackView!
    @IBOutlet private weak var termsAndPrivacyTextView: UITextView!
    @IBOutlet private weak var termsTitleLabel: UILabel!
    @IBOutlet private weak var privacyTitleLabel: UILabel!
    @IBOutlet private weak var firstTermsLabel: UILabel!
    @IBOutlet private weak var secondTermsLabel: UILabel!
    @IBOutlet private weak var firstTermsButton: UIButton!
    @IBOutlet private weak var secondTermsButton: UIButton!
    @IBOutlet private weak var startButton: WhiteButton!

    weak var delegate: OnboardingNavigationDelegate?
        
    private let firstTermsSelected = PassthroughSubject<Bool, Never>()
    private let secondTermsSelected = PassthroughSubject<Bool, Never>()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        setupBindings()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.isHidden = true
    }
    
    private func configureView() {
        backButtonView.layer.cornerRadius = backButtonView.frame.height / 2
        termsAndConditionStack.arrangedSubviews.forEach {
            $0.layer.cornerRadius = 24
        }
        
        containerTextView.layer.cornerRadius = 12
        containerTextView.layer.borderWidth = 1
        containerTextView.layer.borderColor = UIColor.blue50.cgColor
        
        termsTitleLabel.font = UIFont(fontName: .UrbanistMedium, size: 11)
        privacyTitleLabel.font = UIFont(fontName: .UrbanistMedium, size: 11)
        firstTermsLabel.font = UIFont(fontName: .UrbanistMedium, size: 14)
        secondTermsLabel.font = UIFont(fontName: .UrbanistMedium, size: 14)
        termsAndPrivacyTextView.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        
        termsTitleLabel.text = "TERMS_TITLE".localized
        privacyTitleLabel.text = "PRIVACY_TITLE".localized
        firstTermsLabel.text = "TERMS_ONBOARDING_TITLE".localized
        secondTermsLabel.text = "TERMS_ONBOARDING_TITLE2".localized
        termsAndPrivacyTextView.text = "TERMS_ONBOARDING_DESCRIPTION".localized
        startButton.setTitle("START_BUTTON".localized, for: .normal)
        
        firstTermsButton.setImage(UIImage(systemName: "square"), for: .normal)
        firstTermsButton.setImage(UIImage(systemName: "checkmark.square.fill"), for: .selected)

        secondTermsButton.setImage(UIImage(systemName: "square"), for: .normal)
        secondTermsButton.setImage(UIImage(systemName: "checkmark.square.fill"), for: .selected)
        
        startButton.isEnabled = false
        startButton.alpha = 0.5
    }
    
    private func setupBindings() {
        Publishers.CombineLatest(firstTermsSelected, secondTermsSelected)
            .map { $0 && $1 }
            .sink { [weak self] isEnabled in
                self?.startButton.isEnabled = isEnabled
                self?.startButton.alpha = isEnabled ? 1.0 : 0.5
            }
            .store(in: &cancellables)
    }
    
    @IBAction private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction private func termsTapped() {
        termsTitleLabel.textColor = .black
        termsView.backgroundColor = .white90
        privacyTitleLabel.textColor = .white90
        privacyView.backgroundColor = .bgBlack10
    }
    
    @IBAction private func privacyTapped() {
        termsTitleLabel.textColor = .white90
        termsView.backgroundColor = .bgBlack10
        privacyTitleLabel.textColor = .black
        privacyView.backgroundColor = .white90
    }
    
    @IBAction private func firstTermsTapped() {
        firstTermsButton.isSelected.toggle()
        firstTermsSelected.send(firstTermsButton.isSelected)
    }
    
    @IBAction private func secondTermsTapped() {
        secondTermsButton.isSelected.toggle()
        secondTermsSelected.send(secondTermsButton.isSelected)
    }
    
    @IBAction private func startTapped() {
        let vc = CustomTabBarController()
        NavigationHelper.setRoot(viewController: vc, animated: true)
    }

}
