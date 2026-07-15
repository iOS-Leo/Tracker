//
//  TrackerTests.swift
//  TrackerTests
//
//  Created by Leo Gabuev on 14.07.2026.
//

import XCTest
import SnapshotTesting
@testable import Tracker

final class TrackerScreenSnapshotTests: XCTestCase {
    
    func testMainScreenLightMode() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        window.overrideUserInterfaceStyle = .light
        
        let service = TrackerServiceMock()
        let vc = TrackerView(service: service)
        
        window.rootViewController = vc
        window.makeKeyAndVisible()
        vc.loadViewIfNeeded()
        
        assertSnapshot(of: vc, as: .image(traits: .init(userInterfaceStyle: .light)))
    }
    
    func testMainScreenDarkMode() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        window.overrideUserInterfaceStyle = .dark
        
        let service = TrackerServiceMock()
        let vc = TrackerView(service: service)
        
        window.rootViewController = vc
        window.makeKeyAndVisible()
        vc.loadViewIfNeeded()
        
        assertSnapshot(of: vc, as: .image(traits: .init(userInterfaceStyle: .dark)))
    }
}
