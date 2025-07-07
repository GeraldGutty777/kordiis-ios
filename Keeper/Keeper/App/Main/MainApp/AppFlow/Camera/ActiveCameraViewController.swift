//
//  ActiveCameraViewController.swift
//  Keeper
//
//  Created by Ignacio Arias on 22/05/2025.
//

import UIKit

import AVFoundation
import Photos
import ReplayKit
import Contacts
import HealthKit

class ActiveCameraViewController: BaseViewController, RPPreviewViewControllerDelegate {

    @IBOutlet weak var contentStackView: UIStackView!
    @IBOutlet weak var permissionView: UIView!

    @IBOutlet weak var saveButton: UIButton!

    @IBOutlet weak var customTopView: ViewPreview!

    @IBOutlet weak var customBottomView: ViewPreview!

    @IBOutlet weak var cameraPermissionImage:  UIImageView!
    @IBOutlet weak var monitorPermissionImage: UIImageView!
    @IBOutlet weak var contactPermissionImage: UIImageView!
    @IBOutlet weak var storagePermissionImage: UIImageView!

    @IBOutlet weak var timerLabel: UILabel!

    @IBOutlet weak var sleepModeNoteView: UIView!
    @IBOutlet weak var sleepModeNoteButton: UIButton!

    @IBOutlet weak var recordingNoteView: UIView!
    @IBOutlet weak var recordingNoteButton: UIButton!

    @IBOutlet weak var sleepSwitch: UISwitch!

    private let viewModel = CameraViewModel()

    private var circularWriter = CircularAssetWriter()

    var cameraManager = CameraBufferManager(duration: 30)

    private var timer: Timer?
    private var counter: Int = 0

    override func viewDidLoad() {
        super.viewDidLoad()

        timerLabel.layer.cornerRadius = 8
        timerLabel.layer.masksToBounds = true
        configurePermissions()
        setupCustomView()
        addNotifer()

        viewModel.$permissionsUpdated.sink { value in
            self.configurePermissions()
        }

        checkFirstTime()
        viewModel.startSimulation()
    }

    private func checkFirstTime() {
        if AuthenticationManager.shared.isFirstTimeUsed() {
            self.sleepModeNoteView.isHidden = false
        } else {
            if viewModel.checkPermissions() {
                activeCamera()
            }
        }
    }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            print("ME SACUDEN")
            if sleepSwitch.isOn {
                // necesita el sleep recording activo para grabar lo que tenia grabando y para que se active la grabacion pasiva.
                viewModel.isRecording = false
                cameraManager.saveLast30Seconds { [weak self] urls, error in
                    if let urls = urls {
                        print("Saved last 60 seconds to: \(urls)")
                        for url in urls {
                            UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
                        }
                    } else if let error = error {
                        print("Error saving video: \(error)")
                    }
                    self?.buttonCameraPress()
                }
            }
        }
    }
    //MARK:- Setup Dual Video Session
    private func setupCustomView() {
        customTopView.videoPreviewLayer.session = nil
        customTopView.videoPreviewLayer.setSessionWithNoConnection(cameraManager.dualVideoSession)
        cameraManager.frontViewLayer = customTopView.videoPreviewLayer
        customBottomView.videoPreviewLayer.session = nil
        customBottomView.videoPreviewLayer.setSessionWithNoConnection(cameraManager.dualVideoSession)
        cameraManager.backViewLayer = customBottomView.videoPreviewLayer
    }

    private func configurePermissions() {
        if viewModel.cameraPermission && viewModel.audioPermission {
            cameraPermissionImage.image = .successIc
        }

        if viewModel.contactPermission {
            contactPermissionImage.image = .successIc
        }

        if viewModel.healthPermission() {
            monitorPermissionImage.image = .successIc
        }

        if viewModel.libraryPermission {
            storagePermissionImage.image = .successIc
        }
    }

    func setUp() {
        #if targetEnvironment(simulator)
        return
        #endif
        // Set up the back and front video preview views.
        customBottomView.videoPreviewLayer.setSessionWithNoConnection(viewModel.dualVideoSession)
        customTopView.videoPreviewLayer.setSessionWithNoConnection(viewModel.dualVideoSession)

        // Store the back and front video preview layers so we can connect them to their inputs
        viewModel.backViewLayer = customBottomView.videoPreviewLayer
        viewModel.frontViewLayer = customTopView.videoPreviewLayer

        // Keep the screen awake
        UIApplication.shared.isIdleTimerDisabled = true

        dualVideoPermisson()

        let outputFileName = NSUUID().uuidString + ".mp4"
        viewModel.assetWriter = AssetWriter(fileName: outputFileName)
    }

    //MARK:- User Permission for Dual Video Session
    //ask user permissin for recording video from device
    func dualVideoPermisson() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            // The user has previously granted access to the camera.
            configureDualVideo()
            break

        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video, completionHandler: { granted in
                if granted {
                    self.configureDualVideo()
                }
            })

            break

        default:
            // The user has previously denied access.
            DispatchQueue.main.async {
                let changePrivacySetting = "Device doesn't have permission to use the camera, please change privacy settings"
                let message = NSLocalizedString(changePrivacySetting, comment: "Alert message when the user has denied access to the camera")
                let alertController = UIAlertController(title: "Error", message: message, preferredStyle: .alert)

                alertController.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))

                alertController.addAction(UIAlertAction(title: "Settings", style: .`default`,handler: { _ in
                    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsURL,  options: [:], completionHandler: nil)
                    }
                }))

                self.present(alertController, animated: true, completion: nil)
            }
        }
    }

    func configureDualVideo() {
        addNotifer()
        viewModel.dualVideoSessionQueue.async {
            self.setUpSession()
        }
    }

    func configureIndividualVideo() {
        customTopView.videoPreviewLayer.setSessionWithNoConnection(viewModel.singleVideoSession)
        viewModel.frontViewLayer = customTopView.videoPreviewLayer

        guard viewModel.setUpSingleCamera(on: self) else {
            DispatchQueue.main.async {
                let alertController = UIAlertController(title: "Error", message: "issue while setuping a camera", preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "OK",style: .cancel, handler: nil))
                self.present(alertController, animated: true, completion: nil)
            }
            return
        }
    }

    func setUpSession() {
        if !AVCaptureMultiCamSession.isMultiCamSupported {
            DispatchQueue.main.async {
                let alertController = UIAlertController(title: "Error", message: "Device is not supporting multicam feature", preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "OK",style: .cancel, handler: { [weak self] _ in
                    self?.customBottomView.isHidden = true
                    self?.configureIndividualVideo()
                }))
                self.present(alertController, animated: true, completion: nil)
            }
            return
        }

        guard viewModel.setUpBackCamera(on: self) else {
            DispatchQueue.main.async {
                let alertController = UIAlertController(title: "Error", message: "issue while setuping back camera", preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "OK",style: .cancel, handler: nil))
                self.present(alertController, animated: true, completion: nil)
            }
            return
        }

        guard viewModel.setUpFrontCamera(on: self) else {
            DispatchQueue.main.async {
                let alertController = UIAlertController(title: "Error", message: "issue while setuping front camera", preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "OK",style: .cancel, handler: nil))
                self.present(alertController, animated: true, completion: nil)
            }
            return
        }

        guard viewModel.setUpAudio(on: self) else {
            DispatchQueue.main.async {
                let alertController = UIAlertController(title: "Error", message: "issue while setuping audio session", preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "OK",style: .cancel, handler: nil))
                self.present(alertController, animated: true, completion: nil)
            }
            return
        }
    }

    //MARK:- Add Gestures and Handle Gesture Response
    func handleSingleTap() {
        print("startScreenRecording")
        viewModel.isRecording = true
        if cameraManager.setUpFrontCamera() && cameraManager.setUpBackCamera() {
            cameraManager.dualVideoSession.startRunning()
        }
    }

    func handleDoubleTap() {
        print("stopScreenRecording")
        viewModel.isRecording = false
        cameraManager.saveLast30Seconds { [weak self] urls, error in
            if self?.sleepSwitch.isOn == true {
                if let urls = urls {
                    print("Saved last 60 seconds to: \(urls)")
                    for url in urls {
                        UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
                    }
                    self?.cameraManager = CameraBufferManager(duration: 30)
                    self?.setupCustomView()
                } else if let error = error {
                    print("Error saving video: \(error)")
                }
            }
        }
    }

    func previewControllerDidFinish(_ previewController: RPPreviewViewController) {
        dismiss(animated: true)
    }

    @IBAction func sleepRecordingOnSwitch(_ sender: Any) {
        if !viewModel.checkPermissions() {
            self.sleepSwitch.isOn = false
        }
    }

    @IBAction func saveButtonAction(_ sender: Any) {
        if viewModel.isRecording {
            handleDoubleTap()
        } else {
            handleSingleTap()
        }
    }

    @IBAction func grantPermissionsButtonAction(_ sender: Any) {
        print("hi permissions")
        viewModel.searchAuthorize()
//        activeCameraLongPress()
    }

    @IBAction func sleepModeNoteButtonAction(_ sender: Any) {
        sleepModeNoteView.isHidden = true
        recordingNoteView.isHidden = false
    }

    @IBAction func recordingNoteButtonAction(_ sender: Any) {
        recordingNoteView.isHidden = true
    }
}

extension ActiveCameraViewController: AVCaptureVideoDataOutputSampleBufferDelegate,  AVCaptureAudioDataOutputSampleBufferDelegate {
   func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
       if let type = sampleBuffer.formatDescription?.mediaType, type == .video {
           circularWriter.write(buffer: sampleBuffer, bufferType: .video)
       } else {
           circularWriter.write(buffer: sampleBuffer, bufferType: .audioMic)
       }
   }
}

extension ActiveCameraViewController {
    //MARK:- Add and Handle Observers
    func addNotifer() {
        NotificationCenter.default.addObserver(self, selector: #selector(sessionRuntimeError), name: .AVCaptureSessionRuntimeError,object: viewModel.dualVideoSession)

        NotificationCenter.default.addObserver(self, selector: #selector(sessionWasInterrupted), name: .AVCaptureSessionWasInterrupted, object: viewModel.dualVideoSession)

        NotificationCenter.default.addObserver(self, selector: #selector(sessionInterruptionEnded), name: .AVCaptureSessionInterruptionEnded, object: viewModel.dualVideoSession)

        NotificationCenter.default.addObserver(self, selector: #selector(buttonCameraPress), name: Notification.Name("BUTTON_CAMERA_PRESS"), object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(activeCameraLongPress), name: Notification.Name("BUTTON_CAMERA_LONG_PRESS"), object: nil)
    }

    @objc private func activeCameraLongPress() {
        let vc = SubscriptionViewController()
        vc.modalPresentationStyle = .fullScreen
        self.navigationController?.present(vc, animated: true)
    }

    @objc private func buttonCameraPress() {
//        desactivateLimitTime()
//        activeCamera()
        if viewModel.isRecording {
            cameraManager.saveAllVideo { [weak self] urls, error in
                if let urls = urls {
                    print("Saved last 60 seconds to: \(urls)")
                    for url in urls {
                        UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
                    }
                    self?.cameraManager = CameraBufferManager(duration: 300)
//                    self?.setupCustomView()
                    self?.startRecordingAction()
                } else if let error = error {
                    print("Error saving video: \(error)")
                }
            }
        } else {
            cameraManager = CameraBufferManager(duration: 300)
            setupCustomView()
            startRecordingAction()
        }
    }

    private func activeCamera() {
        if viewModel.isRecording {
            stopRecordingAction()
        } else {
            startRecordingAction()
        }
    }

    private func stopRecordingAction() {
        handleDoubleTap()
        stopTimer()
        timerLabel.isHidden = true
        permissionView.isHidden = false
        contentStackView.isHidden = true
    }

    private func startRecordingAction() {
        handleSingleTap()
        startTimer()
        timerLabel.isHidden = false
        permissionView.isHidden = true
        contentStackView.isHidden = false
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func startTimer() {
        counter = 0
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
    }

    @objc private func updateTimer() {
        counter += 1
        let seconds: Int = counter % 60
        let minutes: Int = counter / 60
        let hours: Int = counter / 3600
        timerLabel.text = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    @objc func sessionWasInterrupted(notification: NSNotification) {
        print("Session was interrupted")
    }

    @objc func sessionInterruptionEnded(notification: NSNotification) {
        print("Session interrupt ended")
    }

    @objc func sessionRuntimeError(notification: NSNotification) {
        guard let errorValue = notification.userInfo?[AVCaptureSessionErrorKey] as? NSError else {
            return
        }

        let error = AVError(_nsError: errorValue)
        print("Capture session runtime error: \(error)")

        /*
        Automatically try to restart the session running if media services were
        reset and the last start running succeeded. Otherwise, enable the user
        to try to resume the session running.
        */
        if error.code == .mediaServicesWereReset {
            //Manage according to condition
        } else {
           //Manage according to condition
        }
    }
}
