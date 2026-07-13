//
//  TrackerCategoryStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData
import Logging

final class TrackerCategoryStore: NSObject {
    
    // MARK: - Properties
    
    weak var delegate: TrackerCategoryStoreDelegate?
    private let context: NSManagedObjectContext
    private var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData>!
    
    var categories: [TrackerCategoryCoreData] {
        fetchedResultsController.fetchedObjects ?? []
    }
    
    // MARK: - Init
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        setupFetchedResultsController()
    }
    
    deinit {
        fetchedResultsController.delegate = nil
        AppLogger.logger.debug("Store категории удален из памяти")
    }
    
    // MARK: - Private Methods
    
    private func setupFetchedResultsController() {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TrackerCategoryCoreData.title, ascending: true)]
        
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
            AppLogger.logger.error("Ошибка загрузки категории из CoreData: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Public Methods
    
    func createCategory(title: String) throws -> TrackerCategoryCoreData {
        let category = TrackerCategoryCoreData(context: context)
        category.title = title
        
        try context.save()
        return category
    }
    
    func fetchOrCreateCategory(title: String) throws -> TrackerCategoryCoreData {
        let request: NSFetchRequest<TrackerCategoryCoreData> = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)
        
        let results = try context.fetch(request)
        
        if let existingCategory = results.first {
            return existingCategory
        }
        return try createCategory(title: title)
    }
    
    func updateCategory(_ category: TrackerCategoryCoreData, with newTitle: String) throws {
        category.title = newTitle
        try context.save()
    }
    
    func deleteCategory(_ category: TrackerCategoryCoreData) throws {
        context.delete(category)
        try context.save()
    }
}

// MARK: - NSFetchedResultsControllerDelegate

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        AppLogger.logger.debug("FRC прислал уведомление об изменении категорий")
        delegate?.categoryStoreDidUpdate()
    }
}

// MARK: - Data Loading

extension TrackerCategoryStore {
    func loadCategories() -> [TrackerCategory] {
        return categories.map { categoryEntity in
            let trackerEntities = categoryEntity.trackers?.allObjects as? [TrackerCoreData] ?? []
            
            let trackers = trackerEntities.map { trackerEntity in
                Tracker(
                    id: trackerEntity.id ?? UUID(),
                    title: trackerEntity.title ?? "",
                    emoji: trackerEntity.emoji ?? "",
                    color: (trackerEntity.color as? UIColor) ?? .systemBlue,
                    schedule: trackerEntity.schedule?.components(separatedBy: ",").compactMap { Int($0) } ?? [],
                    isHabit: trackerEntity.isHabit,
                    isPinned: trackerEntity.isPinned
                )
            }
            
            return TrackerCategory(title: categoryEntity.title ?? "Без категории", trackers: trackers)
        }
    }
}
