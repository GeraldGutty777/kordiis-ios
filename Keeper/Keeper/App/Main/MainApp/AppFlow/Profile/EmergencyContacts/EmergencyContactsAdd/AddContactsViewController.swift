//
//  AddContactsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 20/04/2025.
//

import UIKit

class AddContactsViewController: BaseViewController {
    
    @IBOutlet private weak var containerButtonView: UIView!
    @IBOutlet private weak var containerSearchView: UIView!
    @IBOutlet private weak var emergencyContactsLabel: UILabel!
    @IBOutlet private weak var searchField: UITextField!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emergencyButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    private func configureView() {
        containerButtonView.layer.cornerRadius = containerButtonView.frame.width / 2
        containerSearchView.layer.cornerRadius = 8
        containerSearchView.layer.borderWidth = 1
        containerSearchView.layer.borderColor = UIColor.blue50.cgColor
        emergencyContactsLabel.font = UIFont(fontName: .UrbanistMedium, size: 20)
        searchField.font = UIFont(fontName: .UrbanistRegular, size: 16)
        
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 70, right: 0)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(EmergencyContactTableViewCell.getNib(), forCellReuseIdentifier: EmergencyContactTableViewCell.identifier)
        
        emergencyButton.setTitle("EMERGENCY_CONTACTS_ADD_EMERGENCY_CONTACT".localized, for: .normal)
    }
    
    @IBAction private func closeTapped() {
        dismiss(animated: true)
    }
    
    @IBAction private func searchTapped() {
        searchField.becomeFirstResponder()
    }
    
    @IBAction private func emergencyContactTapped() {
        
    }

}

extension AddContactsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EmergencyContactTableViewCell") as! EmergencyContactTableViewCell
        cell.configureToAdd()
        cell.selectionStyle = .none
        cell.configure2()
        return cell
    }
    
}
