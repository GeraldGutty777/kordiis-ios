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

    private let locationManager = LocationManager()
    private let viewModel = CameraViewModel()

    private var circularWriter = CircularAssetWriter()

    var cameraManager = CameraBufferManager(duration: 30)

    private var timer: Timer?
    private var counter: Int = 0
    
    private var urlSaved: [URL] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        timerLabel.layer.cornerRadius = 8
        timerLabel.layer.masksToBounds = true
        configurePermissions()
        setupCustomView()
        addNotifer()

        viewModel.$permissionsUpdated.sink { value in
            self.configurePermissions()
        }.store(in: &cancellables)

        viewModel.$hearthRate.sink { value in
            if value > 140 {
                self.eventDetected()
            }
        }.store(in: &cancellables)

        checkFirstTime()
        viewModel.startSimulation()

//        DispatchQueue.main.asyncAfter(deadline: .now() + 7, execute: {
//            let vc =  NewLiveCallingViewController()
//            vc.showCall = {
//                self.viewModel.eventActive = false
//                let vc = LiveEventViewController(roomName: User.current?.email, currentType: .smart)
//                vc.delegate = self
//                vc.modalPresentationStyle = .fullScreen
//                self.present(vc, animated: true)
//                self.cancelAll()
//            }
//            vc.modalPresentationStyle = .fullScreen
//            self.present(vc, animated: true)
//        })

        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            guard let location = self.locationManager.location else { return }
            APIClient
                .Location
                .UpdateLocation(latitude: location.latitude, longitude: location.longitude)
                .dispatch { _ in }
        }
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
            viewModel.eventActive = true
            eventDetected()
        }
    }

    private func eventDetected() {
        if !viewModel.eventActive { return }
        if sleepSwitch.isOn {
            // necesita el sleep recording activo para grabar lo que tenia grabando y para que se active la grabacion pasiva.
            viewModel.isRecording = false
            sleepSwitch.isOn = false
            cameraManager.saveLast30Seconds { [weak self] urls, error in
                if let urls = urls {
                    print("Saved last 60 seconds to: \(urls)")
                    for url in urls {
                        UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
                    }
                    self?.urlSaved = urls
                    NotificationCenter.default.post(name: .showActiveEvent, object: nil)
                } else if let error = error {
                    print("Error saving video: \(error)")
                }
//                self?.buttonCameraPress()
            }
        }
    }

    @objc private func showEventCheck() {
        DispatchQueue.main.async {
            let vc = StartingEventCheckViewController()
            vc.delegate = self
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true)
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

    //MARK:- Add Gestures and Handle Gesture Response
    func handleSingleTap() {
        print("startScreenRecording")
//        viewModel.isRecording = true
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
        viewModel.searchAuthorize()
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

        NotificationCenter.default.addObserver(self, selector: #selector(buttonCameraPress), name: .buttonCameraPress, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(buttonCameraFinish), name: .buttonCameraFinish, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(activeCameraLongPress), name: .buttonCameraLongPress, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(showEventCheck), name: .showActiveEvent, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(cancelAll), name: .cancelAll, object: nil)

//        NotificationCenter.default.addObserver(self, selector: #selector(pushPressed), name: .notificationPress, object: nil)
        
        NotificationCenter.default.addObserver(forName: .notificationPress, object: nil, queue: .main) { notif in
            guard let roomName = notif.userInfo?["room"] as? String else { return }
            let vc =  NewLiveCallingViewController()
            vc.showCall = {
                self.viewModel.eventActive = false
                let vc = LiveEventViewController(roomName: roomName, currentType: .smart)
                vc.delegate = self
                vc.modalPresentationStyle = .fullScreen
                self.present(vc, animated: true)
                self.cancelAll()
            }
            
//            do {
//                let jsonData = try JSONSerialization.data(withJSONObject: notif.userInfo, options: [])
//                let decodedObject = try JSONDecoder().decode(KordiisNotification.self, from: jsonData)
//                vc.notif = decoded
//            }
//            vc.notif = notif.userInfo
            vc.name = notif.userInfo?["User_fullname"] as? String
            vc.image = notif.userInfo?["User_profile_picture"] as? String
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true)
        }
    }

//    @objc private func pushPressed(_ notification: Notification) {
//        guard let roomName = notification.userInfo?["room"] as? String else { return }
//        let vc =  NewLiveCallingViewController()
//        vc.showCall = {
//            self.viewModel.eventActive = false
//            let vc = LiveEventViewController(roomName: roomName, currentType: .smart)
//            vc.delegate = self
//            vc.modalPresentationStyle = .fullScreen
//            self.present(vc, animated: true)
//            self.cancelAll()
//        }
//        vc.modalPresentationStyle = .fullScreen
//        self.present(vc, animated: true)
//    }

    @objc private func cancelAll() {
        viewModel.isRecording = false
        stopTimer()
        cameraManager.dualVideoSession.stopRunning()
        cameraManager.saveAllVideo { _, _ in }
    }

    @objc private func activeCameraLongPress() {
        let vc = SubscriptionViewController()
        vc.modalPresentationStyle = .fullScreen
        self.navigationController?.present(vc, animated: true)
    }

    @objc private func buttonCameraPress() {
        if viewModel.isRecordingSingleVideo {
            cameraManager.saveAllVideo { [weak self] urls, error in
                if let urls = urls {
                    print("Saved last 60 seconds to: \(urls)")
                    for url in urls {
                        UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
                    }
                    self?.cameraManager = CameraBufferManager(duration: 300)
                    self?.startRecordingAction()
                    self?.viewModel.isRecordingSingleVideo = false
                } else if let error = error {
                    print("Error saving video: \(error)")
                }
            }
        } else {
            viewModel.isRecordingSingleVideo = true
            stopTimer()
            cameraManager = CameraBufferManager(duration: 300)
            setupCustomView()
            startRecordingAction()
        }
    }

    @objc private func buttonCameraFinish() {
        cameraManager.saveAllVideo { [weak self] urls, error in
            if let urls = urls {
                print("Saved last 60 seconds to: \(urls)")
                for url in urls {
                    UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
                }
                self?.cameraManager = CameraBufferManager(duration: 30)
                self?.setupCustomView()
                self?.stopTimer()
                self?.timerLabel.isHidden = true
                self?.viewModel.isRecording = false
                self?.urlSaved = urls
                let vc = VideoSavedViewController(urls: urls)
                vc.modalPresentationStyle = .overFullScreen
                self?.present(vc, animated: true)
            } else if let error = error {
                print("Error saving video: \(error)")
            }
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
        if viewModel.eventActive {
            viewModel.eventActive = false
        }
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
        if counter % 5 == 0 {
            viewModel.requestForHealRate()
        }
    }

    @objc func sessionWasInterrupted(notification: NSNotification) {
        print("Session was interrupted")
    }

    @objc func sessionInterruptionEnded(notification: NSNotification) {
        print("Session interrupt ended")
    }

    @objc func sessionRuntimeError(notification: NSNotification) {
        guard let errorValue = notification.userInfo?[AVCaptureSessionErrorKey] as? NSError else { return }

        let error = AVError(_nsError: errorValue)
        print("Capture session runtime error: \(error)")

        if error.code == .mediaServicesWereReset {
            //Manage according to condition
        } else {
           //Manage according to condition
        }
    }
}

extension ActiveCameraViewController: StartingEventCheckViewControllerDelegate {
    func showEvent() {
        viewModel.eventActive = false
        let vc = LiveEventViewController(roomName: User.current?.email, currentType: .smart)
        vc.delegate = self
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true)
        self.cancelAll()
    }

    func cancelVideo() {
        cameraManager.saveAllVideo { [weak self] _, _ in
            self?.cameraManager = CameraBufferManager(duration: 30)
            self?.setupCustomView()
            self?.startRecordingAction()
            self?.viewModel.setValueInHealthKit()
            self?.viewModel.eventActive = false
        }
    }
}

extension ActiveCameraViewController: LiveEventViewControllerDelegate {
    func resetPreview() {
        self.viewModel.isRecording = true
        self.startTimer()
        self.cameraManager.dualVideoSession.startRunning()
    }
    
    func showVideoSaved() {
        stopTimer()
        let vc = VideoSavedViewController(urls: urlSaved)
        vc.modalPresentationStyle = .overFullScreen
        vc.updateCurrentLive = {
            self.resetPreview()
        }
        self.present(vc, animated: true)
        urlSaved = []
    }
}
