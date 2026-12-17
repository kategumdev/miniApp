//
//  AppDelegate.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import UIKit
//import ApphudSDK
//import FirebaseCore
//import FirebaseCrashlytics

//class AppDelegate: NSObject, UIApplicationDelegate, ApphudDelegate {
class AppDelegate: NSObject, UIApplicationDelegate {
    /// SwiftUI creates the delegate itself, so it owns the container and the `App` reads it from here.
    let container = AppContainer()
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        container.defaults.launchNumber += 1
        if container.defaults.launchNumber == 1 {
            container.defaults.dateFirstLaunch = Date()
        }
//        FirebaseApp.configure()
//
//        Apphud.start(apiKey: Constants.apphudApiKey) { userInfo in
//            let userID = userInfo.userId
//            Crashlytics.crashlytics().setUserID(userID)
//            Apphud.setDelegate(self)
//            container.configurator.configureApp()
//        }
        
        container.configurator.configureApp()
        container.language.currentLanguage = container.language.currentLanguage
        return true
    }
}

#warning("Uncomment once Firebase and Apphud are fully integrated. Remove 'container.configurator.configureApp()' call outside the Apphud.start block)")
