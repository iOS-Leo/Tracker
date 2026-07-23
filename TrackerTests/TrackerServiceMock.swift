//
//  TrackerServiceMock.swift
//  TrackerTests
//
//  Created by Leo Gabuev on 14.07.2026.
//

import UIKit
@testable import Tracker

final class TrackerServiceMock: TrackerServiceProtocol {
    var onUpdate: (() -> Void)?
    
    func loadTrackers() -> [TrackerCategory] {
        return []
    }
    
    func loadCompletedTrackers() -> Set<TrackerRecord> {
        return []
    }
    
    func toggleTracker(trackerID: UUID, date: Date) {}
    func togglePin(trackerID: UUID) {}
    func deleteTracker(trackerID: UUID) {}
    
    func createTracker(
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String,
        isHabit: Bool
    ) {}
    
    func updateTracker(
        trackerID: UUID,
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    ) {}
}
