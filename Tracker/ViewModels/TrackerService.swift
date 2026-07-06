//
//  TrackerService.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.07.2026.
//

import UIKit

final class TrackerService {
    
    let trackerStore: TrackerStore
    private let categoryStore: TrackerCategoryStore
    
    init(
        trackerStore: TrackerStore = TrackerStore(),
        categoryStore: TrackerCategoryStore = TrackerCategoryStore()
    ) {
        self.trackerStore = trackerStore
        self.categoryStore = categoryStore
    }
    
    // MARK: - Load
    
    func loadTrackers() -> [TrackerCategory] {
        let coreDataTrackers = trackerStore.trackers
        
        let trackers = coreDataTrackers.map {
            Tracker(
                id: $0.id ?? UUID(),
                title: $0.title ?? "",
                emoji: $0.emoji ?? "",
                color: ($0.color as? UIColor) ?? .systemBlue,
                schedule: $0.schedule?.components(separatedBy: ",").compactMap { Int($0) } ?? [],
                isHabit: $0.isHabit
            )
        }
        
        return trackers.isEmpty
        ? []
        : [TrackerCategory(title: "Без категории", trackers: trackers)]
    }

    // MARK: - Create

    func createTracker(
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor
    ) {
        let category: TrackerCategoryCoreData

        if let existing = categoryStore.categories.first(where: { $0.title == "Без категории" }) {
            category = existing
        } else {
            category = (try? categoryStore.createCategory(title: "Без категории"))
                ?? categoryStore.categories.first!
        }

        try? trackerStore.createTracker(
            title: name,
            emoji: emoji,
            color: color,
            schedule: schedule,
            isHabit: true,
            categoryTitle: category.title ?? "Без категории"
        )
    }
}
