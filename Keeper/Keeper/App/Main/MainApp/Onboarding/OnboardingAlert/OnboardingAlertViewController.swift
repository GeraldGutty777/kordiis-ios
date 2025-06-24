//
//  OnboardingAlertViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 13/02/2025.
//

import UIKit
import AVFoundation
import Contacts
import Photos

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
            delegate?.goToNextStep(permissionType: permissionType)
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
//                    self.delegate?.goToNextStep(permissionType: .cameraAndMicrophone)
                    self.checkStoragePermission()
                } else {
                    self.delegate?.openAlertStep(from: self, permissionType: .cameraAndMicrophone)
                }
            }
        }
    }

    private func checkStoragePermission() {
        if PHPhotoLibrary.authorizationStatus(for: .addOnly) == .authorized {
            self.delegate?.goToNextStep(permissionType: .cameraAndMicrophone)
        } else if PHPhotoLibrary.authorizationStatus(for: .addOnly) == .notDetermined {
            PHPhotoLibrary.requestAuthorization { status in
                if status == .authorized || status == .limited {
                    print("🚫 Sin permisos para acceder a la galería")
                } else {
                    print("✅ Permiso para guardar en galería")
                }

                DispatchQueue.main.async {
                    self.delegate?.goToNextStep(permissionType: .cameraAndMicrophone)
                }
            }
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
                    self.delegate?.goToNextStep(permissionType: self.permissionType)
                }
            }

        case .denied, .restricted:
            delegate?.openAlertStep(from: self, permissionType: .contacts)

        default:
            break
        }
    }

    @IBAction private func startTapped() {
        switch permissionType {
        case .cameraAndMicrophone:
            checkCameraPermission()
        case .heartBeat:
            delegate?.goToNextStep(from: self)
        case .contacts:
            requestContactsAccess()
        }
    }

    @IBAction private func skipTapped() {
//        navigationController?.popViewController(animated: true)
        delegate?.goToNextStep(permissionType: permissionType)
    }

}
