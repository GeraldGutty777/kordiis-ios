//
//  NavigationHelper.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

enum NavigationHelper {
    static func setRoot(viewController: UIViewController, animated: Bool) {
        guard
            let window = UIApplication.shared.connectedScenes
                .flatMap({ ($0 as? UIWindowScene)?.windows ?? [] })
                .filter({ $0.isKeyWindow })
                .first
        else { return }

        if (animated == false || window.rootViewController == nil) {
            window.rootViewController = viewController
        } else if let snapshot = window.snapshotView(afterScreenUpdates: true) {

            viewController.view.addSubview(snapshot)

            window.rootViewController = viewController

            UIView.animate(
                withDuration: 0.35,
                animations: { snapshot.layer.opacity = 0 },
                completion: { _ in snapshot.removeFromSuperview() }
            )
        }
    }

     static func goToAuthorization() {
         let vc = AuthorizationViewController()
         let nav = UINavigationController(rootViewController: vc)
         NavigationHelper.setRoot(viewController: nav, animated: true)
    }

    static func toHome() {
//        let vc = TabBarViewController()
//        let nav = UINavigationController(rootViewController: vc)
//        NavigationHelper.setRoot(viewController: nav, animated: true)
    }

    static func toLogin() {
//        let vc = InitialViewController()
//        let nav = UINavigationController(rootViewController: vc)
//        NavigationHelper.setRoot(viewController: nav, animated: true)
   }
}
