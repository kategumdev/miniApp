//
//  StoredPublished.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import Combine

/// It maintains the current value and provides it to new subscribers upon subscription.
/// This makes it an ideal choice for scenarios where the initial state of the property is crucial
/// and should be immediately available to subscribers.

@propertyWrapper
struct StoredPublished<Value> {
    /// Immediately provides current value and notifies subscribers of changes
    typealias Notifier = CurrentValueSubject<Value, Never>
    
    private var notifier: Notifier
    var projectedValue: Notifier { notifier }
    
    /// All subscribers are notified when iit changes
    private var value: Value {
        didSet { notifier.send(value) }
    }
    
    var wrappedValue: Value {
        get { value }
        set { value = newValue }
    }
    
    /// - Parameter wrappedValue: Initial property value
    init(wrappedValue: Value) {
        value = wrappedValue
        notifier = CurrentValueSubject<Value, Never>(wrappedValue)
    }
}
