//
//  TrackerRecord.swift
//  Tracker
//
//  Created by Leo Gabuev on 28.05.2026.
//

import Foundation

struct TrackerRecord {
    let trackerId: UUID
    let date: Date
    
    init(trackerId: UUID, date: Date) {
        self.trackerId = trackerId
        self.date = date
    }
}
