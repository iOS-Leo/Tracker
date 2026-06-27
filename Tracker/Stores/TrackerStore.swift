//
//  TrackerStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData

final class TrackerStore: NSObject {
    
    weak var delegate: TrackerStoreDelegate?
    
    private let context: NSManagedObjectContext
    private var fetchedResultsController: NSFetchedResultsController<TrackerCoreData>!
    
    var trackers: [TrackerCoreData] {
        fetchedResultsController.fetchedObjects ?? []
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        setupFetchedResultsController()
    }
    
    convenience override init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("AppDelegate not found")
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }
    
    private func setupFetchedResultsController() {
        let request = TrackerCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TrackerCoreData.title, ascending: true)]
        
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
            print("Ошибка загрузки трекеров: \(error.localizedDescription)")
        }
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

extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.trackerStoreDidUpdate()
    }
}
