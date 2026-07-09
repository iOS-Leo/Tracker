//
//  ScheduleViewControllerDelegate.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.06.2026.
//

import Foundation

protocol ScheduleViewControllerDelegate: AnyObject {
    func didUpdateSchedule(selectedDays: [Int])
}
