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
    private let recordStore: TrackerRecordStore
    
    var onUpdate: (() -> Void)?
    
    init(
        trackerStore: TrackerStore = TrackerStore(),
        categoryStore: TrackerCategoryStore = TrackerCategoryStore(),
        recordStore: TrackerRecordStore = TrackerRecordStore()
    ) {
        self.trackerStore = trackerStore
        self.categoryStore = categoryStore
        self.recordStore = recordStore
        self.trackerStore.delegate = self
        self.recordStore.delegate = self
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
                    isHabit: trackerEntity.isHabit,
                    isPinned: trackerEntity.isPinned
                )
            }
            
            return TrackerCategory(title: categoryEntity.title ?? "Без категории", trackers: trackers)
        }
    }
    
    func loadCompletedTrackers() -> Set<TrackerRecord> {
            let records = recordStore.records
            return Set(records.map {
                TrackerRecord(
                    trackerId: $0.tracker?.id ?? UUID(),
                    date: $0.date ?? Date()
                )
            })
        }
    func toggleTracker(trackerID: UUID, date: Date) {
            let normalizedDate = Calendar.current.startOfDay(for: date)
            
            let existingRecords = recordStore.records.filter {
                $0.tracker?.id == trackerID &&
                Calendar.current.isDate($0.date ?? Date(), inSameDayAs: normalizedDate)
            }
            
            if !existingRecords.isEmpty {
                try? recordStore.deleteRecord(for: trackerID, date: normalizedDate)
            } else {
                if let tracker = trackerStore.trackers.first(where: { $0.id == trackerID }) {
                    try? recordStore.createRecord(date: normalizedDate, for: tracker)
                }
            }
        }
    
    // MARK: - Create
    
    func togglePin(trackerID: UUID) {
        guard let trackerEntity = trackerStore.fetchTracker(by: trackerID) else { return }
        
        do {
            try trackerStore.togglePin(tracker: trackerEntity)
        } catch {
            print("Ошибка: \(error)")
        }
    }

    func deleteTracker(trackerID: UUID) {
        guard let trackerEntity = trackerStore.trackers.first(where: { $0.id == trackerID }) else { return }
        
        do {
            try trackerStore.deleteTracker(trackerEntity)
        } catch {
            print("Ошибка при удалении: \(error)")
        }
    }
    
    func createTracker(
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    ) {
        let category: TrackerCategoryCoreData
        
        if let existing = categoryStore.categories.first(where: { $0.title == categoryTitle }) {
            category = existing
        } else {
            if let newCategory = try? categoryStore.createCategory(title: categoryTitle) {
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
    
    func updateTracker(
        trackerID: UUID,
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    ) {
        try? trackerStore.updateTracker(
            id: trackerID,
            title: name,
            emoji: emoji,
            color: color,
            schedule: schedule,
            categoryTitle: categoryTitle
        )
    }
}

extension TrackerService: TrackerStoreDelegate, TrackerRecordStoreDelegate {
    func trackerStoreDidUpdate() {
        onUpdate?()
    }
    
    func recordStoreDidUpdate() {
        onUpdate?()
    }
}
