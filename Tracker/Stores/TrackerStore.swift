//
//  TrackerStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData

final class TrackerStore {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    convenience init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("AppDelegate not found")
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }
    
    func createTracker(title: String,
                       emoji: String,
                       color: UIColor,
                       schedule: [Int],
                       isHabit: Bool,
                       category: TrackerCategoryCoreData) throws -> TrackerCoreData {
        
        let tracker = TrackerCoreData(context: context)
        tracker.id = UUID()
        tracker.title = title
        tracker.emoji = emoji
        tracker.color = color
        tracker.schedule = schedule.map(String.init).joined(separator: ",")
        tracker.isHabit = isHabit
        tracker.category = category
        
        try context.save()
        return tracker
    }
}
