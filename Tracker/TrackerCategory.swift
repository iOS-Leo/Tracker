//
//  TrackerCategory.swift
//  Tracker
//
//  Created by Leo Gabuev on 28.05.2026.
//

import UIKit

struct TrackerCategory {
    let title: String
    let trackers: [Tracker]
    
    init(title: String, trackers: [Tracker]) {
        self.title = title
        self.trackers = trackers
    }
}
