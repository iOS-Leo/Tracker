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
    
    private let categoryStore: TrackerCategoryStore
    
    var trackers: [TrackerCoreData] {
        fetchedResultsController.fetchedObjects ?? []
    }

    init(context: NSManagedObjectContext) {
        self.context = context
        self.categoryStore = TrackerCategoryStore(context: context)
        super.init()
        setupFetchedResultsController()
    }
    
    convenience override init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            print("Ошибка: Не удалось найти AppDelegate. Используется временный контекст.")
            self.init(context: NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType))
            return
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }
    
    private func setupFetchedResultsController() {
        let request = TrackerCoreData.fetchRequest()
        request.sortDescriptors = [
                NSSortDescriptor(keyPath: \TrackerCoreData.isPinned, ascending: false),
                NSSortDescriptor(keyPath: \TrackerCoreData.title, ascending: true)
            ]
        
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
    
    func createTracker(
        title: String,
        emoji: String,
        color: UIColor,
        schedule: [Int],
        isHabit: Bool,
        categoryTitle: String) throws {
            let category = try categoryStore.fetchOrCreateCategory(title: categoryTitle)
            
            let tracker = TrackerCoreData(context: context)
            tracker.id = UUID()
            tracker.title = title
            tracker.emoji = emoji
            tracker.color = color
            tracker.schedule = schedule.map(String.init).joined(separator: ",")
            tracker.isHabit = isHabit
            tracker.category = category
            
            try context.save()
        }
    
    func togglePin(tracker: TrackerCoreData) throws {
        tracker.isPinned.toggle()
        try context.save()
    }

    func deleteTracker(_ tracker: TrackerCoreData) throws {
        context.delete(tracker)
        try context.save()
    }
    
    func fetchTracker(by id: UUID) -> TrackerCoreData? {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try? context.fetch(request).first
    }
    
    func updateTracker(
        id: UUID,
        title: String,
        emoji: String,
        color: UIColor,
        schedule: [Int],
        categoryTitle: String
    ) throws {
        guard let tracker = trackers.first(where: { $0.id == id }) else { return }
        
        tracker.title = title
        tracker.emoji = emoji
        tracker.color = color
        tracker.schedule = schedule.map(String.init).joined(separator: ",")
        
        if let category = categoryStore.categories.first(where: { $0.title == categoryTitle }) {
            tracker.category = category
        }
        
        try context.save()
    }
}

extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.trackerStoreDidUpdate()
    }
}
