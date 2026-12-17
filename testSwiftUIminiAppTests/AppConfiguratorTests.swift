//
//  AppConfiguratorTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct AppConfiguratorTests {

    @Test func startsNetworkMonitoringOnInit() {
        let env = TestEnvironment()

        #expect(env.network.startMonitoringCount == 1)
        #expect(env.configurator.configurationStatus.isSuccess == false)
    }

    @Test func succeedsWhenServicesConfigureAndNetworkIsAvailable() async {
        let env = TestEnvironment(isConnected: true)

        env.configurator.configureApp()
        let reachedSuccess = await waitUntil { env.configurator.configurationStatus.isSuccess }

        #expect(reachedSuccess)
        #expect(env.subscription.configureCount == 1)
        #expect(env.firebase.configureCount == 1)
    }

    @Test func reportsNetworkErrorWhenOffline() async {
        let env = TestEnvironment(isConnected: false)

        env.configurator.configureApp()
        let reachedError = await waitUntil { env.configurator.configurationStatus.errorAlert != nil }

        #expect(reachedError)
        #expect(env.configurator.configurationStatus.errorAlert?.message == AM.networkError().message)
    }

    @Test func reportsNetworkErrorWhenConnectivityIsStillUnknown() async {
        let env = TestEnvironment(isConnected: nil)

        env.configurator.configureApp()
        let reachedError = await waitUntil { env.configurator.configurationStatus.errorAlert != nil }

        #expect(reachedError)
        #expect(env.configurator.configurationStatus.errorAlert?.message == AM.networkError().message)
    }

    @Test func reportsConfigurationErrorWhenSubscriptionServiceThrows() async {
        let env = TestEnvironment(isConnected: true)
        env.subscription.configureError = MockServiceError()

        env.configurator.configureApp()
        let reachedError = await waitUntil { env.configurator.configurationStatus.errorAlert != nil }

        #expect(reachedError)
        #expect(env.configurator.configurationStatus.errorAlert?.message == AM.mainConfigurationError().message)
        #expect(env.configurator.configurationStatus.isSuccess == false)
    }
}
