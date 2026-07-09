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
    private(set) var pinnedCategories: [TrackerCategory] = []
    var completedDaysCount: Int = 0 
    
    var onStateChanged: ((State) -> Void)?
    
    private var currentDate: Date = Date()
        private var currentSearchText: String = ""
    
    init(service: TrackerService) {
        self.service = service
        
        service.onUpdate = { [weak self] in
            self?.loadTrackers()
        }
    }
    
    private func updateState() {
        if visibleCategories.isEmpty && pinnedCategories.isEmpty {
            onStateChanged?(.empty)
        } else {
            onStateChanged?(.content(visibleCategories))
        }
    }
    
    func loadTrackers() {
        let loaded = service.loadTrackers()
        allCategories = loaded
        
        updateVisibleCategories(
            date: currentDate,
            searchText: currentSearchText
        )
    }
    
    func updateVisibleCategories(date: Date, searchText: String) {
        
        self.currentDate = date
        self.currentSearchText = searchText
        
        let base = allCategories
        
        let calendar = Calendar.current
        let selectedWeekday = calendar.component(.weekday, from: date)
        let filterText = searchText.lowercased()
        
        let allVisibleCategories: [TrackerCategory] = base.compactMap { (category) -> TrackerCategory? in
                let trackers = category.trackers.filter { tracker in
                    let matchesDay = tracker.schedule.contains(selectedWeekday)
                    let matchesSearch = filterText.isEmpty || tracker.title.lowercased().contains(filterText)
                    return matchesDay && matchesSearch
                }
                
                guard !trackers.isEmpty else { return nil }
                return TrackerCategory(title: category.title, trackers: trackers)
            }
            
            pinnedCategories = allVisibleCategories.map { category in
                let pinnedTrackers = category.trackers.filter { $0.isPinned }
                return TrackerCategory(title: category.title, trackers: pinnedTrackers)
            }.filter { !$0.trackers.isEmpty }
            
            visibleCategories = allVisibleCategories.map { category in
                let regularTrackers = category.trackers.filter { !$0.isPinned }
                return TrackerCategory(title: category.title, trackers: regularTrackers)
            }.filter { !$0.trackers.isEmpty }
            
            updateState()
    }
    
    
    func isTrackerCompleted(_ tracker: Tracker, for date: Date) -> Bool {
        let completedRecords = service.loadCompletedTrackers()
        let normalizedDate = Calendar.current.startOfDay(for: date)
        
        return completedRecords.contains { record in
            record.trackerId == tracker.id &&
            Calendar.current.isDate(record.date, inSameDayAs: date)
        }
    }
    
    func numberOfSections() -> Int {
        let hasPinned = !pinnedCategories.isEmpty
        return hasPinned ? 1 + visibleCategories.count : visibleCategories.count
    }

    func numberOfItems(in section: Int) -> Int {
        if !pinnedCategories.isEmpty && section == 0 {
            return pinnedCategories.reduce(0) { $0 + $1.trackers.count }
        }
        let adjustedSection = pinnedCategories.isEmpty ? section : section - 1
        return visibleCategories[adjustedSection].trackers.count
    }

    func tracker(at indexPath: IndexPath) -> Tracker {
        if !pinnedCategories.isEmpty && indexPath.section == 0 {
            var currentIndex = 0
            for category in pinnedCategories {
                if currentIndex + category.trackers.count > indexPath.row {
                    return category.trackers[indexPath.row - currentIndex]
                }
                currentIndex += category.trackers.count
            }
        }
        let adjustedSection = pinnedCategories.isEmpty ? indexPath.section : indexPath.section - 1
        return visibleCategories[adjustedSection].trackers[indexPath.row]
    }

    func categoryTitle(for section: Int) -> String {
        if !pinnedCategories.isEmpty && section == 0 {
            return "Закреплённые"
        }
        let adjustedSection = pinnedCategories.isEmpty ? section : section - 1
        return visibleCategories[adjustedSection].title
    }
    
    func toggleTracker(at indexPath: IndexPath, date: Date) {
        let tracker = tracker(at: indexPath)
        //let today = Calendar.current.startOfDay(for: date)
        //let record = TrackerRecord(trackerId: tracker.id, date: today)
        
        service.toggleTracker(trackerID: tracker.id, date: date)
    }
    
    func completedDaysCount(for tracker: Tracker) -> Int {
        let completedRecords = service.loadCompletedTrackers()
        return completedRecords.filter { $0.trackerId == tracker.id }.count
    }
    
    func createTracker(
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    ) {
        service.createTracker(
            name: name,
            schedule: schedule,
            emoji: emoji,
            color: color,
            categoryTitle: categoryTitle
        )
        
        loadTrackers()
    }
    
    func updateTracker(
        at indexPath: IndexPath,
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    ) {
        let tracker = tracker(at: indexPath)
        service.updateTracker(
            trackerID: tracker.id,
            name: name,
            schedule: schedule,
            emoji: emoji,
            color: color,
            categoryTitle: categoryTitle
        )
        loadTrackers()
    }
    
    func updateTracker(
        trackerID: UUID,
        name: String,
        schedule: [Int],
        emoji: String,
        color: UIColor,
        categoryTitle: String
    ) {
        service.updateTracker(
            trackerID: trackerID,
            name: name,
            schedule: schedule,
            emoji: emoji,
            color: color,
            categoryTitle: categoryTitle
        )
        loadTrackers()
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
    
    func togglePin(at indexPath: IndexPath) {
        let tracker = self.tracker(at: indexPath)
        service.togglePin(trackerID: tracker.id)
        loadTrackers()
    }

    func deleteTracker(at indexPath: IndexPath) {
        let tracker = self.tracker(at: indexPath)
        service.deleteTracker(trackerID: tracker.id)
        loadTrackers()

    }
}


