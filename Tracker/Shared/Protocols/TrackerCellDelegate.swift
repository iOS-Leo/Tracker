//
//  TrackerCellDelegate.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.06.2026.
//

import Foundation

protocol TrackerCellDelegate: AnyObject {
    func didTapCheckButton(cell: TrackerCell)
}
