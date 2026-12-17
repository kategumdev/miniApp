//
//  RemoteConfigsManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import Combine

/// Abstraction over remote configuration values.
protocol RemoteConfigProviding: AnyObject {
    var paywall: String { get }
    var paywallPublisher: AnyPublisher<String, Never> { get }
    var showUpgradeAppPopup: Bool { get }
    func checkParameters() async
}

class RemoteConfigsManager: ObservableObject, RemoteConfigProviding {
    var paywallPublisher: AnyPublisher<String, Never> { $paywall.eraseToAnyPublisher() }
//    private var remoteConfig = RemoteConfig.remoteConfig()
    private let paywallDefaultValue = C.defaultPaywall.rawValue
    @Published var paywall = ""
    @Published var showUpgradeAppPopup = false
    @Published var leakcheckioK = ""
    
    init() {}
    
    func checkParameters() async {
//        let defaults: [String: NSObject] = [
//            "paywall" : paywallDefaultValue as NSObject
//        ]

//        let setting = RemoteConfigSettings()
//        setting.minimumFetchInterval = 0
//        remoteConfig.configSettings = setting
//        remoteConfig.setDefaults(defaults)
//
//        do {
//            try await remoteConfig.fetchAndActivate()
//            paywall = remoteConfig.configValue(forKey: "paywall").stringValue
//        } catch {
//            LoggingManager.log(.error, data: "Error checking remote config parameters: \(error.localizedDescription)", error: error)
//        }
    }
}

#warning("Uncomment once Firebase is fully integrated")
