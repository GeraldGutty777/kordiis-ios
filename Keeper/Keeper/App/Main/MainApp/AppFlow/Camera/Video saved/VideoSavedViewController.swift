//
//  VideoSavedViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 04/07/2025.
//

import UIKit

class VideoSavedViewController: BaseViewController {

    @IBOutlet weak var backgroundBottomView: UIView!

    override func viewDidLoad() {
        super.viewDidLoad()

        backgroundBottomView.addLightBlurStyle()
    }

    @IBAction func acceptButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
}
