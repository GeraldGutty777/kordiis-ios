//
//  LiveEventViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 30/07/2025.
//

import UIKit
import LiveKit
import LiveKitComponents

enum LiveType {
    case emisor
    case receptor
}

class LiveEventViewController: BaseViewController {
    
    let currentType: LiveType = .emisor

    @IBOutlet weak var contentStackView: UIStackView!

    lazy var room = Room(delegate: self)

    lazy var remoteVideoView: VideoView = {
        let videoView = VideoView()
//        view.addSubview(videoView)
        // Additional initialization ...
        contentStackView.addArrangedSubview(videoView)
        return videoView
    }()

    lazy var localVideoView: VideoView = {
        let videoView = VideoView()
//        view.addSubview(videoView)
        // Additional initialization ...
        contentStackView.addArrangedSubview(videoView)
        return videoView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .red

        prepareRooom()
    }

    private func prepareRooom() {
        let roomName: String = "RoomTest" //User.current?.email ?? ""
        let identity: String = User.current?.email ?? "" //UUID().uuidString
        APIClient.Live.GetToken(roomName: roomName, identity: identity)
            .dispatch { result in
                switch result {
                case .success(let success):
                    let token = success.token ?? ""
                    print(token)
                    let url = "wss://pixonhtml.xanthops.com/rtc?access_token=\(token)&auto_subscribe=1&sdk=iOS&version=2.15.4&protocol=16"
                    

                    let room = RoomScope(room: self.room, url: url, token: token, connect: true, enableCamera: true) {
                        
                    }

                    
//                    room.
                    self.generateRoom(url: url, token: token)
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

                // Publishing camera & mic...
                try await room.localParticipant.setCamera(enabled: false)
                try await room.localParticipant.setMicrophone(enabled: false)
            } catch {
                // Failed to connect
            }
        }
    }
}

extension LiveEventViewController: RoomDelegate {
    
    func room(_: Room, participant _: LocalParticipant, didPublishTrack publication: LocalTrackPublication) {
        guard let track = publication.track as? VideoTrack else { return }
        DispatchQueue.main.async {
            self.localVideoView.track = track
        }
    }

    func room(_: Room, participant _: RemoteParticipant, didSubscribeTrack publication: RemoteTrackPublication) {
        guard let track = publication.track as? VideoTrack else { return }
        DispatchQueue.main.async {
            self.remoteVideoView.track = track
        }
    }
    
    func room(_ room: Room, didUpdateSpeakingParticipants participants: [Participant]) {
//        print("\(participant.identity) is now speaking: \(participant.isSpeaking), audioLevel: \(participant.audioLevel)")

    }

    func room(_ room: Room, participantDidConnect participant: RemoteParticipant) {
        
    }
}

extension LiveEventViewController: ParticipantDelegate {
    
    func participant(_ participant: Participant, didUpdateIsSpeaking isSpeaking: Bool) {
        print("\(participant.identity) is now speaking: \(participant.isSpeaking), audioLevel: \(participant.audioLevel)")

    }
}
