//
//  testSwiftUIminiAppApp.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI
import AppTrackingTransparency

@main
struct testSwiftUIminiAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
             ContentView(container: delegate.container)
                .task { await requestTrackingAuthorization() }
        }
    }
    
    private func requestTrackingAuthorization() async {
        let current = ATTrackingManager.trackingAuthorizationStatus
        guard current == .notDetermined else {
            delegate.container.defaults.trackingAuthStatus = current == .authorized
            return
        }
        // The system silently ignores the request if the app isn't active yet
        if UIApplication.shared.applicationState != .active {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) { break }
        }
        let status = await ATTrackingManager.requestTrackingAuthorization()
        delegate.container.defaults.trackingAuthStatus = status == .authorized
    }
}
