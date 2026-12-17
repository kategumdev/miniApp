//
//  RootViewModelTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct RootViewModelTests {

    @Test func startsInLoadingState() {
        let env = TestEnvironment()
        let root = env.makeRootViewModel()

        #expect(root.appState == .loading)
        #expect(root.isConfigurationCompleted == false)
    }

    @Test func firstLaunchRoutesToOnboardingAfterConfiguration() async {
        let env = TestEnvironment(isConnected: true)
        env.defaults.didSeeOnboarding = false
        let root = env.makeRootViewModel()

        root.configureApp()
        let routed = await waitUntil { root.appState == .onboarding }

        #expect(routed)
        #expect(root.isConfigurationCompleted)
    }

    @Test func returningUserRoutesStraightToHome() async {
        let env = TestEnvironment(isConnected: true)
        env.defaults.didSeeOnboarding = true
        let root = env.makeRootViewModel()

        root.configureApp()
        let routed = await waitUntil { root.appState == .tabView }

        #expect(routed)
    }

    @Test func staysOnLaunchScreenWhileConfigurationHasNotFinished() async {
        let env = TestEnvironment(isConnected: true)
        let root = env.makeRootViewModel()

        await settle()

        #expect(root.appState == .loading)
    }

    @Test func goToHomeViewShowsHome() {
        let root = TestEnvironment().makeRootViewModel()

        root.goToHomeView()

        #expect(root.appState == .tabView)
    }

    @Test func offlineConfigurationShowsNetworkAlertAndStaysOnLaunchScreen() async {
        let env = TestEnvironment(isConnected: false)
        let root = env.makeRootViewModel()

        root.configureApp()
        let alertShown = await waitUntil { env.alerts.lastAlert != nil }

        #expect(alertShown)
        #expect(env.alerts.lastAlert?.message == AM.networkError().message)
        #expect(root.appState == .loading)
    }

    @Test func configurationFailureShowsGenericErrorAlert() async {
        let env = TestEnvironment(isConnected: true)
        env.subscription.configureError = MockServiceError()
        let root = env.makeRootViewModel()

        root.configureApp()
        let alertShown = await waitUntil { env.alerts.lastAlert != nil }

        #expect(alertShown)
        #expect(env.alerts.lastAlert?.message == AM.mainConfigurationError().message)
    }

    @Test func retryButtonOnErrorAlertReconfiguresTheApp() async {
        let env = TestEnvironment(isConnected: true)
        env.defaults.didSeeOnboarding = true
        env.subscription.configureError = MockServiceError()
        let root = env.makeRootViewModel()
        root.configureApp()
        _ = await waitUntil { env.alerts.lastAlert != nil }

        env.subscription.configureError = nil // the problem is fixed
        env.alerts.tapPrimaryOnLastAlert()     // user taps "Try again"
        let recovered = await waitUntil { root.appState == .tabView }

        #expect(recovered)
        #expect(env.subscription.configureCount == 2)
    }

    @Test func losingConnectionShowsNetworkErrorView() async {
        let env = TestEnvironment(isConnected: true)
        let root = env.makeRootViewModel()

        env.network.isConnected = false
        let shown = await waitUntil { root.showNetworkErrorView }

        #expect(shown)
        #expect(root.isInternetAvailable == false)
    }

    @Test func restoringConnectionHidesNetworkErrorView() async {
        let env = TestEnvironment(isConnected: false)
        let root = env.makeRootViewModel()
        _ = await waitUntil { root.showNetworkErrorView }

        env.network.isConnected = true
        let hidden = await waitUntil { !root.showNetworkErrorView }

        #expect(hidden)
        #expect(root.isInternetAvailable)
    }

    @Test func unknownConnectivityDoesNotShowNetworkErrorView() async {
        let env = TestEnvironment(isConnected: nil)
        let root = env.makeRootViewModel()

        await settle()

        #expect(root.showNetworkErrorView == false)
        #expect(root.isInternetAvailable)
    }
}
