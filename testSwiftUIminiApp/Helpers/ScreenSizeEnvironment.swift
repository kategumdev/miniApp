//
//  ScreenSizeEnvironment.swift
//  testSwiftUIminiApp
//

import SwiftUI

/// Full screen size in points (safe areas included), measured once at the root by `ContentView`.
///
/// Views read it with `@Environment(\.screenSize)` instead of reaching into `UIScreen` / `UIWindow`,
/// so it follows rotation / split view and can be overridden in previews and tests.
private struct ScreenSizeKey: EnvironmentKey {
    // Only used when no root injected a value (e.g. an isolated preview); a typical iPhone size.
    static let defaultValue = CGSize(width: 393, height: 852)
}

extension EnvironmentValues {
    var screenSize: CGSize {
        get { self[ScreenSizeKey.self] }
        set { self[ScreenSizeKey.self] = newValue }
    }
}
