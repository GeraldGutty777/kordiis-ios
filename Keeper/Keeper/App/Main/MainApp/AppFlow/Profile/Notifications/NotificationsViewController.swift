//
//  NotificationsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 24/04/2025.
//

import UIKit

class NotificationsViewController: BaseViewController {

    @IBOutlet private weak var containerBottomView: UIView!
    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var sleepContainerView: UIView!
    @IBOutlet private weak var storageContainerView: UIView!
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLabel: UILabel!
    @IBOutlet private weak var sleepSwitchView: UISwitch!
    @IBOutlet private weak var tableView: UITableView!

    

    override func viewDidLoad() {
        super.viewDidLoad()
        backButtonTitle = "Notifications"

        recContainerView.layer.cornerRadius = recContainerView.frame.width / 2
        recInsideView.layer.cornerRadius = recInsideView.frame.width / 2
        sleepContainerView.layer.cornerRadius = 8
        storageContainerView.layer.cornerRadius = 8
        containerBottomView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        recContainerView.layer.borderWidth = 2
        recContainerView.layer.borderColor = UIColor.red90.cgColor
        containerBottomView.layer.cornerRadius = 8

        sleepRecLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 14)
        storageLabel.font = UIFont(fontName: .UrbanistSemiBold, size: 12)
        sleepSwitchView.set()

        configureTable()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        (tabBarController as? CustomTabBarController)?.customTabBar.isHidden = true
        (tabBarController as? CustomTabBarController)?.customTabBar.isUserInteractionEnabled = false
    }

    private func configureTable() {
        let cells = [NotificationTableViewCell.self]
        tableView.configure(delegate: self, dataSource: self, cells: cells)
    }
}

extension NotificationsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        5
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeue(cellType: NotificationTableViewCell.self)
        return cell
    }
}

extension NotificationsViewController: UITableViewDelegate {
    
}
