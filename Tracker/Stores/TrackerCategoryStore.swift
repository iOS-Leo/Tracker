//
//  TrackerCategoryStore.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.06.2026.
//

import UIKit
import CoreData

final class TrackerCategoryStore: NSObject {
    
    weak var delegate: TrackerCategoryStoreDelegate?
    
    private let context: NSManagedObjectContext
    private var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData>!
    
    var categories: [TrackerCategoryCoreData] {
        fetchedResultsController.fetchedObjects ?? []
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super .init()
        setupFetchedResultsController()
    }
    
    convenience override init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            print("Ошибка: Не удалось найти AppDelegate")
            self.init(context: NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType))
            return
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }
    
    deinit {
        fetchedResultsController.delegate = nil
        print("DEBUG: Store удален из памяти")
    }
    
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
            print("Category FRC Error: \(error)")
        }
    }
    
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

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        print("DEBUG: FRC прислал уведомление об изменении")
        delegate?.categoryStoreDidUpdate()
    }
}
