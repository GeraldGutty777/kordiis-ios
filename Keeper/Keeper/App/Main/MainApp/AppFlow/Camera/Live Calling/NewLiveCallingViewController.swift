//
//  NewLiveCallingViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 19/08/2025.
//

import UIKit

class NewLiveCallingViewController: BaseViewController {

    @IBOutlet weak var picture: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!

    var notif: KordiisNotification? = nil
    var name: String?
    var image: String?

    var showCall: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        nameLabel.text = name
        if let image = image, !image.isEmpty {
            picture.setImageFromURL(URL(fileURLWithPath: image))
        } else {
            picture.image = .permissionUserIc
        }
        picture.layer.cornerRadius = picture.bounds.height / 2
    }

    @IBAction func joinButtonAction(_ sender: Any) {
        self.dismiss(animated: true) {
            self.showCall?()
        }
    }

    @IBAction func closeButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
}
