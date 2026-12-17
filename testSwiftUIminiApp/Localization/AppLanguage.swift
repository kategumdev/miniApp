//
//  AppLanguage.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

enum AppLanguage: String, CaseIterable {
    case english = "en"
     
    var name: String {
        switch self {
        case .english: S.english.localized
        }
    }
        
    static var defaultLanguage: AppLanguage {
        if #available(iOS 16.0, *) {
            let systemLanguage = Locale.current.language.languageCode?.identifier ?? "en"
            return AppLanguage(rawValue: systemLanguage) ?? .english
        } else {
            let systemLanguage = Locale.current.languageCode ?? "en"
            return AppLanguage(rawValue: systemLanguage) ?? .english
        }
    }
}
