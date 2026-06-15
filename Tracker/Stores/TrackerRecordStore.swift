//
//  TrackerRecordStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData

final class TrackerRecordStore {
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
    
    func createRecord(date: Date, for tracker: TrackerCoreData) throws -> TrackerRecordCoreData {
        let record = TrackerRecordCoreData(context: context)
        record.date = date
        record.tracker = tracker
        
        try context.save()
        return record
    }
}
