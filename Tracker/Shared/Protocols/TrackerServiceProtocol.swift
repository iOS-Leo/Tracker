//
//  TrackerServiceProtocol.swift
//  Tracker
//
//  Created by Leo Gabuev on 14.07.2026.
//

import UIKit

protocol TrackerServiceProtocol {
    var onUpdate: (() -> Void)? { get set }
    
    func loadTrackers() -> [TrackerCategory]
    func loadCompletedTrackers() -> Set<TrackerRecord>
    
    func toggleTracker(trackerID: UUID, date: Date)
    func togglePin(trackerID: UUID)
    func deleteTracker(trackerID: UUID)
    
    func createTracker(
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String,
        isHabit: Bool
    )
    
    func updateTracker(
        trackerID: UUID,
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    )
}
