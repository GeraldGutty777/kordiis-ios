//
//  RecordingsTableViewCell.swift
//  Keeper
//
//  Created by Matias Castillo on 26/03/2025.
//

import UIKit

class RecordingsTableViewCell: UITableViewCell {
    
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var typeIncidentView: UIView!
    @IBOutlet private weak var spaceEventView: UIView!
    @IBOutlet private weak var nameEventLabel: UILabel!
    @IBOutlet private weak var durationEventLabel: UILabel!
    @IBOutlet private weak var distanceEventLabel: UILabel!
    @IBOutlet private weak var spaceEventLabel: UILabel!
    @IBOutlet private weak var typeIncidentLabel: UILabel!
    @IBOutlet private weak var cloudImageView: UIImageView!
    @IBOutlet private weak var youtubeImageView: UIImageView!
    @IBOutlet private weak var typeIncidentImageView: UIImageView!
    
    static let identifier = "RecordingsTableViewCell"
    
    static func getNib() -> UINib {
        return UINib(nibName: "RecordingsTableViewCell", bundle: nil)
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        configureView()
    }
    
    private func configureView() {
        nameEventLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 18)
        durationEventLabel.font = UIFont(fontName: .UrbanistMedium, size: 14)
        distanceEventLabel.font = UIFont(fontName: .UrbanistMedium, size: 14)
        spaceEventLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        typeIncidentLabel.font = UIFont(fontName: .UrbanistMedium, size: 12)
        
        containerView.layer.cornerRadius = 32
        typeIncidentView.layer.cornerRadius = 11
        spaceEventView.layer.cornerRadius = 8
    }
    
}
