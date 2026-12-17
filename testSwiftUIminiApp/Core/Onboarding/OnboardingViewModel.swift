//
//  OnboardingViewModel.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI
import Combine

final class OnboardingViewModel: ObservableObject {
    @Published private(set) var step = 1
    private let onbCase: Int
    private let stepsCount: Int
    private let onFinish: () -> Void
    private let defaults: UserDefaultsManaging
    private let notifications: NotificationsManaging
    
    private var isLastStep: Bool { step == stepsCount }
    
    /// - Parameter onFinish: Called once the user completes the last onboarding step.
    init(onbCase: Int,
         stepsCount: Int,
         onFinish: @escaping () -> Void,
         defaults: UserDefaultsManaging,
         notifications: NotificationsManaging) {
        self.onbCase = onbCase
        self.stepsCount = stepsCount
        self.onFinish = onFinish
        self.defaults = defaults
        self.notifications = notifications
    }
    
    func handleContinueBtnTap() {
        if step == 2 {
            Task {
                await notifications.requestAuthorization()
                goToNextStep()
            }
            return
        } else if isLastStep {
            defaults.didSeeOnboarding = true
            onFinish()
            return
        }
        goToNextStep()
    }
    
    private func goToNextStep() {
        step += 1
    }
}
