//
//  AddContactTableViewCell.swift
//  Keeper
//
//  Created by Matias Castillo on 18/04/2025.
//

import UIKit

protocol AddContactTableViewCellDelegate: AnyObject {
    func addContactTapped()
}

class AddContactTableViewCell: UITableViewCell {
    
    @IBOutlet private weak var containerContactView: UIView!
    @IBOutlet private weak var addContactLabel: UILabel!
    
    static let identifier = "AddContactTableViewCell"
    
    static func getNib() -> UINib {
        return UINib(nibName: "AddContactTableViewCell", bundle: nil)
    }
    
    weak var delegate: AddContactTableViewCellDelegate?

    override func awakeFromNib() {
        super.awakeFromNib()
        configureView()
    }
    
    private func configureView() {
        containerContactView.layer.cornerRadius = 20
        addContactLabel.font = UIFont(fontName: .UrbanistRegular, size: 14)
    }
    
    @IBAction private func addContactPressed() {
        delegate?.addContactTapped()
    }
    
}
