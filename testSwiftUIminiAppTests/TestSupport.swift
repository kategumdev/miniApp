//
//  TestSupport.swift
//  testSwiftUIminiAppTests
//
//  Shared helpers for building the object graph and waiting on async Combine pipelines.
//

import Foundation
@testable import testSwiftUIminiApp

/// Polls `condition` until it is true or `timeout` passes. Returns whether the condition was met.
/// The ViewModels hop through `DispatchQueue.main` and `Task`, so state changes are not instantaneous.
@MainActor
func waitUntil(timeout: Duration = .seconds(2), _ condition: @MainActor () -> Bool) async -> Bool {
    let deadline = ContinuousClock.now + timeout
    while !condition() {
        if ContinuousClock.now >= deadline { return false }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return true
}

/// Gives pending main-queue work time to run. Use it before asserting that something did NOT happen.
@MainActor
func settle() async {
    try? await Task.sleep(for: .milliseconds(100))
}

/// A full set of fakes plus the real objects wired to them.
@MainActor
struct TestEnvironment {
    let defaults = MockUserDefaults()
    let notifications = MockNotifications()
    let alerts = MockAlerts()
    let network: MockNetwork
    let subscription = MockSubscription()
    let firebase = MockFirebase()
    let configurator: AppConfigurator

    init(isConnected: Bool? = true) {
        network = MockNetwork(isConnected: isConnected)
        configurator = AppConfigurator(apphudManager: subscription,
                                       firebaseManager: firebase,
                                       networkManager: network)
    }

    /// A `RootViewModel` wired to the fakes.
    func makeRootViewModel() -> RootViewModel {
        RootViewModel(mainConfigurator: configurator,
                      defaults: defaults,
                      alerts: alerts)
    }
}

extension AppConfigurator.ConfigurationStatus {
    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }

    var isConfiguring: Bool {
        if case .configuring = self { return true }
        return false
    }

    var errorAlert: AlertData? {
        if case .error(let alert) = self { return alert }
        return nil
    }
}
