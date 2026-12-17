//
//  CrashlyticsManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

//import FirebaseCrashlytics

final class CrashlyticsManager {
    static func addLog(_ message: String) {
//        Crashlytics.crashlytics().log(message)
    }
    
    static func setValue(value: String, key: String) {
//        Crashlytics.crashlytics().setCustomValue(value, forKey: key)
    }
    
    static func sendLog(error: Error, userInfo: [String : Any]) {
//        Crashlytics.crashlytics().record(error: error, userInfo: userInfo)
    }
}

#warning("Uncomment once Firebase is fully integrated")
