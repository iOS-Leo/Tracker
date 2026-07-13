//
//  CreateTrackerDelegate.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.06.2026.
//

import UIKit

protocol CreateTrackerDelegate: AnyObject {
    func didCreateTracker(name: String, schedule: [Int], emoji: String, color: UIColor,category: String,isHabit: Bool)
    
    func didUpdateTracker(tracker: Tracker, name: String, schedule: [Int], emoji: String, color: UIColor, category: String)
}
