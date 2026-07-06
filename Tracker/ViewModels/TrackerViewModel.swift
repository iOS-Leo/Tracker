//
//  TrackerViewModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.07.2026.
//

import UIKit

enum State {
    case empty
    case content([TrackerCategory])
}

struct TrackerCellModel {
    let title: String
    let emoji: String
    let color: UIColor
    let isCompleted: Bool
    let completedDays: Int
    let isEnabled: Bool
}

final class TrackerViewModel {
    
    private let service: TrackerService
    private var allCategories: [TrackerCategory] = []
    
    private(set) var visibleCategories: [TrackerCategory] = []
    private var completedTrackers: Set<TrackerRecord> = []
    
    var onStateChanged: ((State) -> Void)?
    
    init(service: TrackerService) {
        self.service = service
        service.trackerStore.delegate = self
    }
    
    private func updateState() {
        if visibleCategories.isEmpty {
            onStateChanged?(.empty)
        } else {
            onStateChanged?(.content(visibleCategories))
        }
    }
    
    func loadTrackers() {
        let loaded = service.loadTrackers()
        allCategories = loaded
    
        updateVisibleCategories(
                date: Date(),
                searchText: ""
            )
    }
    
    func updateVisibleCategories(date: Date, searchText: String) {
        
        let base = allCategories
        
        let calendar = Calendar.current
        let selectedWeekday = calendar.component(.weekday, from: date)
        let filterText = searchText.lowercased()
        
        visibleCategories = base.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                let matchesDay = tracker.schedule.contains(selectedWeekday)
                let matchesSearch = filterText.isEmpty || tracker.title.lowercased().contains(filterText)
                return matchesDay && matchesSearch
            }
            
            guard !trackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: trackers)
        }
        
        updateState()
    }
    
    
    func isTrackerCompleted(_ tracker: Tracker, for date: Date) -> Bool {
        return completedTrackers.contains { record in
            record.trackerId == tracker.id &&
            Calendar.current.isDate(record.date, inSameDayAs: date)
        }
    }
    
    func toggleTracker(_ tracker: Tracker, date: Date) {
        let today = Calendar.current.startOfDay(for: date)
        let record = TrackerRecord(trackerId: tracker.id, date: today)
        
        if !completedTrackers.insert(record).inserted {
            completedTrackers.remove(record)
        }
        updateState()
    }
    
    func completedDaysCount(for tracker: Tracker) -> Int {
        completedTrackers.filter { $0.trackerId == tracker.id }.count
    }
    
    func numberOfSections() -> Int {
        visibleCategories.count
    }
    
    func numberOfItems(in section: Int) -> Int {
        visibleCategories[section].trackers.count
    }
    
    func tracker(at indexPath: IndexPath) -> Tracker {
        visibleCategories[indexPath.section].trackers[indexPath.row]
    }
    
    func category(at section: Int) -> TrackerCategory {
        visibleCategories[section]
    }
    
    func createTracker(
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor
    ) {
        service.createTracker(
               name: name,
               schedule: schedule,
               emoji: emoji,
               color: color
           )

        loadTrackers()
        updateVisibleCategories(date: Date(), searchText: "")
    }
  
    func makeCellModel(for tracker: Tracker, date: Date) -> TrackerCellModel {
        let isFutureDate = date > Date()
        let isCompleted = isTrackerCompleted(tracker, for: date)
        let completedDays = completedDaysCount(for: tracker)
        
        return TrackerCellModel(
            title: tracker.title,
            emoji: tracker.emoji,
            color: tracker.color,
            isCompleted: isCompleted,
            completedDays: completedDays,
            isEnabled: !isFutureDate
        )
    }
    
    func cellModel(at indexPath: IndexPath, date: Date) -> TrackerCellModel {
        let tracker = tracker(at: indexPath)
        return makeCellModel(for: tracker, date: date)
    }
}

extension TrackerViewModel: TrackerStoreDelegate {
    func trackerStoreDidUpdate() {
        loadTrackers()
    }
}




