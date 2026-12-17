//
//  ImpactFeedbackPlayer.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import SwiftUI
import Combine

/// Abstraction over haptic feedback, so views and services don't depend on the concrete player.
protocol HapticsPlaying {
    func play(_ style: UIImpactFeedbackGenerator.FeedbackStyle)
}

extension HapticsPlaying {
    func play() { play(.medium) }
}

final class ImpactFeedbackPlayer: ObservableObject, HapticsPlaying {
    @Published var isHapticOn: Bool {
        didSet {
            defaults.hapticsEnabled = isHapticOn
        }
    }
    private let defaults: UserDefaultsManaging
    
    init(defaults: UserDefaultsManaging) {
        self.defaults = defaults
        self.isHapticOn = defaults.hapticsEnabled
    }
    
    func play(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        guard isHapticOn else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}

// MARK: - SwiftUI environment

/// Used when no player is injected (for example in previews): silently does nothing instead of crashing.
struct NoHaptics: HapticsPlaying {
    func play(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {}
}

private struct HapticsKey: EnvironmentKey {
    static let defaultValue: HapticsPlaying = NoHaptics()
}

extension EnvironmentValues {
    var haptics: HapticsPlaying {
        get { self[HapticsKey.self] }
        set { self[HapticsKey.self] = newValue }
    }
}
