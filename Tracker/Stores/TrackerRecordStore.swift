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
    
    init(context: NSManagedObjectContext, trackerID: UUID) {
        self.context = context
        super.init()
        setupFetchedResultsController(trackerID: trackerID)
    }
    
    private func setupFetchedResultsController(trackerID: UUID) {
        let request = TrackerRecordCoreData.fetchRequest()
        
        request.predicate = NSPredicate(
            format: "tracker.id == %@",
            trackerID as CVarArg
        )
        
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
        record.date = date
        record.tracker = tracker
        
        try context.save()
        return record
    }
}

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.recordStoreDidUpdate()
    }
}
