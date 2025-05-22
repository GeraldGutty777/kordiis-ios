//
//  SettingsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 06/03/2025.
//

import UIKit

class SettingsViewController: BaseViewController {
    
    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var sleepRecView: UIView!
    @IBOutlet private weak var storageView: UIView!
    @IBOutlet private weak var storageOptionView: UIView!
    
    @IBOutlet private weak var settingsTitle: UILabel!
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLabel: UILabel!
    @IBOutlet private weak var storageOptionLabel: UILabel!
    @IBOutlet private weak var frontCameraLabel: UILabel!
    @IBOutlet private weak var backCameraLabel: UILabel!
        
    @IBOutlet private var cornerUpperViews: [UIView]!
    @IBOutlet private var cornerLowerViews: [UIView]!
    @IBOutlet private var sectionLabels: [UILabel]!
    @IBOutlet private var semiSectionsLabels: [UILabel]!
    @IBOutlet private var optionsLabels: [UILabel]!
    @IBOutlet private var descriptionLabels: [UILabel]!
    @IBOutlet private var optionsSwitchs: [UISwitch]!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    private func configureView() {
        sleepRecView.layer.cornerRadius = 8
        storageView.layer.cornerRadius = 8
        storageOptionView.layer.cornerRadius = 8
        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor
        
        settingsTitle.font = UIFont(fontName: .UrbanistMedium, size: 30)
        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        storageOptionLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        frontCameraLabel.font = UIFont(fontName: .UrbanistRegular, size: 12)
        backCameraLabel.font = UIFont(fontName: .UrbanistRegular, size: 12)
        
        sectionLabels.forEach { $0.font = UIFont(fontName: .UrbanistSemiBold, size: 14) }
        semiSectionsLabels.forEach { $0.font = UIFont(fontName: .UrbanistSemiBold, size: 16) }
        optionsLabels.forEach { $0.font = UIFont(fontName: .UrbanistMedium, size: 16) }
        descriptionLabels.forEach { $0.font = UIFont(fontName: .UrbanistRegular, size: 14) }

        cornerUpperViews.forEach {
            $0.layer.cornerRadius = 16
            $0.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        }
        
        cornerLowerViews.forEach {
            $0.layer.cornerRadius = 16
            $0.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        }
        
        optionsSwitchs.forEach {
            $0.set()
        }
    }
}
