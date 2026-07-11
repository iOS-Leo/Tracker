//
//  TrackerRecordStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData
import Logging

final class TrackerRecordStore: NSObject {
    
    // MARK: - Properties
    
    weak var delegate: TrackerRecordStoreDelegate?
    private var fetchedResultsController: NSFetchedResultsController<TrackerRecordCoreData>!
    private let context: NSManagedObjectContext
    
    var records: [TrackerRecordCoreData] {
        fetchedResultsController.fetchedObjects ?? []
    }
    
    // MARK: - Init
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        setupFetchedResultsController()
    }
    
    // MARK: - Private Methods
    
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
            AppLogger.logger.error("Ошибка загрузки трекеров из CoreData: \(error.localizedDescription)")
        }
    }
    
    private func normalizeDate(_ date: Date) -> Date {
        return Calendar.current.startOfDay(for: date)
    }
    
    // MARK: - Public Methods
    
    func createRecord(date: Date, for tracker: TrackerCoreData) throws -> TrackerRecordCoreData {
        let record = TrackerRecordCoreData(context: context)
        record.date = normalizeDate(date)
        record.tracker = tracker
        
        try context.save()
        return record
    }
    
    func deleteRecord(for trackerId: UUID, date: Date) throws {
        let normalizedDate = normalizeDate(date)
        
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
    
    func loadRecords() -> Set<TrackerRecord> {
        return Set(records.map {
            TrackerRecord(
                trackerId: $0.tracker?.id ?? UUID(),
                date: $0.date ?? Date()
            )
        })
    }
    
    func hasRecord(for trackerId: UUID, date: Date) -> Bool {
        let normalizedDate = normalizeDate(date)
        return records.contains {
            $0.tracker?.id == trackerId &&
            Calendar.current.isDate($0.date ?? Date(), inSameDayAs: normalizedDate)
        }
    }
}

// MARK: - NSFetchedResultsControllerDelegate

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.recordStoreDidUpdate()
    }
}
