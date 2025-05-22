//
//  OnboardingCameraViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 12/02/2025.
//

import UIKit
import AVFoundation
import HealthKit

class OnboardingCameraViewController: BaseViewController {
    
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var skipButton: UIButton!
    @IBOutlet private weak var stepsStackView: UIStackView!
    
    weak var delegate: OnboardingNavigationDelegate?
    private let healthStore = HKHealthStore()
    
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
        titleLabel.text = "CAMERA_ONBOARDING_TITLE".localized
        descriptionLabel.text = "CAMERA_ONBOARDING_DESCRIPTION".localized
        skipButton.setTitle("SKIP_BUTTON".localized, for: .normal)
        
        stepsStackView.arrangedSubviews.forEach {
            $0.layer.cornerRadius = 2
        }
    }
        
    private func checkCameraPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            checkMicrophonePermission()
        case .notDetermined:
            requestCameraAccess()
        case .denied, .restricted:
            delegate?.openAlertStep(from: self, permissionType: .cameraAndMicrophone)
        @unknown default:
            break
        }
    }
    
    private func requestCameraAccess() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    self.checkMicrophonePermission()
                } else {
                    self.delegate?.openAlertStep(from: self, permissionType: .cameraAndMicrophone)
                }
            }
        }
    }
    
    private func checkMicrophonePermission() {
        let status = AVAudioSession.sharedInstance().recordPermission
        switch status {
        case .granted:
            checkHeartRatePermission()
        case .undetermined:
            requestMicrophonePermission()
        case .denied:
            delegate?.openAlertStep(from: self, permissionType: .cameraAndMicrophone)
        @unknown default:
            break
        }
    }
    
    private func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    self.checkHeartRatePermission()
                } else {
                    self.delegate?.openAlertStep(from: self, permissionType: .cameraAndMicrophone)
                }
            }
        }
    }
    
    private func checkHeartRatePermission() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }
        
        let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!
        let status = healthStore.authorizationStatus(for: heartRateType)
        
        switch status {
        case .sharingAuthorized:
            delegate?.goToNextStep(from: self)
        case .notDetermined:
            requestHeartRatePermission()
        case .sharingDenied:
            delegate?.openAlertStep(from: self, permissionType: .heartBeat)
        @unknown default:
            break
        }
    }
    
    private func requestHeartRatePermission() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }

        let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!

        healthStore.requestAuthorization(toShare: [], read: [heartRateType]) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.delegate?.goToNextStep(from: self)
                } else {
                    print(success)
                    print(error)
                    self.delegate?.openAlertStep(from: self, permissionType: .heartBeat)
                }
            }
        }
    }
    
    @IBAction private func nextStepTapped() {
        checkCameraPermission()
    }
    
    @IBAction private func skipTapped() {
        self.delegate?.goToNextStep(from: self)
    }
}
