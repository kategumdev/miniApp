//
//  OnboardingViewModelTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct OnboardingViewModelTests {

    /// Counts how many times the view model reported that onboarding is finished.
    @MainActor
    final class FinishRecorder {
        private(set) var count = 0
        func record() { count += 1 }
    }

    private func makeViewModel(stepsCount: Int,
                               defaults: MockUserDefaults,
                               notifications: MockNotifications) -> (OnboardingViewModel, FinishRecorder) {
        let recorder = FinishRecorder()
        let vm = OnboardingViewModel(onbCase: 1,
                                     stepsCount: stepsCount,
                                     onFinish: { recorder.record() },
                                     defaults: defaults,
                                     notifications: notifications)
        return (vm, recorder)
    }

    @Test func startsOnFirstStep() {
        let (vm, _) = makeViewModel(stepsCount: 3, defaults: MockUserDefaults(), notifications: MockNotifications())

        #expect(vm.step == 1)
    }

    @Test func tapOnFirstStepAdvancesWithoutSideEffects() {
        let defaults = MockUserDefaults()
        let notifications = MockNotifications()
        let (vm, recorder) = makeViewModel(stepsCount: 3, defaults: defaults, notifications: notifications)

        vm.handleContinueBtnTap()

        #expect(vm.step == 2)
        #expect(notifications.requestAuthorizationCount == 0)
        #expect(defaults.didSeeOnboarding == false)
        #expect(recorder.count == 0)
    }

    @Test func secondStepRequestsNotificationPermissionThenAdvances() async {
        let defaults = MockUserDefaults()
        let notifications = MockNotifications()
        let (vm, recorder) = makeViewModel(stepsCount: 3, defaults: defaults, notifications: notifications)
        vm.handleContinueBtnTap() // step 1 -> 2

        vm.handleContinueBtnTap() // step 2 asks for permission, then -> 3
        let advanced = await waitUntil { vm.step == 3 }

        #expect(advanced)
        #expect(notifications.requestAuthorizationCount == 1)
        #expect(defaults.didSeeOnboarding == false)
        #expect(recorder.count == 0)
    }

    @Test func advancesEvenWhenPermissionIsDenied() async {
        let notifications = MockNotifications()
        notifications.grantsPermission = false
        let (vm, _) = makeViewModel(stepsCount: 3, defaults: MockUserDefaults(), notifications: notifications)
        vm.handleContinueBtnTap()

        vm.handleContinueBtnTap()
        let advanced = await waitUntil { vm.step == 3 }

        #expect(advanced)
    }

    @Test func lastStepMarksOnboardingSeenAndFinishes() {
        let defaults = MockUserDefaults()
        let notifications = MockNotifications()
        let (vm, recorder) = makeViewModel(stepsCount: 1, defaults: defaults, notifications: notifications)

        vm.handleContinueBtnTap()

        #expect(defaults.didSeeOnboarding)
        #expect(recorder.count == 1)
        #expect(notifications.requestAuthorizationCount == 0)
    }

    @Test func fullFlowFinishesExactlyOnce() async {
        let defaults = MockUserDefaults()
        let (vm, recorder) = makeViewModel(stepsCount: 3, defaults: defaults, notifications: MockNotifications())

        vm.handleContinueBtnTap()
        vm.handleContinueBtnTap()
        _ = await waitUntil { vm.step == 3 }
        vm.handleContinueBtnTap()

        #expect(defaults.didSeeOnboarding)
        #expect(recorder.count == 1)
    }
}
