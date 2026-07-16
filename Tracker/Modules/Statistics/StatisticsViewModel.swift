import Foundation

struct StatisticsItem {
    let value: Int
    let title: String
}

enum StatisticsState {
    case empty
    case content([StatisticsItem])
}

final class StatisticsViewModel {
    
    // MARK: - Properties
    
    private let service: TrackerServiceProtocol
    var onStateChanged: ((StatisticsState) -> Void)?
    private(set) var statisticsItems: [StatisticsItem] = []
    
    // MARK: - Init
    
    init(service: TrackerServiceProtocol) {
        self.service = service
    }
    
    // MARK: - Public Methods
    
    func loadStatistics() {
        calculateStatistics()
    }
    
    func numberOfItems() -> Int {
        return statisticsItems.count
    }
    
    func item(at index: Int) -> StatisticsItem {
        return statisticsItems[index]
    }
    
    // MARK: - Private Methods
    
    private func calculateStatistics() {
        let completedRecords = service.loadCompletedTrackers()
        let allCategories = service.loadTrackers()
        
        let totalTrackers = allCategories.reduce(0) { $0 + $1.trackers.count }
        
        if totalTrackers == 0 {
            statisticsItems = []
            onStateChanged?(.empty)
            return
        }
        
        let completedTrackersCount = Set(completedRecords.map { $0.trackerId }).count
        let perfectDays = calculatePerfectDays(completedRecords: completedRecords, categories: allCategories)
        let bestPeriod = calculateBestPeriod(completedRecords: completedRecords)
        let averageValue = calculateAverageValue(completedRecords: completedRecords, totalTrackers: totalTrackers)
        
        statisticsItems = [
            StatisticsItem(value: bestPeriod, title: Constants.Text.Statistics.bestPeriod),
            StatisticsItem(value: perfectDays, title: Constants.Text.Statistics.perfectDays),
            StatisticsItem(value: completedTrackersCount, title: Constants.Text.Statistics.completed),
            StatisticsItem(value: averageValue, title: Constants.Text.Statistics.average)
        ]
        
        onStateChanged?(.content(statisticsItems))
    }
    
    private func calculatePerfectDays(completedRecords: Set<TrackerRecord>, categories: [TrackerCategory]) -> Int {
        let calendar = Calendar.current
        var datesWithCompletions: [Date: Set<UUID>] = [:]
        
        for record in completedRecords {
            let startOfDay = calendar.startOfDay(for: record.date)
            if datesWithCompletions[startOfDay] == nil {
                datesWithCompletions[startOfDay] = Set()
            }
            datesWithCompletions[startOfDay]?.insert(record.trackerId)
        }
        
        var perfectDaysCount = 0
        
        for (date, completedTrackersOnDate) in datesWithCompletions {
            var expectedTrackersCount = 0
            for category in categories {
                for tracker in category.trackers {
                    let weekday = calendar.component(.weekday, from: date)
                    if tracker.schedule.contains(weekday) {
                        expectedTrackersCount += 1
                    }
                }
            }
            
            if expectedTrackersCount > 0 && completedTrackersOnDate.count == expectedTrackersCount {
                perfectDaysCount += 1
            }
        }
        
        return perfectDaysCount
    }
    
    private func calculateBestPeriod(completedRecords: Set<TrackerRecord>) -> Int {
        guard !completedRecords.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let uniqueDates = Set(completedRecords.map { calendar.startOfDay(for: $0.date) }).sorted()
        
        guard uniqueDates.count > 1 else { return uniqueDates.count }
        
        var maxStreak = 1
        var currentStreak = 1
        
        for i in 1..<uniqueDates.count {
            let previousDate = uniqueDates[i - 1]
            let currentDate = uniqueDates[i]
            
            if let nextDay = calendar.date(byAdding: .day, value: 1, to: previousDate),
               calendar.isDate(currentDate, inSameDayAs: nextDay) {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 1
            }
        }
        
        return maxStreak
    }
    
    private func calculateAverageValue(completedRecords: Set<TrackerRecord>, totalTrackers: Int) -> Int {
        guard totalTrackers > 0 else { return 0 }
        return completedRecords.count / totalTrackers
    }
}
