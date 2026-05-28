//
//  TrackerModel.swift
//  Tracker
//
//  Created by Leo Gabuev on 28.05.2026.
//

import UIKit

struct Tracker {
    let id: UUID
      let title: String
      let emoji: String
      let color: UIColor
      let schedule: [Int] 
      let isHabit: Bool
      
      init(id: UUID = UUID(), title: String, emoji: String, color: UIColor, schedule: [Int], isHabit: Bool) {
          self.id = id
          self.title = title
          self.emoji = emoji
          self.color = color
          self.schedule = schedule
          self.isHabit = isHabit
      }
}
