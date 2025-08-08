//
//  LiveEventCollectionViewCell.swift
//  Kordiis
//
//  Created by Ignacio Arias on 06/08/2025.
//

import LiveKit
import UIKit

class ParticipantCell: UICollectionViewCell {
    static let identifier = "ParticipantCell"

    let videoView = VideoView()
    let nameLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(videoView)
        contentView.addSubview(nameLabel)

        videoView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            videoView.topAnchor.constraint(equalTo: contentView.topAnchor),
            videoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            videoView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            videoView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            nameLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4)
        ])

        nameLabel.textColor = .white
        nameLabel.font = UIFont.systemFont(ofSize: 12)
        nameLabel.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with participant: Participant) {
        nameLabel.text = participant.identity?.stringValue

        // Busca el track de video remoto
        if let remoteParticipant = participant as? RemoteParticipant,
           let videoTrack = remoteParticipant.firstCameraVideoTrack {
//            videoTrack .addRenderer(videoView)
            videoView.track = videoTrack
        }

        // O si es el localParticipant:
//        if let localParticipant = participant as? LocalParticipant,
//           let videoTrack = localParticipant.videoTracks.first?.track {
//            videoTrack.addRenderer(videoView)
//        }
    }
}
