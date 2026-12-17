//
//  AlertsManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI
import Combine

typealias AM = AlertsManager
typealias AlertData = (title: String, message: String, primary: String, secondary: String)

/// Abstraction over alert presentation, so tests can record which alerts a ViewModel wants to show.
protocol AlertsPresenting {
    func present(_ alert: AlertData, primaryAction: @escaping () -> (), secondaryAction: @escaping () -> ())
}

extension AlertsPresenting {
    func present(_ alert: AlertData) {
        present(alert, primaryAction: {}, secondaryAction: {})
    }

    func present(_ alert: AlertData, primaryAction: @escaping () -> ()) {
        present(alert, primaryAction: primaryAction, secondaryAction: {})
    }
}

final class AlertsManager: ObservableObject, AlertsPresenting {
    static func mainConfigurationError() -> AlertData { ("", S.smthWrong.localized, S.tryAgain.localized, "") }
    static func purchaseSuccess() -> AlertData { ("", S.purchaseSuccess.localized, S.ok.localized, "") }
    static func networkError() -> AlertData { ("", S.networkError.localized, S.tryAgain.localized, "") }
    static func restoreSuccess() -> AlertData { ("", S.restoreSuccess.localized, S.ok.localized, "") }
    static func restoreNoSubscription() -> AlertData { ("", S.restoreNoSubscription.localized, S.ok.localized, "") }
    static func restoreInactiveSubscription() -> AlertData { ("", S.restoreInactiveSubscription.localized, S.ok.localized, "") }
    static func purchasingError() -> AlertData { (S.smthWrong.localized, S.purchaseFailed.localized, S.ok.localized, "") }
      
    private var uiWindow: UIWindow?
    private let haptics: HapticsPlaying

    init(haptics: HapticsPlaying) {
        self.haptics = haptics
    }
    
    func present(_ alert: AlertData, primaryAction: @escaping () -> () = {}, secondaryAction: @escaping () -> () = {}) {
        show(
            Color.clear
                .ignoresSafeArea()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .alert(alert.title, isPresented: .constant(true), presenting: alert, actions: { [weak self] item in
                    Button(item.primary) {
                        self?.haptics.play()
                        primaryAction()
                        self?.hide()
                    }
                    if !item.secondary.isEmpty {
                        Button(item.secondary) {
                            self?.haptics.play()
                            secondaryAction()
                            self?.hide()
                        }
                    }
                }, message: { item in
                    Text(item.message)
                })
        )
    }
    
    private func hide() {
        uiWindow?.isHidden = true
        uiWindow = nil
    }
    
    private func show<Content: View>(_ content: Content) {
        if uiWindow != nil { return }
        let windowScene = UIApplication.shared.connectedScenes
            .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
        guard let scene = windowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: content)
        window.rootViewController?.view.backgroundColor = .clear
        window.windowLevel = .alert + 1
        window.isHidden = false
        uiWindow = window
    }
}
