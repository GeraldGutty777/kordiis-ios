//
//  RecordingsViewController.swift
//  Keeper
//
//  Created by Matias Castillo on 26/03/2025.
//

import UIKit

class RecordingsViewController: BaseViewController {
    
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var containerBottomView: UIView!
    @IBOutlet private weak var recContainerView: UIView!
    @IBOutlet private weak var recInsideView: UIView!
    @IBOutlet private weak var sleepContainerView: UIView!
    @IBOutlet private weak var storageContainerView: UIView!
    @IBOutlet private weak var sleepRecLabel: UILabel!
    @IBOutlet private weak var storageLabel: UILabel!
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
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(RecordingsTableViewCell.getNib(), forCellReuseIdentifier: RecordingsTableViewCell.identifier)
        backButtonTitle = "RECORDINGS_TITLE".localized
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 20, right: 0)
        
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
        
        let button = UIButton(type: .system)
        let image = UIImage(named: "filter_ic")
        button.setImage(image, for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.bgBlack16
        button.layer.cornerRadius = 20
        button.clipsToBounds = true
        
        button.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        button.addTarget(self, action: #selector(filterTapped), for: .touchUpInside)
        
        let barButtonItem = UIBarButtonItem(customView: button)
        self.navigationItem.rightBarButtonItem = barButtonItem
    }
    
    @objc func filterTapped() {
        
    }

}

extension RecordingsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: RecordingsTableViewCell.identifier, for: indexPath) as! RecordingsTableViewCell
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = RecordingDetailViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
    
}
