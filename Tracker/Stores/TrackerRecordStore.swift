//
//  TrackerRecordStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData

final class TrackerRecordStore: NSObject {
    
    weak var delegate: TrackerRecordStoreDelegate?
    private var fetchedResultsController: NSFetchedResultsController<TrackerRecordCoreData>!
    
    private let context: NSManagedObjectContext
    
    var records: [TrackerRecordCoreData] {
        fetchedResultsController.fetchedObjects ?? []
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        setupFetchedResultsController()
    }
    
    convenience override init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
            self.init(context: context)
            return
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }
    
    private func setupFetchedResultsController() {
        let request = TrackerRecordCoreData.fetchRequest()
        
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TrackerRecordCoreData.date, ascending: false)]
        
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        fetchedResultsController.delegate = self
        
        do {
            try fetchedResultsController.performFetch()
        } catch {
            print(" Record FRC Error: \(error)")
        }
    }
    
    func createRecord(date: Date, for tracker: TrackerCoreData) throws -> TrackerRecordCoreData {
        let record = TrackerRecordCoreData(context: context)
        record.date = Calendar.current.startOfDay(for: date)
        record.tracker = tracker
        
        try context.save()
        return record
    }
    
    func deleteRecord(for trackerId: UUID, date: Date) throws {
        let normalizedDate = Calendar.current.startOfDay(for: date)
        
        let request = TrackerRecordCoreData.fetchRequest()
        request.predicate = NSPredicate(
            format: "tracker.id == %@ AND date == %@",
            trackerId as CVarArg,
            normalizedDate as NSDate
        )
        
        let results = try context.fetch(request)
        
        for record in results {
            context.delete(record)
        }
        
        try context.save()
    }
}

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.recordStoreDidUpdate()
    }
}
