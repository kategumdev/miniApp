//
//  UserDefaultsWrapper.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation

@propertyWrapper
struct UserDefaultsWrapper <T> {
    let key: String
    let defaultValue: T
    
    init(key: String, defaultValue: T) {
        self.key = key
        self.defaultValue = defaultValue
    }
    
    var wrappedValue: T {
        get {
            UserDefaults.standard.object(forKey: key) as? T ?? defaultValue
        }
        set {
            if let value = newValue as Any? {
                if case Optional<Any>.none = value {
                    UserDefaults.standard.removeObject(forKey: key)
                } else {
                    UserDefaults.standard.set(value, forKey: key)
                }
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
}
