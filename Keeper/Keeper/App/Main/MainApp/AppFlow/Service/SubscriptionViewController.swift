//
//  SubscriptionViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 18/06/2025.
//

import UIKit

class SubscriptionViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }

    @IBAction func maybeLaterButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }

    @IBAction func continueButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
}
