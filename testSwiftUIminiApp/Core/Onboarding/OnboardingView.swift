//
//  OnboardingView.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.screenSize) private var screenSize
    @StateObject private var vm: OnboardingViewModel
    @State private var currentStep: OnboardingStep = .one
    
    init(defaults: UserDefaultsManaging,
         notifications: NotificationsManaging,
         onFinish: @escaping () -> Void) {
        _vm = StateObject(wrappedValue: OnboardingViewModel(
            onbCase: 1,
            stepsCount: OnboardingStep.allCases.count,
            onFinish: onFinish,
            defaults: defaults,
            notifications: notifications))
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                Text("Step \(currentStep.rawValue)")
                    .font(.medium(38))
                    .foregroundStyle(.white)
                Spacer(minLength: 0)
                continueButton
                privacyAndPolicy
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .frame(maxWidth: screenSize.width, maxHeight: .infinity)
        .background(Color(hex: "d47a90"))
        .frame(maxWidth: screenSize.width, maxHeight: .infinity)
        .onReceive(vm.$step) { step in
            currentStep = OnboardingStep(rawValue: step) ?? .one
        }
        .id(languageManager.languageChanged)
    }
    
    private var continueButton: some View {
        CustomButton(isDisabled: .constant(false), title: .constant(S.next.localized), bottomPadding: 0) {
            vm.handleContinueBtnTap()
        }
        .padding(.horizontal, C.horzPadding)
        .padding(.top, 39)
    }
    
    private var privacyAndPolicy: some View {
        HStack(spacing: 0) {
            Link(destination: URL(string: C.privacyUrlString)!) {
                Text(S.privacyPolicy.localized).underline()
            }
            Text(" | ")
            Link(destination: URL(string: C.termsUrlString)!) {
                Text(S.termsOfUse.localized).underline()
            }
        }
        .font(.regular(13))
        .foregroundColor(.white.opacity(0.5))
        .padding(.top, 8)
        .padding(.bottom, 15)
    }
}

#Preview {
    let container = AppContainer()
    return OnboardingView(defaults: container.defaults,
                          notifications: container.notifications,
                          onFinish: {})
        .environmentObject(container.language)
}
