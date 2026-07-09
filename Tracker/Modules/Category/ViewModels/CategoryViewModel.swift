//
//  CategoryViewModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.07.2026.
//

import Foundation

final class CategoryViewModel: TrackerCategoryStoreDelegate {
    
    private let store: TrackerCategoryStore
    
    var onCategoriesChanged: (() -> Void)?
    
    var categories: [TrackerCategory] {
            store.loadCategories()
        }
    
    init(store: TrackerCategoryStore) {
        self.store = store
        self.store.delegate = self
    }
    
    func categoryStoreDidUpdate() {
        onCategoriesChanged?()
    }
    
    func createCategory(name: String) {
        _ = try? store.createCategory(title: name)
    }
    
    func deleteCategory(_ category: TrackerCategory) {
            if let coreDataCategory = store.categories.first(where: { $0.title == category.title }) {
                do {
                    try store.deleteCategory(coreDataCategory)
                } catch {
                    print("Ошибка при удалении категории: \(error)")
                }
            }
        }
    
    func editCategory(_ category: TrackerCategory, newTitle: String) {
            if let coreDataCategory = store.categories.first(where: { $0.title == category.title }) {
                do {
                    try store.updateCategory(coreDataCategory, with: newTitle)
                } catch {
                    print("Ошибка при обновлении категории: \(error)")
                }
            }
        }
}
