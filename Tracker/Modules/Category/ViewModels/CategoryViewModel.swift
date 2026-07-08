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
    var onCategorySelected: ((TrackerCategoryCoreData) -> Void)?
    
    private(set) var selectedCategory: TrackerCategoryCoreData?
    
    var categories: [TrackerCategoryCoreData] {
        store.categories
    }
    
    init(store: TrackerCategoryStore) {
        self.store = store
        self.store.delegate = self
    }
    
    func categoryStoreDidUpdate() {
        onCategoriesChanged?()
    }
    
    func selectCategory(at index: Int) {
        let category = categories[index]
        selectedCategory = category
        onCategorySelected?(category)
    }
    
    func createCategory(name: String) {
        _ = try? store.createCategory(title: name)
    }
    
    func deleteCategory(_ category: TrackerCategoryCoreData) {
        do {
            try store.deleteCategory(category)
        } catch {
            print("Ошибка при удалении категории: \(error)")
        }
    }
    
    func editCategory(_ category: TrackerCategoryCoreData, newTitle: String) {
        do {
            try store.updateCategory(category, with: newTitle)
        } catch {
            print("Ошибка при обновлении категории: \(error)")
        }
    }
}
