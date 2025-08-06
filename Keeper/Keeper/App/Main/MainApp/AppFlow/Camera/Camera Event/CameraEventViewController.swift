//
//  CameraEventViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import UIKit
import LiveKitComponents

protocol CameraEventViewControllerDelegate: AnyObject {
    func showVideoSaved()
}

class CameraEventViewController: BaseViewController {

    @IBOutlet weak var topViewPreview: ViewPreview!
    @IBOutlet weak var bottomViewPreview: ViewPreview!
    @IBOutlet weak var contentStackView: UIStackView!
    
    lazy var backVideoView: VideoView = {
        let videoView = VideoView()
        contentStackView.addArrangedSubview(videoView)
        return videoView
    }()

    lazy var frontalVideoView: VideoView = {
        let videoView = VideoView()
        contentStackView.addArrangedSubview(videoView)
        return videoView
    }()

//    var cameraManager = CameraBufferManager(duration: 300)

    weak var delegate: CameraEventViewControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupCustomView()

//        if cameraManager.setUpFrontCamera() && cameraManager.setUpBackCamera() {
//            cameraManager.dualVideoSession.startRunning()
//        }
    }

    private func setupCustomView() {
//        topViewPreview.videoPreviewLayer.session = nil
//        topViewPreview.videoPreviewLayer.setSessionWithNoConnection(cameraManager.dualVideoSession)
//        cameraManager.frontViewLayer = topViewPreview.videoPreviewLayer
//        bottomViewPreview.videoPreviewLayer.session = nil
//        bottomViewPreview.videoPreviewLayer.setSessionWithNoConnection(cameraManager.dualVideoSession)
//        cameraManager.backViewLayer = bottomViewPreview.videoPreviewLayer
    }

    @IBAction func closeButtonAction(_ sender: Any) {
        self.dismiss(animated: true) {
            self.delegate?.showVideoSaved()
        }
    }
}
