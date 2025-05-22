//
//  DeleteContactAlertViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 24/04/2025.
//

import UIKit

class DeleteContactAlertViewController: BaseViewController {
    
    @IBOutlet private weak var titleHeaderLabel: UILabel!
    @IBOutlet private weak var subtitleHeaderLabel: UILabel!
    @IBOutlet private weak var deleteButton: UIButton!
    @IBOutlet private weak var keepContactButton: WhiteButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    private func configureView() {
        titleHeaderLabel.font = UIFont(fontName: .UrbanistMedium, size: 30)
        subtitleHeaderLabel.font = UIFont(fontName: .UrbanistRegular, size: 16)
        deleteButton.titleLabel?.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        
        deleteButton.backgroundColor = .clear
        deleteButton.layer.cornerRadius = deleteButton.frame.height / 2
        deleteButton.layer.borderWidth = 1
        deleteButton.layer.borderColor = UIColor.red90.cgColor
        
        deleteButton.setTitle("EMERGENCY_CONTACTS_DELETED_CONFIRMATION".localized, for: .normal)
        keepContactButton.setTitle("EMERGENCY_CONTACTS_DELETED_PRESERVATION".localized, for: .normal)
    }
    
    @IBAction private func dismissAlert() {
        dismiss(animated: true)
    }
    
    @IBAction private func deleteTapped() {
        // Ejecute delete on dismiss
    }
    
}
