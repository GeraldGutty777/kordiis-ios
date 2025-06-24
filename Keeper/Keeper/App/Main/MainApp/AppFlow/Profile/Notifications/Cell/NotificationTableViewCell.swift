//
//  NotificationTableViewCell.swift
//  Keeper
//
//  Created by Ignacio Arias on 11/06/2025.
//

import UIKit

class NotificationTableViewCell: UITableViewCell {

    @IBOutlet weak var circleImage: UIImageView!
    @IBOutlet weak var backView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
//        circleImage.tintColor = .clear
//        backView.backgroundColor = UIColor(red: 0.47, green: 0.47, blue: 0.5, alpha: 0.18)
    }

    
}
