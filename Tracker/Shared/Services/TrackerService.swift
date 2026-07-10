//
//  TrackerService.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.07.2026.
//

import UIKit
import CoreData

final class TrackerService {
    
    // MARK: - Properties
    
    let trackerStore: TrackerStore
    private let categoryStore: TrackerCategoryStore
    private let recordStore: TrackerRecordStore
    
    var onUpdate: (() -> Void)?
    
    // MARK: - Init
    
    init(
        context: NSManagedObjectContext,
        trackerStore: TrackerStore? = nil,
        categoryStore: TrackerCategoryStore? = nil,
        recordStore: TrackerRecordStore? = nil
    ) {
        let categoryStore = categoryStore ?? TrackerCategoryStore(context: context)
        let recordStore = recordStore ?? TrackerRecordStore(context: context)
        let trackerStore = trackerStore ?? TrackerStore(context: context, categoryStore: categoryStore)
        
        self.trackerStore = trackerStore
        self.categoryStore = categoryStore
        self.recordStore = recordStore
        
        self.trackerStore.delegate = self
        self.recordStore.delegate = self
    }
    
    // MARK: - Public Methods
    
    func loadTrackers() -> [TrackerCategory] {
        return categoryStore.loadCategories()
    }
    
    func loadCompletedTrackers() -> Set<TrackerRecord> {
        return recordStore.loadRecords()
    }
    
    func toggleTracker(trackerID: UUID, date: Date) {
        let normalizedDate = Calendar.current.startOfDay(for: date)
        
        if recordStore.hasRecord(for: trackerID, date: normalizedDate) {
            try? recordStore.deleteRecord(for: trackerID, date: normalizedDate)
        } else if let tracker = trackerStore.fetchTracker(by: trackerID) {
            try? recordStore.createRecord(date: normalizedDate, for: tracker)
        }
    }
    
    func togglePin(trackerID: UUID) {
        guard let trackerEntity = trackerStore.fetchTracker(by: trackerID) else { return }
        
        do {
            try trackerStore.togglePin(tracker: trackerEntity)
        } catch {
            print("Ошибка: \(error)")
        }
    }
    
    func deleteTracker(trackerID: UUID) {
        guard let trackerEntity = trackerStore.fetchTracker(by: trackerID) else { return }
        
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
        categoryTitle: String,
        isHabit: Bool
    ) {
        try? trackerStore.createTracker(
            title: name,
            emoji: emoji,
            color: color,
            schedule: schedule,
            isHabit: isHabit,
            categoryTitle: categoryTitle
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
    
    func makeCategoryViewModel() -> CategoryViewModel {
        return CategoryViewModel(store: categoryStore, service: self)
    }
    
    func deleteCategory(at index: Int) {
        guard index >= 0 && index < categoryStore.categories.count else {
            print("⚠️ Неверный индекс категории: \(index)")
            return
        }
        
        let categoryToDelete = categoryStore.categories[index]
        
        do {

            if let trackersSet = categoryToDelete.trackers,
               let trackers = trackersSet.allObjects as? [TrackerCoreData] {
                
                for tracker in trackers {
                    try trackerStore.deleteTracker(tracker)
                }
            }
            
            try categoryStore.deleteCategory(categoryToDelete)
            
            print("Категория '\(categoryToDelete.title ?? "")' и её трекеры успешно удалены")
        } catch {
            print("Ошибка при удалении категории: \(error.localizedDescription)")
        }
    }
}

// MARK: - TrackerStoreDelegate, TrackerRecordStoreDelegate

extension TrackerService: TrackerStoreDelegate, TrackerRecordStoreDelegate {
    func trackerStoreDidUpdate() {
        onUpdate?()
    }
    
    func recordStoreDidUpdate() {
        onUpdate?()
    }
}
