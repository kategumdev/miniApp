//
//  HomeView.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var paywallVm: PaywallViewModel
    @ObservedObject var rootVm: RootViewModel
    @StateObject private var vm = HomeViewModel()

    var body: some View {
        VStack(spacing: 0) {
            proBadge
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, C.horzPadding)
                .padding(.top, 8)
            
            Spacer()
            quoteView
            Spacer()
            inspireButton
                .padding(.horizontal, C.horzPadding)
        }
        .ignoresSafeArea(edges: .bottom)
        .ignoresSafeArea(.keyboard)
        .background(.white)
        .overlay { rootVm.showNetworkErrorView ? ConnectionErrorView() : nil }
    }
    
    // MARK: - Subviews
    private var proBadge: some View {
        let isSubscribed = paywallVm.isSubscribed
        
        return Button {
            guard !isSubscribed else { return }
            paywallVm.presentPaywall = true
        } label: {
            Text(isSubscribed ? S.pro.localized : S.getPro.localized)
                .font(.semibold(14))
                .foregroundStyle(isSubscribed ? .white : .black)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(isSubscribed ? Color(hex: "9557f0") : Color.yellow.opacity(0.6), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isSubscribed)
    }
    
    private var quoteView: some View {
        VStack(spacing: 12) {
            if let quote = vm.currentQuote {
                Text("“\(quote.text)”")
                    .font(.medium(22))
                    .multilineTextAlignment(.center)
                Text("— \(quote.author)")
                    .font(.regular(15))
                    .foregroundStyle(.gray)
            } else {
                Text(S.inspirationPlaceholder.localized)
                    .font(.regular(16))
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
            }
        }
        .foregroundStyle(.black)
        .padding(.horizontal, 32)
        .id(vm.currentQuote?.text)
        .transition(.opacity)
    }
    
    private var inspireButton: some View {
        let isSubscribed = paywallVm.isSubscribed
        
        return CustomButton(
            isDisabled: .constant(false),
            title: .constant(S.getInspired.localized),
            imageSystemName: isSubscribed ? nil : "lock.fill",
            imageFont: .system(size: 17, weight: .regular)
        ) {
            if isSubscribed {
                vm.showNextQuote()
            } else {
                paywallVm.presentPaywall = true
            }
        }
    }
}

#Preview("Not subscribed") {
    let container = AppContainer()
    return HomeView(rootVm: container.previewRootViewModel())
        .environmentObject(container.previewPaywallViewModel())
}

#Preview("Subscribed") {
    let container = AppContainer()
    container.subscription.isSubscribed = true
    return HomeView(rootVm: container.previewRootViewModel())
        .environmentObject(container.previewPaywallViewModel())
}

