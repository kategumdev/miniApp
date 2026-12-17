//
//  PaywallKind.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

enum PaywallKind: String, Identifiable {
    case one
    
    var id: String { rawValue }
    
    var subscriptions: [StoreSubscription] {
        switch self {
        case .one: [.weekly]
        }
    }
    
    var defaultSubscription: StoreSubscription {
        switch self {
        case .one: .weekly
        }
    }
    
    var intID: Int {
        switch self {
        case .one: 1
        }
    }
}
