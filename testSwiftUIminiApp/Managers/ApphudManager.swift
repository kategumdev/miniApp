//
//  ApphudManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import ApphudSDK
import StoreKit
import Combine

enum SubscriptionError: Error {
    case fetchProducts
    case purchaseError
}

enum RestoreError: Error {
    case noSubscription
    case inactiveSubscription
    case systemError
}

/// Abstraction over the subscription/purchases backend (Apphud).
protocol SubscriptionManaging: AnyObject {
    var isSubscribed: Bool { get set }
    var isSubscribedPublisher: AnyPublisher<Bool, Never> { get }
    var storeKitProductsPublisher: AnyPublisher<[SKProduct]?, Never> { get }
    func configure() async throws
    func purchaseProduct(_ selectedProduct: StoreProduct, paywallType: PaywallKind) async throws
    func restoreSubscription() async throws
}

class ApphudManager: ObservableObject, SubscriptionManaging {
    @Published var storeKitProducts: [SKProduct]?
    @Published var isSubscribed: Bool = false
    var isSubscribedPublisher: AnyPublisher<Bool, Never> { $isSubscribed.eraseToAnyPublisher() }
    var storeKitProductsPublisher: AnyPublisher<[SKProduct]?, Never> { $storeKitProducts.eraseToAnyPublisher() }
    
    init() { }
    
    func configure() async throws {
//        if Apphud.hasPremiumAccess() {
//            isSubscribed = true
//        } else {
//            isSubscribed = false
//            do {
//                let fetchedSKProducts = try await fetchAllSKProducts()
//                Task { @MainActor [weak self] in
//                    self?.storeKitProducts = fetchedSKProducts
//                }
//            } catch {
//                LM.log(.error, data: "ApphudManager config error: \(error.localizedDescription)")
//                throw error
//            }
//        }
        isSubscribed = false
    }
#warning("Uncomment once Apphud is fully integrated")
#warning("After real Apphud is wired up, add tests for performPurchase and performPurchaseRestore using MockSubscription.")
    
    func purchaseProduct(_ selectedProduct: StoreProduct, paywallType: PaywallKind) async throws {
        let productID: String = selectedProduct.id
        let result = try await purchase(productID)
        
        if let error = result.error {
            LM.log(.error, data: "Purchase failed, \(error.localizedDescription)", error: error)
            throw SubscriptionError.purchaseError
        } else if result.success, let subscription = result.subscription, subscription.isActive() {
            Task { @MainActor [weak self] in
                self?.isSubscribed = true
            }
            LM.log(.info, data: "User subscribed")
        } else {
            LM.log(.info, data: "Purchase failed. Product not found")
            throw SubscriptionError.purchaseError
        }
    }
    
    func restoreSubscription() async throws {
        if let _ = await Apphud.restorePurchases() {
            throw RestoreError.systemError
        }
        let subscriptions = Apphud.subscriptions()
        
        guard let subscriptions = subscriptions, !subscriptions.isEmpty else {
            throw RestoreError.noSubscription
        }
        
        if let _ = subscriptions.first(where: { $0.isActive() }) {
            LM.log(.info, data: "Subscription restored")
            Task { @MainActor [weak self] in
                self?.isSubscribed = true
            }
            return
        }
        throw RestoreError.inactiveSubscription
    }
    
    // MARK: - Helper methods
    private func fetchAllSKProducts() async throws -> [SKProduct] {
        return try await withCheckedThrowingContinuation { continuation in
            Apphud.fetchProducts { SKProducts, error in
                if let error = error {
                    LM.log(.error, data: "Error fetching SK products \(error.localizedDescription)", error: error)
                    let customError = SubscriptionError.fetchProducts
                    continuation.resume(throwing: customError)
                } else {
                    if SKProducts.isEmpty {
                        LM.log(.info, data: "Error fetching SK products, empty array")
                        let customError = SubscriptionError.fetchProducts
                        continuation.resume(throwing: customError)
                    } else {
                        LM.log(.info, data: "Fetched SK products count: \(SKProducts.count)")
                        continuation.resume(returning: SKProducts)
                    }
                }
            }
        }
    }
    
    private func purchase(_ productID: String) async throws -> ApphudPurchaseResult {
        return try await withCheckedThrowingContinuation { continuation in
            Task {
                Apphud.purchase(productID) { result in
                    continuation.resume(returning: result)
                }
            }
        }
    }
}
