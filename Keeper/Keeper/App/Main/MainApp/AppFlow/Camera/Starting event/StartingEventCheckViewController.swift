//
//  StartingEventCheckViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 08/07/2025.
//

import UIKit

protocol StartingEventCheckViewControllerDelegate: AnyObject {
    func showEvent()
    func cancelVideo()
}

class StartingEventCheckViewController: BaseViewController {

    @IBOutlet weak var backgroundTopView: UIView!
    @IBOutlet weak var heightConstraintLayout: NSLayoutConstraint!
    @IBOutlet weak var backgroundView: UIView!

    private let max = 60
    private var counter = 0
    private var timer: Timer?
    private var showNextValue: Bool = true

    weak var delegate: StartingEventCheckViewControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()

        backgroundTopView.addLightBlurStyle()
        backgroundView.addLightBlurStyle()
        backgroundView.roundCorners(corners: [.topLeft, .topRight], radius: 16.0)

        self.heightConstraintLayout.constant = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            UIView.animate(withDuration: 10, delay: 0.0, options: [], animations: {
                self.heightConstraintLayout.constant = UIScreen.main.bounds.width - 32
                self.view.layoutIfNeeded()
            }, completion: nil)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            if self.showNextValue {
                self.dismiss(animated: true) {
                    self.delegate?.showEvent()
                }
            }
        }
    }

    @IBAction func cancelButtonAction(_ sender: Any) {
        showNextValue = false
        self.dismiss(animated: true) {
            self.delegate?.cancelVideo()
        }
    }
}

class CustomSlider: UISlider {
    @IBInspectable var trackHeight: CGFloat = 2

    override func trackRect(forBounds bounds: CGRect) -> CGRect {
        return CGRect(origin: bounds.origin, size: CGSize(width: bounds.width, height: trackHeight))
    }
}

extension UIView {
   func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }

    func addLightBlurStyle() {
        let blurEffect = UIBlurEffect(style: UIBlurEffect.Style.light)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        blurEffectView.frame = self.bounds
        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.addSubview(blurEffectView)
    }
}
