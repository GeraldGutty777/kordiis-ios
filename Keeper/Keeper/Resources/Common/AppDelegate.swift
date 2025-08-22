//
//  AppDelegate.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit
import IQKeyboardManagerSwift
import FirebaseMessaging
import FirebaseCore

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.resignOnTouchOutside = true

        FirebaseApp.configure()

        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = SplashViewController()
        window?.makeKeyAndVisible()

        //Push Notifications
        registerPushNotification()
//        updateIconBadge()

        NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] (notification: Notification) in
            if UIApplication.shared.applicationState == .background {
//                self?.updateIconBadge()
            }
        }

        if let userInfo = launchOptions?[.remoteNotification] as? [String : AnyObject] {
            NotificationRouter().navigate(from: userInfo)
        }

        return true
    }

}

extension AppDelegate : UNUserNotificationCenterDelegate {

    func registerPushNotification() {
        UNUserNotificationCenter.current().delegate = self

        let authOptions : UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions, completionHandler: { _,_ in } )
        UIApplication.shared.registerForRemoteNotifications()
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        if APIClient.environment == .dev {
            Messaging.messaging().setAPNSToken(deviceToken, type: .sandbox)
        } else {
            Messaging.messaging().setAPNSToken(deviceToken, type: .prod)
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
//        let userInfo = notification.request.content.userInfo
//        print(userInfo)
//        NotificationRouter().analyzeNotification(from: userInfo)

        completionHandler([[.banner, .sound, .badge, .list]])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {

        guard let _ = User.current?.accessToken,
              let userInfo = response.notification.request.content.userInfo as? [String : AnyObject]
        else { return }

        NotificationRouter().navigate(from: userInfo)
        completionHandler()
    }

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        if application.applicationState != UIApplication.State.background {
            DispatchQueue.main.async { [weak self] in
                self?.updateIconBadge()
            }
        } else {
            updateIconBadge()
        }
    }

    func updateIconBadge() {
        UNUserNotificationCenter.current().getDeliveredNotifications { notifications in
            DispatchQueue.main.async {
                UIApplication.shared.applicationIconBadgeNumber = notifications.count
                NotificationCenter.default
                    .removeObserver(
                        self,
                        name: UIApplication.willEnterForegroundNotification,
                        object: nil
                    )
            }
        }
    }
}
