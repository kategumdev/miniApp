//
//  PaywallView.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

let prod1 = StoreProduct(id: "weekly", price: 8.99, currency: "$", period: "Week", daysOfTrial: nil, introPrice: nil)
let prod2 = StoreProduct(id: "yearly", price: 59.99, currency: "$", period: "Year", daysOfTrial: nil, introPrice: nil)

struct PaywallView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.screenSize) private var screenSize
    @ObservedObject var vm: PaywallViewModel
    @ObservedObject var rootVm: RootViewModel
    @State var filteredStoreProducts: [StoreProduct] = []
    private let paywallType: PaywallKind
    
    init(rootVm: RootViewModel, vm: PaywallViewModel, paywallType: PaywallKind? = nil) {
        self.rootVm = rootVm
        self.vm = vm
        self.paywallType = paywallType ?? vm.paywallType
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Spacer()
                titleLabel
                Spacer()
                allControls
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .background(.yellow.opacity(0.3))
        .overlay(alignment: .topLeading) { dismissButton }
        .overlay { vm.isPerformingPurchase ? loaderView : nil }
        .overlay { rootVm.showNetworkErrorView ? ConnectionErrorView() : nil }
        .animation(.easeInOut(duration: 0.2), value: vm.isPerformingPurchase)
        .onChange(of: vm.isSubscribed) { newValue in
            // Dismissing paywall after user subscribed
            guard newValue else { return }
            dismiss()
        }
        .onAppear {
            filterStoreProducts()
        }
    }
 
    private var titleLabel: some View {
        Text(S.paywallTitle.localized)
            .foregroundStyle(.black)
            .font(.bold(34))
            .padding(.horizontal, screenSize.height <= 852 ? 21 : 35)
            .lineLimit(1)
            .minimumScaleFactor(0.05)
            .fixedSize(horizontal: false, vertical: true)
    }
        
    private var allControls: some View {
        VStack(spacing: 0) {
            subscriptionButtons
            purchaseButton
            termsRestorePrivacy
        }
        .padding(.horizontal, C.horzPadding)
    }

    private var subscriptionButtons: some View {
        VStack(spacing: 23) {
            ForEach(filteredStoreProducts) { product in
                SubscriptionButton(
                    selectedProduct: $vm.selectedProduct,
                    prod: product,
                    paywallType: paywallType)
            }
        }
    }
    
    private var purchaseButton: some View {
        let title = Binding<String>(
            get: { vm.selectedProduct?.purchaseBtnTitle ?? S.continueBtn.localized },
            set: { _ in }
        )
        
        return CustomButton(isDisabled: .constant(false), title: title, bottomPadding: 14) {
            Task {
                await vm.performPurchase()
            }
        }
        .padding(.top, 23)
    }
    
    private var termsRestorePrivacy: some View {
        HStack(spacing: 0) {
            Link(destination: URL(string: C.termsUrlString)!) {
                Text(S.termsOfUse.localized)
            }
            Spacer()
            
            // Restore button
            Button {
                vm.performPurchaseRestore()
            } label: {
                Text(S.restore.localized)
            }
            
            Spacer()
            Link(destination: URL(string: C.privacyUrlString)!) {
                Text(S.privacyPolicy.localized)
            }
        }
        .font(.regular(10))
        .foregroundStyle(Color(hex: "656565"))
        .padding(.horizontal, 7)
        .padding(.bottom, 29)
    }
    
    private func filterStoreProducts() {
#warning("Simulating getting products. Delete the line below and uncomment once Apphud is fully integrated")
        filteredStoreProducts = [prod1, prod2]
//        let paywallProductsIds = paywallType.subscriptions.map { $0.rawValue }
//        filteredStoreProducts = paywallProductsIds.compactMap { id in
//            vm.allStoreProducts.first(where: { $0.id == id })
//        }
        vm.selectedProduct = filteredStoreProducts.first(where: {
            $0.id == paywallType.defaultSubscription.rawValue
        } )
    }
    
    private var loaderView: some View {
        ZStack {
            // Dimmed background also blocks taps while the purchase is in progress
            Color.black.opacity(0.35)
                .ignoresSafeArea()
            
            ProgressView()
                .progressViewStyle(.circular)
                .controlSize(.large)
                .tint(.white)
                .padding(28)
                .background(.black.opacity(0.7), in: .rect(cornerRadius: 16))
        }
        .transition(.opacity)
    }
    
    private var dismissButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(Color(hex: "303030"))
                .padding(.leading, 23)
        }
    }
}

#Preview("Paywall") {
    let container = AppContainer()
    return PaywallView(rootVm: container.previewRootViewModel(),
                       vm: container.previewPaywallViewModel())
}

#Preview("Paywall - small screen (iPhone SE)") {
    let container = AppContainer()
    return PaywallView(rootVm: container.previewRootViewModel(),
                       vm: container.previewPaywallViewModel())
        .environment(\.screenSize, CGSize(width: 375, height: 667))
}

#Preview("Paywall - large screen (iPhone Pro Max)") {
    let container = AppContainer()
    return PaywallView(rootVm: container.previewRootViewModel(),
                       vm: container.previewPaywallViewModel())
        .environment(\.screenSize, CGSize(width: 430, height: 932))
}
