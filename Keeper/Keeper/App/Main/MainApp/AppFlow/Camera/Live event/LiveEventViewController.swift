//
//  LiveEventViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 30/07/2025.
//

import UIKit
import LiveKit
import LiveKitComponents
import AVFoundation

enum LiveType {
    case emisor
    case receptor
}

protocol LiveEventViewControllerDelegate: AnyObject {
    func showVideoSaved()
    func resetPreview()
}

class LiveEventViewController: BaseViewController {

    let currentType: LiveType = .emisor
    private let roomName: String = "RoomTest2"
    private var isParticipant: Bool = {
        return User.current?.email == "nacho2@test.com"
    }()

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var contentStackView: UIStackView!
    @IBOutlet weak var contentRemoteStackView: UIStackView!
    @IBOutlet weak var microphoneUserButton: UIButton!
    @IBOutlet weak var cameraUserButton: UIButton!
    @IBOutlet weak var volumeButton: UIButton!
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var microphoneButton: UIButton!

    var delegate: LiveEventViewControllerDelegate?
    lazy var room = Room(delegate: self)
    var backTrack: LocalVideoTrack!
    var frontTrack: LocalVideoTrack!
    var participants: [Participant] = []
    var remoteTrack: LocalVideoTrack!

    lazy var backVideoView: VideoView = {
        let videoView = VideoView()
        contentStackView.addArrangedSubview(videoView)
        videoView.mirrorMode = .off
        return videoView
    }()

    lazy var frontalVideoView: VideoView = {
        let videoView = VideoView()
        contentStackView.addArrangedSubview(videoView)
        videoView.mirrorMode = .mirror
        return videoView
    }()

    lazy var remoteFrontVideoView: VideoView = {
        let videoView = VideoView()
        contentRemoteStackView.addArrangedSubview(videoView)
//        videoView.mirrorMode = .mirror
        return videoView
    }()

    lazy var remoteBackVideoView: VideoView = {
        let videoView = VideoView()
//        contentRemoteStackView.addArrangedSubview(videoView)
        return videoView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        frontTrack = LocalVideoTrack.createCameraTrack(options: CameraCaptureOptions(position: .front))
        frontalVideoView.track = frontTrack

        backTrack = LocalVideoTrack.createCameraTrack(name: "back_camera", options: CameraCaptureOptions(position: .back))
        backVideoView.track = backTrack

        if isParticipant {
            remoteTrack = LocalVideoTrack.createCameraTrack(name: "remote", options: CameraCaptureOptions(position: .front))
        }

        prepareRooom()
    }

    private func prepareRooom() {
        let roomName: String = roomName //User.current?.email ?? ""
        let identity: String = User.current?.email ?? "" //UUID().uuidString
        APIClient.Live.GetToken(roomName: roomName, identity: identity)
            .dispatch { result in
                switch result {
                case .success(let success):
                    let token = success.token ?? ""
                    let url = "https://infinixsoft-dev-w8bs6qch.livekit.cloud?access_token=\(token)&auto_subscribe=1&sdk=iOS&version=2.15.4&protocol=16"
                    self.generateSecondRoom(url: url, token: token)
                case .failure(let failure):
                    print(failure.localizedDescription)
                }
            }
    }

    private func generateRoom(url: String, token: String) {
        Task {
            do {
                try await room.connect(url: url, token: token)
                // Connection successful...

//                try await room.localParticipant.setCamera(enabled: true, captureOptions: CameraCaptureOptions(position: .back))
                // Publishing camera & mic...
                try await room.localParticipant.setCamera(enabled: !isParticipant)
                try await room.localParticipant.setMicrophone(enabled: !isParticipant)

            } catch {
                // Failed to connect
            }
        }
    }

    private func generateSecondRoom(url: String, token: String) {
        Task {
            do {
                try await room.connect(url: url, token: token)
                // Connection successful...

                if !isParticipant {
                    try await room.localParticipant.publish(videoTrack: frontTrack)
                    try await room.localParticipant.publish(videoTrack: backTrack)
                    let localAudioTrack = LocalAudioTrack.createTrack(name: "Audio")
                    try await room.localParticipant.publish(audioTrack: localAudioTrack)
                } else {
                    try await room.localParticipant.publish(videoTrack: remoteTrack)
                }
                // Publishing camera & mic...
                try await room.localParticipant.setCamera(enabled: true)
                try await room.localParticipant.setMicrophone(enabled: true)

            } catch {
                // Failed to connect
            }
        }
    }

//    // MARK: - Cleanup
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cleanup()
    }

    private func cleanup() {
        Task {
            await stopCapturing()

            // Remover renderers
            frontTrack?.remove(videoRenderer: frontalVideoView)
            backTrack?.remove(videoRenderer: backVideoView)

            // Limpiar pistas
            frontTrack = nil
            backTrack = nil

            // Desconectar de la sala
            await room.disconnect()
        }
    }

    private func stopCapturing() async {
        // Detener captura de ambas cámaras
        Task {
            if let videoRemoteTrack = room.localParticipant.localVideoTracks.first {
                if videoRemoteTrack.streamState == .active {
                    try await room.localParticipant.unpublish(publication: videoRemoteTrack)
                }
            }
        }
    }
    
    private func muteOrUnmuteRemoteTrack() {
        Task {
            if room.localParticipant.isMicrophoneEnabled() {
                try await room.localParticipant.setMicrophone(enabled: false)
                microphoneUserButton.tintColor = .red90
                microphoneButton.tintColor = .red90
//                volumeButton.tintColor = .white
            } else {
                try await room.localParticipant.setMicrophone(enabled: true)
                microphoneUserButton.tintColor = .green80
                microphoneButton.tintColor = .white
//                volumeButton.tintColor = .red90
            }
        }
    }

    private func muteOrUnmuteLocalTrack() {
        Task {
            if room.localParticipant.isMicrophoneEnabled() {
                try await room.localParticipant.setMicrophone(enabled: false)
                microphoneUserButton.tintColor = .red90
                microphoneButton.tintColor = .red90
//                volumeButton.tintColor = .white
            } else {
                try await room.localParticipant.setMicrophone(enabled: true)
                microphoneUserButton.tintColor = .green80
                microphoneButton.tintColor = .white
//                volumeButton.tintColor = .red90
            }
        }
    }

    private func setMuteOrUnmuteAudio() {
        if isParticipant {
            muteOrUnmuteRemoteTrack()
        } else {
            muteOrUnmuteLocalTrack()
        }
    }

    @IBAction func volumeButtonAction(_ sender: Any) {
        setMuteOrUnmuteAudio()
    }

    @IBAction func microfoneButtonAction(_ sender: Any) {
        setMuteOrUnmuteAudio()
    }

    @IBAction func stopPrincipalCameraButtonAction(_ sender: Any) {
        Task {
            if !isParticipant {
                if frontTrack.capturer.captureState == .stopped {
                    try await backTrack.capturer.startCapture()
                    try await frontTrack.capturer.startCapture()
                } else {
                    try await backTrack.capturer.stopCapture()
                    try await frontTrack.capturer.stopCapture()
                }
            }
        }
    }

    @IBAction func microphoneUserButtonAction(_ sender: Any) {
        setMuteOrUnmuteAudio()
    }

    @IBAction func cameraUserButtonAction(_ sender: Any) {
//        let newVideoTrack = LocalVideoTrack.createCameraTrack()
        Task {
            if let videoRemoteTrack = room.localParticipant.localVideoTracks.first {
                print("Room con local participan")
                if isParticipant {
                    print("Es participante")
                    if remoteTrack.capturer.captureState == .stopped {
                        try await remoteTrack.capturer.startCapture()
                        cameraUserButton.tintColor = .green80
                    } else {
                        try await remoteTrack.capturer.stopCapture()
                        cameraUserButton.tintColor = .red90
                    }
                    if videoRemoteTrack.streamState == .active {
//                        try await room.localParticipant.unpublish(publication: videoRemoteTrack)
                    } else {
                    }
                } else {
                    print("No es participante")
                    if backTrack.capturer.captureState == .stopped {
                        print("Iniciar captura")
                        try await backTrack.capturer.startCapture()
                    } else {
                        print("Pausar captura")
                        try await backTrack.capturer.stopCapture()
                    }
                }
            } else {
                print("Room sin local participan")
//                try await room.localParticipant.publish(videoTrack: remoteTrack)
            }
        }
    }

    @IBAction func closeButtonAction(_ sender: Any) {
        Task{
            if !isParticipant {
                await self.room.disconnect()
            }
        }
        self.dismiss(animated: true) {
            self.delegate?.resetPreview()
            self.cleanup()
            self.delegate?.showVideoSaved()
        }
    }
}

extension LiveEventViewController: RoomDelegate {
    func room(_: Room, participant _: LocalParticipant, didPublishTrack publication: LocalTrackPublication) {
        guard let track = publication.track as? VideoTrack else { return }
        DispatchQueue.main.async {
            if track.name == "remote" {
                self.remoteFrontVideoView.track = track
                let remoteView = self.generateRemoteView(username: "Tu", track: track)
                self.contentRemoteStackView.addArrangedSubview(remoteView)
            } else if track.name == "back_camera" {
                self.backVideoView.track = track
            } else {
                self.frontalVideoView.track = track
            }
        }
    }

    func room(_: Room, participant remote: RemoteParticipant, didSubscribeTrack publication: RemoteTrackPublication) {
        guard let track = publication.track as? VideoTrack else { return }
        DispatchQueue.main.async {
            if track.name == "remote" {

            let remoteView = self.generateRemoteView(username: remote.identity?.stringValue ?? "", track: track)
            self.contentRemoteStackView.addArrangedSubview(remoteView)

            } else if track.name == "back_camera" {
                self.backVideoView.track = track
            } else {
                self.frontalVideoView.track = track
            }
        }
    }

    func room(_ room: Room, didUpdateSpeakingParticipants participants: [Participant]) {
        
    }

    func room(_ room: Room, participantDidDisconnect participant: RemoteParticipant) {
        
    }

    func room(_ room: Room, didDisconnectWithError error: LiveKitError?) {
        
    }

    private func generateRemoteView(username: String, track: VideoTrack?) -> UIView {
        let containerView = VideoView()
        containerView.mirrorMode = .mirror
        containerView.backgroundColor = .clear
        containerView.clipsToBounds = true
        containerView.track = track

        let imageView = UIImageView()
        imageView.image = nil
        imageView.tintColor = .gray
        imageView.contentMode = .scaleAspectFit
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        containerView.addSubview(imageView)

        let label = UILabel()
        label.text = username
        label.numberOfLines = 0
        label.textColor = .green80
        label.font = .Urbanist.semibold(withSize: 10)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(label)

        NSLayoutConstraint.activate([
            containerView.widthAnchor.constraint(equalToConstant: 80),
            containerView.heightAnchor.constraint(equalToConstant: 80),
            label.topAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.topAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            label.widthAnchor.constraint(equalToConstant: 70)
        ])

        return containerView
    }
}

extension LiveEventViewController: ParticipantDelegate {
    func participant(_ participant: Participant, didUpdateIsSpeaking isSpeaking: Bool) {
        print("\(participant.identity) is now speaking: \(participant.isSpeaking), audioLevel: \(participant.audioLevel)")
    }
}

extension LiveEventViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return participants.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let participant = participants[indexPath.item]
        let cell = collectionView.dequeue(cellType: ParticipantCell.self, at: indexPath)
        cell.configure(with: participant)
        return cell
    }
}

extension LiveEventViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        8
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        8
    }
}
