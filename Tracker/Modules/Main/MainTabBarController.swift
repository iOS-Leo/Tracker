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
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let service = appDelegate.trackerService
        
        setupTabBar(service: service)
    }
    
    private func setupTabBar(service: TrackerService) {
        let trackerVC = TrackerView(service: service)
        let trackerNavigationController = UINavigationController(rootViewController: trackerVC)
        trackerNavigationController.tabBarItem = UITabBarItem(
            title: Constants.TabBar.trackers,
            image: UIImage(resource: .trackerIV),
            tag: 0
        )
        
        let statsVC = StatisticsViewController(service: service)
        let statsNavigationController = UINavigationController(rootViewController: statsVC)
        statsNavigationController.tabBarItem = UITabBarItem(title: Constants.TabBar.statistics,
                                                            image: UIImage(resource: .statsIV),
                                                            tag: 1)
        
        viewControllers = [trackerNavigationController, statsNavigationController]
        
        tabBar.tintColor = .blue
        tabBar.unselectedItemTintColor = .gray
    }
}

