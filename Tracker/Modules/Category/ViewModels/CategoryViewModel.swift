//
//  CategoryViewModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.07.2026.
//

import Foundation
import Logging

final class CategoryViewModel: TrackerCategoryStoreDelegate {
    
    private let store: TrackerCategoryStore
    private let service: TrackerService
    
    var onCategoriesChanged: (() -> Void)?
    
    var categories: [TrackerCategory] {
        store.loadCategories()
    }
    
    init(store: TrackerCategoryStore, service: TrackerService) {
        self.store = store
        self.service = service
        self.store.delegate = self
    }
    
    func deleteCategory(at index: Int) {
        service.deleteCategory(at: index)
    }
    
    func createCategory(name: String) {
        _ = try? store.createCategory(title: name)
    }
    
    func editCategory(_ category: TrackerCategory, newTitle: String) {
        if let coreDataCategory = store.categories.first(where: { $0.title == category.title }) {
            do {
                try store.updateCategory(coreDataCategory, with: newTitle)
            } catch {
                AppLogger.logger.error("Ошибка при обновлении категории: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - TrackerCategoryStoreDelegate
    
    func categoryStoreDidUpdate() {
        onCategoriesChanged?()
    }
}
