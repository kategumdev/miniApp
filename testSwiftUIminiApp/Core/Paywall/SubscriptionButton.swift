//
//  SubscriptionButton.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct SubscriptionButton: View {
    @Binding private var selectedProduct: StoreProduct?
    private var isSelected: Bool { product == selectedProduct }
    let product: StoreProduct
    let paywallType: PaywallKind
    let height: CGFloat
    
    init(
        selectedProduct: Binding<StoreProduct?>,
        prod: StoreProduct,
        paywallType: PaywallKind,
        height: CGFloat = 57
    ) {
        self._selectedProduct = selectedProduct
        self.product = prod
        self.paywallType = paywallType
        self.height = height
    }
    
    var body: some View {
        Button {
            selectedProduct = product
        } label: {
            button
        }
        .foregroundStyle(.black)
    }
    
    private var button: some View {
        HStack(spacing: 0) {
            Text(product.subscription?.title ?? "")
                .textCase(.uppercase)
                .font(.regular(14))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: true, vertical: false)
                .layoutPriority(5)
            
            Spacer(minLength: 8)

            Text(product.formattedPrice(.full))
                .font(.bold(14))
                .foregroundStyle(Color(hex: "black"))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: true, vertical: false)
            
            selectionIndicator.padding(.leading, 17)
        }
        .padding(.leading, 28)
        .padding(.trailing, 19)
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(backgroundView)
    }
    
    private var backgroundView: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(Color(hex: "9f53f9").opacity(0.2))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .inset(by: 0.5)
                    .stroke(isSelected ? Color(hex: "f38a5f") : .clear, lineWidth: 2)
            }
            .clipShape(.rect(cornerRadius: 15))
    }
    
    private var selectionIndicator: some View {
        Circle()
            .stroke(Color(hex: "5C5C5C"), lineWidth: 1)
            .frame(width: 20, height: 20)
            .overlay {
                Circle()
                    .fill(Color(hex: "f38a5f"))
                    .frame(width: 12, height: 12)
                    .opacity(isSelected ? 1 : 0)
            }
    }
}

#Preview("Selected and not selected") {
    VStack(spacing: 23) {
        SubscriptionButton(selectedProduct: .constant(prod1), prod: prod1, paywallType: C.defaultPaywall)
        SubscriptionButton(selectedProduct: .constant(prod1), prod: prod2, paywallType: C.defaultPaywall)
    }
    .padding(.horizontal, C.horzPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.yellow.opacity(0.3))
}
