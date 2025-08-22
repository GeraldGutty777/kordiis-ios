//
//  NotificationRouter.swift
//  Kordiis
//
//  Created by Ignacio Arias on 19/08/2025.
//

import Foundation
import UIKit

enum PushNotification: String {

    /// Cuando se genera un smart event, le debe llegar una notificación a los usuarios cercanos al emisor (según longitud y latitud, en un radio de 500m).
    case smartEvent = "smart_event_call"

    /// Cuando se genera un live event, le debe llegar una notificación a los usuarios cercanos al emisor (según longitud y latitud, en un radio de 500m).
    case liveEvent  = "live_event_call"

}

class NotificationRouter {
    func navigate(from notification: KordiisNotification) {
        navigate(from: toJSON(notification: notification) as [AnyHashable : Any])
    }

    private func toJSON(notification: KordiisNotification) -> [String:Any?] {
        [
            "type"                  : notification.type,
            "room"                  : notification.room,
            "User_fullname"         : notification.userFullname,
            "User_profile_picture"  : notification.userProfilePicture,
        ]
    }

    func navigate(from push: [AnyHashable : Any]) {
        guard let type = push["type"] as? String,
              let pushType = PushNotification(rawValue: type)
        else { return }

        if UIViewController.getTopViewController() is SplashViewController {
            DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: {
    //            let tab     = UIViewController.getTopViewController() as? CustomTabBarController
    //            let navVC   = tab?.selectedViewController as? UINavigationController
    //            let topNav  = navVC?.topViewController?.navigationController
    //            guard let topNav = topNav else { return }
                switch pushType {
                case .liveEvent, .smartEvent:
                    NotificationCenter.default.post(name: .notificationPress, object: nil, userInfo: push)
                }
            })
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                switch pushType {
                case .liveEvent, .smartEvent:
                    NotificationCenter.default.post(name: .notificationPress, object: nil, userInfo: push)
                }
            })
        }

    }
}
