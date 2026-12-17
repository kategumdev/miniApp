//
//  RootViewModel.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI
import Combine

final class RootViewModel: ObservableObject {
    @Published private(set) var appState = AppState.loading
    @Published private(set) var isConfigurationCompleted = false
    @Published private(set) var isInternetAvailable = true
    @Published var showNetworkErrorView = false
    @Published var presentAppUpdatePopup = true
    @Published var showRateUsPopup = false
    @Published var showCopiedToast = false
    let mainConfigurator: AppConfigurator
    private let defaults: UserDefaultsManaging
    private let alerts: AlertsPresenting
    private var cancellables = Set<AnyCancellable>()

    init(mainConfigurator: AppConfigurator,
         defaults: UserDefaultsManaging,
         alerts: AlertsPresenting) {
        self.mainConfigurator = mainConfigurator
        self.defaults = defaults
        self.alerts = alerts
        bind()
    }
    
    @MainActor
    func configureApp() {
        mainConfigurator.configureApp()
    }
    
    func goToHomeView() {
        appState = .tabView
    }

    // MARK: - Helper methods
    private func leaveLaunchScreen() {
        switch appState {
        case .loading:
            if !defaults.didSeeOnboarding {
                appState = .onboarding
            } else {
                goToHomeView()
            }
        case .onboarding:
            goToHomeView()
        case .tabView:
            break
        }
    }
    
    private func bind() {
        $isConfigurationCompleted
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newValue in
                guard newValue else { return }
                self?.leaveLaunchScreen()
            }.store(in: &cancellables)

        mainConfigurator.$configurationStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                switch status {
                case .start, .configuring: break
                case .success:
                    self?.isConfigurationCompleted = true
                case .error(let alertData):
                    self?.alerts.present(alertData, primaryAction: {
                        Task {
                            self?.configureApp()
                        }
                    })
                }
            }.store(in: &cancellables)
        
        mainConfigurator.networkManager.isConnectedPublisher
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .removeDuplicates()
            .sink { [weak self] newValue in
                self?.isInternetAvailable = newValue
                self?.showNetworkErrorView = !newValue
            }
            .store(in: &cancellables)
    }
}
