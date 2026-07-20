//
//  AnalyticsService.swift
//  Tracker
//
//  Created by Leo Gabuev on 20.07.2026.
//

import Foundation
import AppMetricaCore
import Logging 

final class AnalyticsService {
    static let shared = AnalyticsService()
    
    private init() {}
    
    func logClick(screen: String = "Main", item: String) {
        let eventName = "click"
        let parameters: [AnyHashable: Any] = [
            "event": eventName,
            "screen": screen,
            "item": item
        ]
        report(eventName: eventName, parameters: parameters)
    }
    
    func logOpenClose(event: String, screen: String = "Main") {
        let parameters: [AnyHashable: Any] = [
            "event": event,
            "screen": screen
        ]
        report(eventName: event, parameters: parameters)
    }
    
    private func report(eventName: String, parameters: [AnyHashable: Any]) {
        AppMetrica.reportEvent(name: eventName, parameters: parameters, onFailure: { error in
            AppLogger.logger.error("AppMetrica Error: \(error.localizedDescription)")
        })
        
        AppLogger.logger.info("[Analytics] Отправлено событие -> \(parameters)")
    }
}
