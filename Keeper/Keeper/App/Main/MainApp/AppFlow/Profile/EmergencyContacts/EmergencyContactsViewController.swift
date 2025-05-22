//
//  EmergencyContactsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 10/04/2025.
//

import UIKit

class EmergencyContactsViewController: BaseViewController {

    @IBOutlet private weak var containerBottomView: UIView!
    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var sleepContainerView: UIView!
    @IBOutlet private weak var storageContainerView: UIView!
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLabel: UILabel!
    @IBOutlet private weak var emergencyDescriptionLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var sleepSwitchView: UISwitch!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        (tabBarController as? CustomTabBarController)?.customTabBar.isHidden = true
        (tabBarController as? CustomTabBarController)?.customTabBar.isUserInteractionEnabled = false
    }
    
    private func configureView() {
        backButtonTitle = "Emergency Contacts".localized
        
        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        sleepContainerView.layer.cornerRadius = 8
        storageContainerView.layer.cornerRadius = 8
        containerBottomView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor
        containerBottomView.layer.cornerRadius = 8
        
        emergencyDescriptionLabel.font = UIFont(fontName: .UrbanistRegular, size: 16)
        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        sleepSwitchView.set()
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(EmergencyContactTableViewCell.getNib(),
                           forCellReuseIdentifier: EmergencyContactTableViewCell.identifier)
        tableView.register(AddContactTableViewCell.getNib(),
                           forCellReuseIdentifier: AddContactTableViewCell.identifier)
    }

}

extension EmergencyContactsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 2 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AddContactTableViewCell") as! AddContactTableViewCell
            cell.selectionStyle = .none
            cell.delegate = self
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "EmergencyContactTableViewCell") as! EmergencyContactTableViewCell
            cell.selectionStyle = .none
            cell.configure()
            cell.onDeleteTapped = {
                let vc = DeleteContactAlertViewController()
                vc.modalPresentationStyle = .fullScreen
                self.present(vc, animated: true)
            }
            return cell
        }
    }
    
}

extension EmergencyContactsViewController: AddContactTableViewCellDelegate {
    func addContactTapped() {
        let vc = AddContactsViewController()
        present(vc, animated: true)
    }
}
