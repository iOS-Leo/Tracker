//
//  TrackerModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 28.05.2026.
//

import UIKit

struct Tracker {
    let id: UUID
    let title: String
    let emoji: String
    let color: UIColor
    let schedule: [Int]
    let isHabit: Bool
    let isPinned: Bool
}
