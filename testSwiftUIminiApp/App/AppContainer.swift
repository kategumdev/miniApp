//
//  AppContainer.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 12/12/2026.
//

import Foundation

/// The composition root: the one place where the app's services are created and wired together.
///
/// It is owned by `AppDelegate` and handed down to the SwiftUI hierarchy from the `App`.
/// Services are exposed as protocols, except for two `ObservableObject`s that the UI observes directly
/// (`configurator` and `language`), so almost everything below the container depends on abstractions.
final class AppContainer {
    let defaults: UserDefaultsManaging
    let haptics: HapticsPlaying
    let alerts: AlertsPresenting
    let notifications: NotificationsManaging
    let subscription: SubscriptionManaging
    let network: NetworkMonitoring
    let remoteConfig: RemoteConfigProviding
    let firebase: FirebaseManaging
    let configurator: AppConfigurator
    let language: LanguageManager

    init() {
        // Services that don't depend on other services
        let defaults = UserDefaultsManager()
        let subscription = ApphudManager()
        let network = NetworkManager()
        let remoteConfig = RemoteConfigsManager()
        let language = LanguageManager()

        // Services that depend on other services, created in dependency order
        let haptics = ImpactFeedbackPlayer(defaults: defaults)
        let alerts = AlertsManager(haptics: haptics)
        let firebase = FirebaseManager(rmsManager: remoteConfig)
        let notifications = NotificationsManager(defaults: defaults, subscription: subscription)
        let configurator = AppConfigurator(apphudManager: subscription,
                                           firebaseManager: firebase,
                                           networkManager: network)

        self.defaults = defaults
        self.subscription = subscription
        self.network = network
        self.remoteConfig = remoteConfig
        self.language = language
        self.haptics = haptics
        self.alerts = alerts
        self.firebase = firebase
        self.notifications = notifications
        self.configurator = configurator
    }
}

/// Helpers used by `#Preview` blocks, which build view models the same way `ContentView` does.
/// Not wrapped in `#if DEBUG`: preview bodies are still type-checked in Release builds.
extension AppContainer {
    func previewRootViewModel() -> RootViewModel {
        RootViewModel(mainConfigurator: configurator, defaults: defaults, alerts: alerts)
    }

    func previewPaywallViewModel() -> PaywallViewModel {
        PaywallViewModel(apphudManager: subscription, firebaseManager: firebase, alerts: alerts)
    }
}
