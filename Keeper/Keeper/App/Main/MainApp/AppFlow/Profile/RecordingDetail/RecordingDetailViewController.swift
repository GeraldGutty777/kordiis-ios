//
//  RecordingDetailViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 27/03/2025.
//

import UIKit

class RecordingDetailViewController: BaseViewController {

    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var sleepContainerView: UIView!
    @IBOutlet private weak var storageContainerView: UIView!
    @IBOutlet private weak var spaceView: UIView!
    @IBOutlet private weak var postEventView: UIView!
    
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLabel: UILabel!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var timerLabel: UILabel!
    @IBOutlet private weak var incidentLabel: UILabel!
    @IBOutlet private weak var kmLabel: UILabel!
    @IBOutlet private weak var speedLabel: UILabel!
    @IBOutlet private weak var startLabel: UILabel!
    @IBOutlet private weak var endLabel: UILabel!
    @IBOutlet private weak var spaceLabel: UILabel!
    @IBOutlet private weak var postEventLabel: UILabel!
    
    @IBOutlet private weak var sleepSwitchView: UISwitch!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        (tabBarController as? CustomTabBarController)?.customTabBar.isHidden = true
        (tabBarController as? CustomTabBarController)?.customTabBar.isUserInteractionEnabled = false
    }
    
    private func configureView() {
        backButtonTitle = "Event#Road1245"
        
        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        sleepContainerView.layer.cornerRadius = 8
        storageContainerView.layer.cornerRadius = 8
        spaceView.layer.cornerRadius = 8
        postEventView.layer.cornerRadius = 24
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor
        
        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        
        detailsLabel.font = UIFont(fontName: .UrbanistMedium, size: 24)
        timerLabel.font = UIFont(fontName: .UrbanistMedium, size: 16)
        incidentLabel.font = UIFont(fontName: .UrbanistMedium, size: 16)
        kmLabel.font = UIFont(fontName: .UrbanistMedium, size: 16)
        speedLabel.font = UIFont(fontName: .UrbanistMedium, size: 16)
        startLabel.font = UIFont(fontName: .UrbanistMedium, size: 16)
        endLabel.font = UIFont(fontName: .UrbanistMedium, size: 16)
        postEventLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        spaceLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        sleepSwitchView.set()
        
        let cutButton = UIButton(type: .system)
        cutButton.tintColor = .clear
        let cutImage = UIImage(named: "cutVideo_ic")?.withRenderingMode(.alwaysOriginal)
        cutButton.setImage(cutImage, for: .normal)
        cutButton.layer.cornerRadius = 20
        cutButton.clipsToBounds = true
        
        let optionsButton = UIButton(type: .system)
        let image2 = UIImage(named: "dots_ic")
        optionsButton.setImage(image2, for: .normal)
        optionsButton.tintColor = .white
        optionsButton.backgroundColor = UIColor.bgBlack16
        optionsButton.layer.cornerRadius = 20
        optionsButton.clipsToBounds = true
        
        cutButton.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        cutButton.addTarget(self, action: #selector(cutTapped), for: .touchUpInside)
        optionsButton.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        optionsButton.addTarget(self, action: #selector(pointsTapped), for: .touchUpInside)
        
        let cutButtonBarItem = UIBarButtonItem(customView: cutButton)
        let optionsButtonBarItem = UIBarButtonItem(customView: optionsButton)
        
        self.navigationItem.rightBarButtonItems = [optionsButtonBarItem, cutButtonBarItem]
    }
    
    @objc func pointsTapped() {
        let actionSheet = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        let shareAction = UIAlertAction(title: "RECORDINGS_SHARE".localized, style: .default) { _ in
            print("Share tapped")
        }
        
        let renameAction = UIAlertAction(title: "RECORDINGS_RENAME".localized, style: .default) { _ in
            print("Rename tapped")
        }
        
        let deleteAction = UIAlertAction(title: "RECORDINGS_DELETE".localized, style: .destructive) { _ in
            print("Delete tapped")
        }
        
        let cancelAction = UIAlertAction(title: "RECORDINGS_CANCEL".localized, style: .cancel)
        
        actionSheet.addAction(shareAction)
        actionSheet.addAction(renameAction)
        actionSheet.addAction(deleteAction)
        actionSheet.addAction(cancelAction)
        
        present(actionSheet, animated: true)
    }
    
    @objc func cutTapped() {
        
    }
}
