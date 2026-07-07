//
//  CategorySelectionViewModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 07.07.2026.
//

import Foundation

final class CategorySelectionViewModel {
    
    private(set) var selectedCategory: TrackerCategoryCoreData?
    
    var onCategoryChanged: (() -> Void)?
    
    func select(_ category: TrackerCategoryCoreData) {
        selectedCategory = category
        onCategoryChanged?() 
    }
    
    var categoryName: String {
        selectedCategory?.title ?? ""
    }
    
    var isSelected: Bool {
        selectedCategory != nil
    }
}
