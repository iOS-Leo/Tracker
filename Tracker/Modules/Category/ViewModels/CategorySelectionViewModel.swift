//
//  CategorySelectionViewModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 07.07.2026.
//

import Foundation

final class CategorySelectionViewModel {
    
    private(set) var selectedCategory: TrackerCategory?
    
    var onCategoryChanged: (() -> Void)?
    
    func select(_ category: TrackerCategory) {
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
