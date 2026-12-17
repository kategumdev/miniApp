//
//  ContentView.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var rootVm: RootViewModel
    @StateObject private var paywallVm: PaywallViewModel
    @StateObject private var languageManager: LanguageManager
    private let container: AppContainer
    
    init(container: AppContainer) {
        self.container = container
        _rootVm = StateObject(wrappedValue: RootViewModel(
            mainConfigurator: container.configurator,
            defaults: container.defaults,
            alerts: container.alerts))
        _paywallVm = StateObject(wrappedValue: PaywallViewModel(
            apphudManager: container.subscription,
            firebaseManager: container.firebase,
            alerts: container.alerts))
        _languageManager = StateObject(wrappedValue: container.language)
    }
    
    var body: some View {
        // The only place the screen is measured. Everything below reads it via `@Environment(\.screenSize)`.
        GeometryReader { proxy in
            rootContent
                // Last on purpose: environment values only reach views *inside* the modifier, including the paywall cover.
                .environment(\.haptics, container.haptics)
                .environment(\.screenSize, screenSize(for: proxy))
        }
    }
    
    /// `GeometryReader` reports the size *inside* the safe area, so add the insets back to get the full screen.
    private func screenSize(for proxy: GeometryProxy) -> CGSize {
        let insets = proxy.safeAreaInsets
        return CGSize(width: proxy.size.width + insets.leading + insets.trailing,
                      height: proxy.size.height + insets.top + insets.bottom)
    }
    
    private var rootContent: some View {
        ZStack {
            switch rootVm.appState {
            case .loading:
                if rootVm.isInternetAvailable {
                    LaunchView()
                } else {
                    ConnectionErrorView()
                }
            case .onboarding:
                OnboardingView(defaults: container.defaults,
                               notifications: container.notifications,
                               onFinish: rootVm.goToHomeView)
            case .tabView:
                HomeView(rootVm: rootVm)
                    .environmentObject(paywallVm)
            }
        }
        .environmentObject(languageManager)
        .fullScreenCover(isPresented: $paywallVm.presentPaywall, onDismiss: { paywallVm.handlePaywallsAfterDismiss() }) {
            PaywallView(rootVm: rootVm, vm: paywallVm)
        }
        .onChange(of: rootVm.appState) { newState in
            guard newState == .tabView else { return }
            paywallVm.presentAutomaticPaywallIfNeeded()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ContentView(container: AppContainer())
}
