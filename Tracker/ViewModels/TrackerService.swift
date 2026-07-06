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
    
    var onUpdate: (() -> Void)?
    
    init(
        trackerStore: TrackerStore = TrackerStore(),
        categoryStore: TrackerCategoryStore = TrackerCategoryStore()
    ) {
        self.trackerStore = trackerStore
        self.categoryStore = categoryStore
        self.trackerStore.delegate = self
    }
    
    // MARK: - Load
    
    func loadTrackers() -> [TrackerCategory] {
        let categoryEntities = categoryStore.categories
        
        return categoryEntities.map { categoryEntity in
            let trackerEntities = categoryEntity.trackers?.allObjects as? [TrackerCoreData] ?? []
            
            let trackers = trackerEntities.map { trackerEntity in
                Tracker(
                    id: trackerEntity.id ?? UUID(),
                    title: trackerEntity.title ?? "",
                    emoji: trackerEntity.emoji ?? "",
                    color: (trackerEntity.color as? UIColor) ?? .systemBlue,
                    schedule: trackerEntity.schedule?.components(separatedBy: ",").compactMap { Int($0) } ?? [],
                    isHabit: trackerEntity.isHabit
                )
            }
            
            return TrackerCategory(title: categoryEntity.title ?? "Без категории", trackers: trackers)
        }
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
            if let newCategory = try? categoryStore.createCategory(title: "Без категории") {
                category = newCategory
            } else {
                print("Ошибка: не удалось создать категорию")
                return
            }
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

extension TrackerService: TrackerStoreDelegate {
    func trackerStoreDidUpdate() {
        onUpdate?()
    }
}
