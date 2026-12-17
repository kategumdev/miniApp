//
//  HomeViewModelTests.swift
//  testSwiftUIminiAppTests
//

import Testing
@testable import testSwiftUIminiApp

@MainActor
struct HomeViewModelTests {

    @Test func hasNoQuoteInitially() {
        #expect(HomeViewModel().currentQuote == nil)
    }

    @Test func showNextQuoteSetsAQuote() {
        let vm = HomeViewModel()

        vm.showNextQuote()

        #expect(vm.currentQuote != nil)
    }

    @Test func neverShowsTheSameQuoteTwiceInARow() {
        let vm = HomeViewModel()
        vm.showNextQuote()

        for _ in 0..<50 {
            let previous = vm.currentQuote
            vm.showNextQuote()
            #expect(vm.currentQuote != previous)
        }
    }
}
