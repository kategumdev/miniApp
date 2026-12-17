//
//  FirebaseManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Combine

/// Abstraction over Firebase services (currently: remote configs).
protocol FirebaseManaging: AnyObject {
    var rmsManager: RemoteConfigProviding { get }
    func configure() async
}

final class FirebaseManager: ObservableObject, FirebaseManaging {
    let rmsManager: RemoteConfigProviding
    
    init(rmsManager: RemoteConfigProviding) {
        self.rmsManager = rmsManager
    }
    
    func configure() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { [weak self] in
                await self?.rmsManager.checkParameters()
            }
        }
    }
}
