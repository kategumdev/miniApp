//
//  AppContainerTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct AppContainerTests {

    @Test func eachContainerCreatesItsOwnServices() {
        let first = AppContainer()
        let second = AppContainer()

        // No hidden global state: nothing is shared between two containers.
        #expect(first.defaults !== second.defaults)
        #expect(first.subscription !== second.subscription)
        #expect(first.firebase !== second.firebase)
        #expect(first.remoteConfig !== second.remoteConfig)
        #expect(first.configurator !== second.configurator)
        #expect(first.language !== second.language)
    }

    @Test func configuratorUsesTheContainersServices() {
        let container = AppContainer()

        #expect(container.configurator.apphudManager === container.subscription)
        #expect(container.configurator.firebaseManager === container.firebase)
    }

    @Test func firebaseUsesTheContainersRemoteConfig() {
        let container = AppContainer()

        #expect(container.firebase.rmsManager === container.remoteConfig)
    }
}
