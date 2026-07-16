//
//  AppColors.swift
//  Tracker
//
//  Created by Leo Gabuev on 15.07.2026.
//

import UIKit

enum AppColors {
    static let primaryBackground = UIColor.systemBackground
    static let secondaryBackground = UIColor.secondarySystemBackground
    
    static let primaryText = UIColor.label
    static let secondaryText = UIColor.secondaryLabel
    
    static let separator = UIColor.separator
    
    static let trackerCellContent = UIColor { traitCollection in
        return traitCollection.userInterfaceStyle == .dark ? .black : .white
    }
    
    static let trackerCellSubtext = UIColor { traitCollection in
        return traitCollection.userInterfaceStyle == .dark ? .white : .black
    }
}
