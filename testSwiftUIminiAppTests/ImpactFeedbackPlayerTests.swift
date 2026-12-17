//
//  ImpactFeedbackPlayerTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct ImpactFeedbackPlayerTests {

    @Test func startsWithStoredHapticsSetting() {
        let defaults = MockUserDefaults()
        defaults.hapticsEnabled = false

        let player = ImpactFeedbackPlayer(defaults: defaults)

        #expect(player.isHapticOn == false)
    }

    @Test func hapticsAreOnByDefault() {
        let player = ImpactFeedbackPlayer(defaults: MockUserDefaults())

        #expect(player.isHapticOn)
    }

    @Test func changingTheSettingIsPersisted() {
        let defaults = MockUserDefaults()
        let player = ImpactFeedbackPlayer(defaults: defaults)

        player.isHapticOn = false

        #expect(defaults.hapticsEnabled == false)
    }

    @Test func loadingTheStoredSettingDoesNotWriteItBack() {
        let defaults = MockUserDefaults()
        defaults.hapticsEnabled = false

        _ = ImpactFeedbackPlayer(defaults: defaults)

        #expect(defaults.hapticsEnabled == false)
    }
}
