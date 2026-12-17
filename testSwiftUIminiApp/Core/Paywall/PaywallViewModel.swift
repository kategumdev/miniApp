//
//  PaywallViewModel.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import Combine
import SwiftUI
import StoreKit

final class PaywallViewModel: ObservableObject {
    @Published var paywallType: PaywallKind = C.defaultPaywall
    var remoteConfigPaywallType: PaywallKind = C.defaultPaywall
    @Published private(set) var isSubscribed = false
    @Published var presentPaywall = false
    @Published var isPerformingPurchase: Bool = false
    @Published var presentPurchaseCompletedPopup = false
    @Published var didPresentAutomaticPaywall = false

    @Published var allStoreProducts: [StoreProduct] = []
    @Published var selectedProduct: StoreProduct?
    private let firebaseManager: FirebaseManaging
    private let apphudManager: SubscriptionManaging
    private let alerts: AlertsPresenting
    private var cancellables = Set<AnyCancellable>()

    init(apphudManager: SubscriptionManaging,
         firebaseManager: FirebaseManaging,
         alerts: AlertsPresenting) {
        self.apphudManager = apphudManager
        self.firebaseManager = firebaseManager
        self.alerts = alerts
        bind()
    }
    
    private func bind() {
        apphudManager.storeKitProductsPublisher
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .map { [weak self] fetchedSKProducts -> [StoreProduct] in
                guard let self else { return [] }
                return fetchedSKProducts.map { product in
                    let product = StoreProduct(
                        id: product.productIdentifier,
                        price: product.price as Decimal,
                        currency: product.priceLocale.currencySymbol ?? "$",
                        period: self.getPeriodString(product.subscriptionPeriod),
                        daysOfTrial: self.getTrialString(product.introductoryPrice),
                        introPrice: product.introductoryPrice?.price as Decimal?)
                    return product
                }
            }.assign(to: &$allStoreProducts)
        
        apphudManager.isSubscribedPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newValue in
                guard let self else { return }
                self.isSubscribed = newValue
                
                if !newValue {
                    if didPresentAutomaticPaywall {
                        self.presentPaywall = !newValue
                    }
                    // first automatic paywall presentation is handled by presentAutomaticPaywallIfNeeded()
                } else {
                    self.presentPaywall = !newValue
                }
            }.store(in: &cancellables)
        
        firebaseManager.rmsManager.paywallPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newValue in
                guard let self else { return }
                self.paywallType = PaywallKind(rawValue: newValue) ?? C.defaultPaywall
                self.remoteConfigPaywallType = self.paywallType
            }.store(in: &cancellables)
    }
    
    private func getPeriodString(_ period: SKProductSubscriptionPeriod?) -> String {
        if let period {
            if period.numberOfUnits == 7 && period.unit == .day {
                return S.week.localized
            }
            switch period.unit {
            case .day: if period.numberOfUnits == 7 { return S.week.localized }
            case .week: return S.week.localized
            case .month: return S.month.localized
            case .year: return S.year.localized
            @unknown default:
                LM.log(.error, data: "Error getting subscription period value: \(period.unit). Set default one 'day' instead")
                return S.day.localized
            }
        }
        return S.lifetime.localized
    }
    
    private func getTrialString(_ introductoryOffer: SKProductDiscount??) -> String? {
        if let period = introductoryOffer??.subscriptionPeriod.numberOfUnits {
            return "\(period)"
        }
        return nil
    }
        
    @MainActor
    func performPurchase() async {
//        isPerformingPurchase = true
//        defer {
//            isPerformingPurchase = false
//        }
//        
//        guard let selectedProduct = selectedProduct else { return }
//        do {
//            try await apphudManager.purchaseProduct(selectedProduct, paywallType: paywallType)
//        } catch let error {
//            LM.log(.error, data: "Error purchasing this product \(selectedProduct.id). \(error.localizedDescription)", error: error)
//            AM.shared.present(AM.purchasingError())
//        }
#warning("Simulation of performing purchase. Uncomment once Apphud is fully integrated")
        isPerformingPurchase = true
        defer { isPerformingPurchase = false }
        try? await Task.sleep(for: .seconds(2))
        apphudManager.isSubscribed = true
    }
    
    /// Presents the paywall once, the first time the user reaches the home screen without a subscription.
    func presentAutomaticPaywallIfNeeded() {
        guard !isSubscribed, !didPresentAutomaticPaywall else { return }
        didPresentAutomaticPaywall = true
        presentPaywall = true
    }
    
    func handlePaywallsAfterDismiss() {
        guard isSubscribed else { return }
        alerts.present(AM.purchaseSuccess())
    }
    
    func performPurchaseRestore() {
        Task {
//            do {
//                try await apphudManager.restoreSubscription()
//                AM.shared.present(AM.restoreSuccess())
//            } catch {
//                if let restoreError = error as? RestoreError {
//                    var alertData: AlertData
//                    switch restoreError {
//                    case .noSubscription: alertData = AM.restoreNoSubscription()
//                    case .inactiveSubscription: alertData = AM.restoreInactiveSubscription()
//                    case .systemError: alertData = AM.mainConfigurationError()
//                    }
//                    AM.shared.present(alertData)
//                }
//            }
            alerts.present(AM.restoreSuccess())
#warning("Simulation of performing restore. Uncomment once Apphud is fully integrated")
        }
    }
}
