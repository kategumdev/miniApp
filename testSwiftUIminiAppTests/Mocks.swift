//
//  Mocks.swift
//  testSwiftUIminiAppTests
//
//  Test doubles for the service protocols declared in the app's Managers folder.
//

import Combine
import Foundation
import StoreKit
@testable import testSwiftUIminiApp

// MARK: - User defaults

/// In-memory replacement for `UserDefaultsManager`. Never touches the real `UserDefaults`.
@MainActor
final class MockUserDefaults: UserDefaultsManaging {
    var didSeeOnboarding = false
    var hapticsEnabled = true
    var notificationsEnabled = false
    var trackingAuthStatus = false
    var launchNumber = 0
    var dateFirstLaunch = Date()
}

// MARK: - Notifications

/// Records permission requests instead of showing the system dialog.
@MainActor
final class MockNotifications: NotificationsManaging {
    private(set) var requestAuthorizationCount = 0
    private(set) var scheduleCount = 0
    private(set) var removeAllCount = 0
    var grantsPermission = true

    func requestAuthorization() async -> Bool {
        requestAuthorizationCount += 1
        return grantsPermission
    }

    func scheduleNotifications() { scheduleCount += 1 }
    func removeAllNotifications() { removeAllCount += 1 }
}

// MARK: - Alerts

/// Records alerts instead of putting a window on screen.
@MainActor
final class MockAlerts: AlertsPresenting {
    private(set) var presented: [AlertData] = []
    private var primaryActions: [() -> ()] = []

    var lastAlert: AlertData? { presented.last }

    func present(_ alert: AlertData, primaryAction: @escaping () -> (), secondaryAction: @escaping () -> ()) {
        presented.append(alert)
        primaryActions.append(primaryAction)
    }

    /// Simulates the user tapping the primary button of the most recent alert.
    func tapPrimaryOnLastAlert() {
        primaryActions.last?()
    }
}

// MARK: - Network

@MainActor
final class MockNetwork: NetworkMonitoring {
    private let subject: CurrentValueSubject<Bool?, Never>
    private(set) var startMonitoringCount = 0

    init(isConnected: Bool? = true) {
        subject = CurrentValueSubject(isConnected)
    }

    var isConnected: Bool? {
        get { subject.value }
        set { subject.send(newValue) }
    }

    var isConnectedPublisher: AnyPublisher<Bool?, Never> { subject.eraseToAnyPublisher() }

    func startConnectionMonitoring() { startMonitoringCount += 1 }
}

// MARK: - Subscription

struct MockServiceError: Error {}

@MainActor
final class MockSubscription: SubscriptionManaging {
    private let subscribedSubject = CurrentValueSubject<Bool, Never>(false)
    private let productsSubject = CurrentValueSubject<[SKProduct]?, Never>(nil)
    private(set) var configureCount = 0
    /// When set, `configure()` throws it.
    var configureError: Error?

    var isSubscribed: Bool {
        get { subscribedSubject.value }
        set { subscribedSubject.send(newValue) }
    }

    var isSubscribedPublisher: AnyPublisher<Bool, Never> { subscribedSubject.eraseToAnyPublisher() }
    var storeKitProductsPublisher: AnyPublisher<[SKProduct]?, Never> { productsSubject.eraseToAnyPublisher() }

    func configure() async throws {
        configureCount += 1
        if let configureError { throw configureError }
    }

    func purchaseProduct(_ selectedProduct: StoreProduct, paywallType: PaywallKind) async throws {}
    func restoreSubscription() async throws {}
}

// MARK: - Remote config / Firebase

@MainActor
final class MockRemoteConfig: RemoteConfigProviding {
    private let paywallSubject = CurrentValueSubject<String, Never>("")
    var showUpgradeAppPopup = false
    private(set) var checkParametersCount = 0

    var paywall: String {
        get { paywallSubject.value }
        set { paywallSubject.send(newValue) }
    }

    var paywallPublisher: AnyPublisher<String, Never> { paywallSubject.eraseToAnyPublisher() }

    func checkParameters() async { checkParametersCount += 1 }
}

@MainActor
final class MockFirebase: FirebaseManaging {
    let remoteConfig: MockRemoteConfig
    private(set) var configureCount = 0

    init(remoteConfig: MockRemoteConfig? = nil) {
        self.remoteConfig = remoteConfig ?? MockRemoteConfig()
    }

    var rmsManager: RemoteConfigProviding { remoteConfig }

    func configure() async { configureCount += 1 }
}
