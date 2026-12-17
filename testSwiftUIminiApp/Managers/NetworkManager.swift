//
//  NetworkManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Network
import Combine

/// Abstraction over connectivity monitoring.
protocol NetworkMonitoring {
    var isConnected: Bool? { get }
    var isConnectedPublisher: AnyPublisher<Bool?, Never> { get }
    func startConnectionMonitoring()
}

final class NetworkManager: ObservableObject, NetworkMonitoring {
    @Published var isConnected: Bool?
    var isConnectedPublisher: AnyPublisher<Bool?, Never> { $isConnected.eraseToAnyPublisher() }
    private let nwMonitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkManager")
    
    init() { }
    
    func startConnectionMonitoring() {
        nwMonitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            Task { @MainActor in
                self?.isConnected = isConnected
            }
        }
        nwMonitor.start(queue: queue)
    }
}
