//
//  AppConfigurator.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import Combine

final class AppConfigurator: ObservableObject {
    @StoredPublished private(set) var configurationStatus: ConfigurationStatus = .start
    let apphudManager: SubscriptionManaging
    let firebaseManager: FirebaseManaging
    let networkManager: NetworkMonitoring
    private var configurationTask: Task<Void, Never>?
    
    enum ConfigurationStatus {
        case start
        case configuring
        case success
        case error(AlertData)
    }
    
    init(apphudManager: SubscriptionManaging,
         firebaseManager: FirebaseManaging,
         networkManager: NetworkMonitoring) {
        self.apphudManager = apphudManager
        self.firebaseManager = firebaseManager
        self.networkManager = networkManager
        networkManager.startConnectionMonitoring()
    }

    func configureApp() {
        configurationStatus = .configuring
        configurationTask?.cancel()
        
        configurationTask = Task { [weak self] in
            do {
                try await withThrowingTaskGroup(of: Void.self) { group in
                    group.addTask { [weak self] in
                        try await self?.apphudManager.configure()
                    }
                    
                    group.addTask { [weak self] in
                        await self?.firebaseManager.configure()
                    }
                    
                    try await group.waitForAll()
                }
                Task { @MainActor [weak self] in
                    if let isConnectedToInternet = self?.networkManager.isConnected, isConnectedToInternet {
                        self?.configurationStatus = .success
                    } else {
                        LM.log(.info, data: "Temporary network connection loss during initial app configuration")
                        self?.configurationStatus = .error(AM.networkError())
                    }
                }
            } catch {
                Task { @MainActor [weak self] in
                    LM.log(.error, data: error.localizedDescription, error: error)
                    self?.configurationStatus = .error(AM.mainConfigurationError())
                }
            }
        }
    }
}
