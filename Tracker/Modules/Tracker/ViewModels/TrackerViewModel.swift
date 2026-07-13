//
//  TrackerViewModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.07.2026.
//

import UIKit

// MARK: - Models

enum TrackerFilterType: Int, CaseIterable {
    case all = 0
    case today = 1
    case completed = 2
    case uncompleted = 3
    
    var title: String {
        switch self {
        case .all: return "Все трекеры"
        case .today: return "Трекеры на сегодня"
        case .completed: return "Завершенные"
        case .uncompleted: return "Незавершенные"
        }
    }
    
    var needsCheckmark: Bool {
        return self == .completed || self == .uncompleted
    }
}

enum State {
    case noData(Date)
    case noResults(Date)
    case content([TrackerCategory], Date)
}

struct TrackerCellModel {
    let title: String
    let emoji: String
    let color: UIColor
    let isCompleted: Bool
    let completedDays: Int
    let isEnabled: Bool
    let isPinned: Bool
}

// MARK: - ViewModel

final class TrackerViewModel {
    
    // MARK: - Properties
    
    private let service: TrackerService
    private var allCategories: [TrackerCategory] = []
    
    private(set) var visibleCategories: [TrackerCategory] = []
    private(set) var pinnedCategories: [TrackerCategory] = []
    
    var onStateChanged: ((State) -> Void)?
    
    private var currentDate: Date = Date()
    private var currentSearchText: String = ""
    private var currentFilter: TrackerFilterType = .all
    
    
    // MARK: - Init
    
    init(service: TrackerService) {
        self.service = service
        
        service.onUpdate = { [weak self] in
            self?.loadTrackers()
        }
    }
    
    // MARK: - Public Methods
    
    func loadTrackers() {
        allCategories = service.loadTrackers()
        updateVisibleCategories(date: currentDate, searchText: currentSearchText)
    }
    
    func updateVisibleCategories(date: Date, searchText: String) {
        currentDate = date
        currentSearchText = searchText
        
        let filteredCategories = filterCategories(by: date, searchText: searchText)
        
        pinnedCategories = extractPinnedTrackers(from: filteredCategories)
        visibleCategories = extractRegularTrackers(from: filteredCategories)
        
        updateState()
    }
    
    func numberOfSections() -> Int {
        hasPinnedTrackers ? 1 + visibleCategories.count : visibleCategories.count
        
    }
    
    func numberOfItems(in section: Int) -> Int {
        if isPinnedSection(section) {
            return pinnedCategories.reduce(0) { $0 + $1.trackers.count }
        }
        return visibleCategories[adjustedSection(for: section)].trackers.count
    }
    
    func tracker(at indexPath: IndexPath) -> Tracker {
        if isPinnedSection(indexPath.section) {
            var currentIndex = 0
            for category in pinnedCategories {
                if currentIndex + category.trackers.count > indexPath.row {
                    return category.trackers[indexPath.row - currentIndex]
                }
                currentIndex += category.trackers.count
            }
        }
        return visibleCategories[adjustedSection(for: indexPath.section)].trackers[indexPath.row]
    }
    
    func applyFilter(_ filter: TrackerFilterType) {
        currentFilter = filter
        
        if filter == .today {
            currentDate = Date()
        }
        
        updateVisibleCategories(date: currentDate, searchText: currentSearchText)
    }
    
    
    func getCurrentFilter() -> TrackerFilterType {
        return currentFilter
    }
    
    
    func isFilterActive() -> Bool {
        return currentFilter == .completed || currentFilter == .uncompleted
    }
    
    func categoryTitle(for section: Int) -> String {
        if isPinnedSection(section) {
            return "Закреплённые"
        }
        return visibleCategories[adjustedSection(for: section)].title
    }
    
    func toggleTracker(at indexPath: IndexPath, date: Date) {
        let tracker = tracker(at: indexPath)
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
        categoryTitle: String,
        isHabit: Bool
    ) {
        service.createTracker(
            name: name,
            schedule: schedule,
            emoji: emoji,
            color: color,
            categoryTitle: categoryTitle,
            isHabit: isHabit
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
    
    func cellModel(at indexPath: IndexPath, date: Date) -> TrackerCellModel {
        let tracker = tracker(at: indexPath)
        return makeCellModel(for: tracker, date: date)
    }
    
    func togglePin(at indexPath: IndexPath) {
        let tracker = tracker(at: indexPath)
        service.togglePin(trackerID: tracker.id)
        loadTrackers()
    }
    
    func deleteTracker(at indexPath: IndexPath) {
        let tracker = tracker(at: indexPath)
        service.deleteTracker(trackerID: tracker.id)
        loadTrackers()
    }
    
    // MARK: - Private Methods
    
    private func updateState() {
        let calendar = Calendar.current
        let selectedWeekday = calendar.component(.weekday, from: currentDate)
        
        let hasAnyTrackersOnDate = allCategories.contains { category in
            category.trackers.contains { tracker in
                tracker.schedule.contains(selectedWeekday)
            }
        }
        
        let hasFilteredContent = !visibleCategories.isEmpty || !pinnedCategories.isEmpty
        
        if hasFilteredContent {
            onStateChanged?(.content(visibleCategories, currentDate))
        } else if !hasAnyTrackersOnDate {
            onStateChanged?(.noData(currentDate))
        } else {
            onStateChanged?(.noResults(currentDate))
        }
    }
    
    private func filterCategories(by date: Date, searchText: String) -> [TrackerCategory] {
        let calendar = Calendar.current
        let selectedWeekday = calendar.component(.weekday, from: date)
        let filterText = searchText.lowercased()
        let completedRecords = service.loadCompletedTrackers()
        
        return allCategories.compactMap { category in
            let filteredTrackers = category.trackers.filter { tracker in
                let matchesDay = tracker.schedule.contains(selectedWeekday)
                let matchesSearch = filterText.isEmpty ||
                tracker.title.lowercased().contains(filterText)
                
                let isCompleted = completedRecords.contains { record in
                    record.trackerId == tracker.id &&
                    Calendar.current.isDate(record.date, inSameDayAs: date)
                }
                
                let matchesStatus: Bool
                switch currentFilter {
                case .all, .today: matchesStatus = true
                case .completed: matchesStatus = isCompleted
                case .uncompleted: matchesStatus = !isCompleted
                }
                
                return matchesDay && matchesSearch && matchesStatus
            }
            
            guard !filteredTrackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: filteredTrackers)
        }
    }
    
    private func extractPinnedTrackers(from categories: [TrackerCategory]) -> [TrackerCategory] {
        return categories.compactMap { category in
            let pinnedTrackers = category.trackers.filter { $0.isPinned }
            guard !pinnedTrackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: pinnedTrackers)
        }
    }
    
    private func extractRegularTrackers(from categories: [TrackerCategory]) -> [TrackerCategory] {
        return categories.compactMap { category in
            let regularTrackers = category.trackers.filter { !$0.isPinned }
            guard !regularTrackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: regularTrackers)
        }
    }
    
//    private func isTrackerCompleted(_ tracker: Tracker, for date: Date) -> Bool {
//        let completedRecords = service.loadCompletedTrackers()
//        
//        return completedRecords.contains { record in
//            record.trackerId == tracker.id &&
//            Calendar.current.isDate(record.date, inSameDayAs: date)
//        }
//    }
    
    private func makeCellModel(for tracker: Tracker, date: Date) -> TrackerCellModel {
        let isFutureDate = date > Date()
        //let isCompleted = isTrackerCompleted(tracker, for: date)
        let completedRecords = service.loadCompletedTrackers()
        let isCompleted = completedRecords.contains { record in
                record.trackerId == tracker.id &&
                Calendar.current.isDate(record.date, inSameDayAs: date)
            }
            
        let completedDays = completedDaysCount(for: tracker)
        
        return TrackerCellModel(
            title: tracker.title,
            emoji: tracker.emoji,
            color: tracker.color,
            isCompleted: isCompleted,
            completedDays: completedDays,
            isEnabled: !isFutureDate,
            isPinned: tracker.isPinned
        )
    }
    
    // MARK: - Helper Properties & Methods
    
    private var hasPinnedTrackers: Bool {
        return !pinnedCategories.isEmpty
    }
    
    private func isPinnedSection(_ section: Int) -> Bool {
        return hasPinnedTrackers && section == 0
    }
    
    private func adjustedSection(for section: Int) -> Int {
        return hasPinnedTrackers ? section - 1 : section
    }
}
