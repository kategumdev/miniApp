//
//  PaywallViewModelTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct PaywallViewModelTests {

    private func makeViewModel(env: TestEnvironment) -> PaywallViewModel {
        PaywallViewModel(apphudManager: env.subscription,
                         firebaseManager: env.firebase,
                         alerts: env.alerts)
    }

    // MARK: - Subscription state

    @Test func startsUnsubscribedWithoutPresentingPaywall() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)

        await settle()

        #expect(vm.isSubscribed == false)
        #expect(vm.presentPaywall == false)
    }

    @Test func mirrorsSubscriptionState() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)

        env.subscription.isSubscribed = true
        let subscribed = await waitUntil { vm.isSubscribed }

        #expect(subscribed)
    }

    @Test func purchaseClosesThePaywall() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)
        vm.presentPaywall = true

        env.subscription.isSubscribed = true
        let closed = await waitUntil { !vm.presentPaywall }

        #expect(closed)
    }

    // MARK: - Automatic paywall

    @Test func automaticPaywallIsPresentedForUnsubscribedUser() {
        let vm = makeViewModel(env: TestEnvironment())

        vm.presentAutomaticPaywallIfNeeded()

        #expect(vm.presentPaywall)
        #expect(vm.didPresentAutomaticPaywall)
    }

    @Test func automaticPaywallIsOnlyPresentedOnce() {
        let vm = makeViewModel(env: TestEnvironment())
        vm.presentAutomaticPaywallIfNeeded()
        vm.presentPaywall = false // user dismissed it

        vm.presentAutomaticPaywallIfNeeded()

        #expect(vm.presentPaywall == false)
    }

    @Test func automaticPaywallIsSkippedForSubscribedUser() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)
        env.subscription.isSubscribed = true
        _ = await waitUntil { vm.isSubscribed }

        vm.presentAutomaticPaywallIfNeeded()

        #expect(vm.presentPaywall == false)
        #expect(vm.didPresentAutomaticPaywall == false)
    }

    @Test func paywallReappearsWhenSubscriptionIsLostAfterAutomaticPresentation() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)
        env.subscription.isSubscribed = true
        _ = await waitUntil { vm.isSubscribed }
        vm.didPresentAutomaticPaywall = true

        env.subscription.isSubscribed = false
        let presented = await waitUntil { vm.presentPaywall }

        #expect(presented)
    }

    // MARK: - After dismiss

    @Test func dismissingPaywallAfterPurchaseShowsSuccessAlert() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)
        env.subscription.isSubscribed = true
        _ = await waitUntil { vm.isSubscribed }

        vm.handlePaywallsAfterDismiss()

        #expect(env.alerts.presented.count == 1)
        #expect(env.alerts.lastAlert?.message == AM.purchaseSuccess().message)
    }

    @Test func dismissingPaywallWithoutPurchaseShowsNoAlert() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)
        await settle()

        vm.handlePaywallsAfterDismiss()

        #expect(env.alerts.presented.isEmpty)
    }

    // MARK: - Remote config

    @Test func usesDefaultPaywallWhenRemoteConfigIsEmpty() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)

        await settle()

        #expect(vm.paywallType == C.defaultPaywall)
    }

    @Test func usesPaywallFromRemoteConfig() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)

        env.firebase.remoteConfig.paywall = PaywallKind.one.rawValue
        let updated = await waitUntil { vm.remoteConfigPaywallType == .one }

        #expect(updated)
        #expect(vm.paywallType == .one)
    }

    @Test func fallsBackToDefaultPaywallForUnknownRemoteValue() async {
        let env = TestEnvironment()
        let vm = makeViewModel(env: env)

        env.firebase.remoteConfig.paywall = "does-not-exist"
        await settle()

        #expect(vm.paywallType == C.defaultPaywall)
    }
}
