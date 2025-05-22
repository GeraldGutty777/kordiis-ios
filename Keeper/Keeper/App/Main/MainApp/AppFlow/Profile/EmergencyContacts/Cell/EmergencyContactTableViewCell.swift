//
//  EmergencyContactTableViewCell.swift
//  Keeper
//
//  Created by Matias Castillo on 18/04/2025.
//

import UIKit

class EmergencyContactTableViewCell: UITableViewCell {
    
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var containerButtonView: UIView!
    @IBOutlet private weak var userImageView: UIImageView!
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var userPhoneNumberLabel: UILabel!
    @IBOutlet private weak var buttonImageView: UIImageView!
    @IBOutlet private weak var checkMarkButton: UIButton!
    
    static let identifier = "EmergencyContactTableViewCell"
    
    static func getNib() -> UINib {
        return UINib(nibName: "EmergencyContactTableViewCell", bundle: nil)
    }
    
    var onDeleteTapped: ( () -> () )?
    var onAddTapped: ( () -> () )?

    override func awakeFromNib() {
        super.awakeFromNib()
        configureView()
    }
    
    private func configureView() {
        userNameLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 16)
        userPhoneNumberLabel.font = UIFont(fontName: .UrbanistMedium, size: 14)
        containerView.layer.cornerRadius = 16
        userImageView.layer.cornerRadius = userImageView.frame.width / 2
        containerButtonView.layer.cornerRadius = containerButtonView.frame.width / 2
        checkMarkButton.isHidden = true
        containerButtonView.isHidden = false
    }
    
    func configure() {
//        buttonImageView.image = UIImage(named: "")
        userNameLabel.text = "James Brown"
        userPhoneNumberLabel.text = "+ 4901923123"
    }
    
    func configure2() {
//        buttonImageView.image = UIImage(named: "")
        userNameLabel.text = "Ben Davis"
        userPhoneNumberLabel.text = "+ 4903179412"
    }
    
    func configureToAdd() {
        containerButtonView.isHidden = true
        checkMarkButton.isHidden = false
    }
    
    @IBAction private func actionTapped() {
        onDeleteTapped?()
    }
    
    @IBAction private func checkMarkTapped(_ sender: UIButton) {
        checkMarkButton.isSelected.toggle()
        onAddTapped?()
    }
    
}
