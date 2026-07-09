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
    //var onCategorySelected: ((TrackerCategoryCoreData) -> Void)?
    
//    private(set) var selectedCategory: TrackerCategoryCoreData?
    
    var categories: [TrackerCategory] {
            store.loadCategories()  // ✅ Используем метод который возвращает модели
        }
    
    init(store: TrackerCategoryStore) {
        self.store = store
        self.store.delegate = self
    }
    
    func categoryStoreDidUpdate() {
        onCategoriesChanged?()
    }
    
//    func selectCategory(at index: Int) {
//        let category = categories[index]
//        selectedCategory = category
//        onCategorySelected?(category)
//    }
    
    func createCategory(name: String) {
        _ = try? store.createCategory(title: name)
    }
    
    func deleteCategory(_ category: TrackerCategory) {
            // Нужно найти CoreData сущность по ID и удалить
            if let coreDataCategory = store.categories.first(where: { $0.title == category.title }) {
                do {
                    try store.deleteCategory(coreDataCategory)
                } catch {
                    print("Ошибка при удалении категории: \(error)")
                }
            }
        }
    
    func editCategory(_ category: TrackerCategory, newTitle: String) {
            // Нужно найти CoreData сущность по ID и обновить
            if let coreDataCategory = store.categories.first(where: { $0.title == category.title }) {
                do {
                    try store.updateCategory(coreDataCategory, with: newTitle)
                } catch {
                    print("Ошибка при обновлении категории: \(error)")
                }
            }
        }
}
