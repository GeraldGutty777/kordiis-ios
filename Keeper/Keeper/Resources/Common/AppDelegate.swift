//
//  AppDelegate.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit
import IQKeyboardManagerSwift

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        let window = UIWindow(frame: UIScreen.main.bounds)
        self.window = window
        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.resignOnTouchOutside = true
        
        let initialView = SplashViewController()
        
        window.rootViewController = initialView
        window.makeKeyAndVisible()
        
        return true
    }

}
