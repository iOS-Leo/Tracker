//
//  TrackerService.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.07.2026.
//

import UIKit
import CoreData

final class TrackerService {
    
    let trackerStore: TrackerStore
    private let categoryStore: TrackerCategoryStore
    private let recordStore: TrackerRecordStore
    
    var onUpdate: (() -> Void)?
    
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
    
    // MARK: - Load
    
    func loadTrackers() -> [TrackerCategory] {
        categoryStore.loadCategories()
    }
    
    func loadCompletedTrackers() -> Set<TrackerRecord> {
        return recordStore.loadRecords()
    }
    func toggleTracker(trackerID: UUID, date: Date) {
        let normalizedDate = Calendar.current.startOfDay(for: date)
           
        if recordStore.hasRecord(for: trackerID, date: normalizedDate) {
                // Если есть — удаляем (снимаем галочку)
                try? recordStore.deleteRecord(for: trackerID, date: normalizedDate)
            } else {
                // Если нет — создаем (ставим галочку)
                if let tracker = trackerStore.fetchTracker(by: trackerID) {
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
        try? trackerStore.createTracker(
            title: name,
            emoji: emoji,
            color: color,
            schedule: schedule,
            isHabit: true,
            categoryTitle: categoryTitle  // ← Просто передаем название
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
        return CategoryViewModel(store: categoryStore)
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
