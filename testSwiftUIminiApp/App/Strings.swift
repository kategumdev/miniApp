//
//  Strings.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation

typealias S = Strings

enum Strings: String, CaseIterable {
    static func getStringFor(caseName: String) -> String {
        if let stringsCase = Strings(rawValue: caseName) {
            return stringsCase.localized
        } else {
            return "Unknown string"
        }
    }
    
    var localized: String {
        NSLocalizedString(self.rawValue, tableName: "Localizable", bundle: Bundle.localized, comment: "")
            .replacingOccurrences(of: "\\n", with: "\n")
    }
    
    case ok
    case noConnection
    case update
    case next
    case restore
    
    case privacyPolicy
    case termsOfUse
    
    case pro
    case getPro
    
    case getInspired
    case inspirationPlaceholder
        
    case english
    
    case smthWrong
    case tryAgain
    case networkError
    case purchaseSuccess
    
    case paywallTitle
    case weekly
    case yearly
    case tryForFree
    case continueBtn
    
    case day
    case week
    case month
    case year
    case lifetime
    
    case purchaseFailed
    case restoreSuccess
    case restoreNoSubscription
    case restoreInactiveSubscription
    
    case wednesdayNotification
    case fridayNotification
    case sundayNotification
}
