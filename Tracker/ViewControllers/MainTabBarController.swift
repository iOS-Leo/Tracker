//
//  ViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 27.05.2026.
//

import UIKit

final class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
    }
    
    private func setupTabBar() {
        let trackerVC = TrackerViewController()
        let trackerNavigationController = UINavigationController(rootViewController: trackerVC)
        trackerNavigationController.tabBarItem = UITabBarItem(title: "Трекеры",
                                                              image: UIImage(resource: .trackerIV),
                                                              tag: 0)
        
        let statsVC = StatisticViewController()
        let statsNavigationController = UINavigationController(rootViewController: statsVC)
        statsNavigationController.tabBarItem = UITabBarItem(title: "Статистика",
                                                            image: UIImage(resource: .statsIV),
                                                            tag: 1)
        
        viewControllers = [trackerNavigationController, statsNavigationController]
        
        tabBar.tintColor = .blue
        tabBar.unselectedItemTintColor = .gray
    }
}

