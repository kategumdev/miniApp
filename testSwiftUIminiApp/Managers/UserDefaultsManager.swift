//
//  UserDefaultsManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import Combine

/// Abstraction over persisted user settings, so ViewModels can be tested with an in-memory fake.
protocol UserDefaultsManaging: AnyObject {
    var didSeeOnboarding: Bool { get set }
    var hapticsEnabled: Bool { get set }
    var notificationsEnabled: Bool { get set }
    var trackingAuthStatus: Bool { get set }
    var launchNumber: Int { get set }
    var dateFirstLaunch: Date { get set }
}

class UserDefaultsManager: ObservableObject, UserDefaultsManaging {
    init() {}
    
    let objectWillChange = PassthroughSubject<Void, Never>()
        
    @UserDefaultsWrapper(key: "didSeeOnboarding", defaultValue: false)
    var didSeeOnboarding: Bool {
        willSet {
            objectWillChange.send()
        }
    }
    
    @UserDefaultsWrapper(key: "hapticsEnabled", defaultValue: true)
    var hapticsEnabled: Bool {
        willSet {
            objectWillChange.send()
        }
    }
    
    @UserDefaultsWrapper(key: "notificationsEnabled", defaultValue: false)
    var notificationsEnabled: Bool {
        willSet {
            objectWillChange.send()
        }
    }    
        
    @UserDefaultsWrapper(key: "trackingAuthStatus", defaultValue: false)
    var trackingAuthStatus: Bool {
        willSet {
            objectWillChange.send()
        }
    }
    
    @UserDefaultsWrapper(key: "launchNumber", defaultValue: 0)
    var launchNumber: Int {
        willSet {
            objectWillChange.send()
        }
    }
    
    @UserDefaultsWrapper(key: "dateFirstLaunch", defaultValue: Date())
    var dateFirstLaunch: Date {
        willSet {
            objectWillChange.send()
        }
    }
}
