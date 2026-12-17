//
//  LanguageManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import SwiftUI
import Combine

final class LanguageManager: ObservableObject {
    @AppStorage("selectedLanguage") private var storedLanguage: String = AppLanguage.defaultLanguage.rawValue
    @Published var languageChanged = false

    var currentLanguage: AppLanguage {
        get {
            return AppLanguage(rawValue: storedLanguage) ?? .english
        }
        set {
            LM.log(.info, data: "Setting language: \(newValue.rawValue)")
            storedLanguage = newValue.rawValue
            Bundle.updateLocalization(for: newValue)
            languageChanged.toggle()
        }
    }
}

private var customBundle: Bundle = .main

extension Bundle {
    static var localized: Bundle {
        return customBundle
    }

    static func updateLocalization(for language: AppLanguage) {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            LM.log(.info, data: ".lproj for \(language.rawValue) not found, using `main`")
            customBundle = .main
            return
        }
        LM.log(.info, data: "Loaded Bundle: \(bundle.bundlePath)")
        customBundle = bundle
    }
}
