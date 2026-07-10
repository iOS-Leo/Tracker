//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Leo Gabuev on 27.05.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)
        let hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
           
           if hasSeenOnboarding {
               // Онбординг уже был показан — показываем главный экран
               window?.rootViewController = MainTabBarController()
           } else {
               // Онбординг не был показан — показываем его
               window?.rootViewController = OnboardingViewController()
           }
        //window?.rootViewController = OnboardingViewController()
        window?.makeKeyAndVisible()
    }
}

