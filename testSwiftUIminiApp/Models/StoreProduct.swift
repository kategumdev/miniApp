//
//  StoreProduct.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation

struct StoreProduct: Identifiable, Equatable {
    let id: String
    let price: Decimal
    let currency: String
    let period: String
    let daysOfTrial: String?
    let introPrice: Decimal?
    
    var subscription: StoreSubscription? { StoreSubscription(rawValue: id) }
    
    var purchaseBtnTitle: String {
        daysOfTrial != nil ? S.tryForFree.localized : S.continueBtn.localized
    }
    
    func formattedPrice(_ format: PriceFormat) -> String {
        let priceNumber = price.formatted().replacingOccurrences(of: ",", with: ".")
        switch format {
        case .full: return "\(currency)\(priceNumber)/\(period)"
        case .currencyPrice: return "\(currency)\(priceNumber)"
        }
    }
}

enum StoreSubscription: String {
    case weekly
    case yearly
    
    var title: String {
        switch self {
        case .weekly: S.weekly.localized
        case .yearly: S.yearly.localized
        }
    }
    
    var durationDivider: Double {
        switch self {
        case .weekly: 1
        case .yearly: 52
        }
    }
}

enum PriceFormat {
    case full
    case currencyPrice
}
