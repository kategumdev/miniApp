# testSwiftUIminiApp

A small one-screen test app that shows how I structure my SwiftUI apps.

## What's included

- **App structure:** launch screen, onboarding, a home screen and a paywall.
- **Subscriptions:** the paywall simulates purchases and restores, so you can try the subscribed and unsubscribed states without a real store connection. Subscribed users get access to the home screen's "Inspire me" quotes, and everyone else sees a lock and the paywall.
- **Architecture:** MVVM, with `ObservableObject` view models. Services sit behind protocols, are created once in an `AppContainer` and are injected through `init` (see below). There are no singletons.
- **Tests:** unit tests for the view models and the container wiring, written with fakes instead of the real services (see below).
- **Dependencies:** [ApphudSDK](https://github.com/apphud/ApphudSDK) is added through Swift Package Manager, since I usually build apps that use it for subscription management.
- **Firebase setup:** the code is ready for Firebase Remote Config and Crashlytics, but Firebase isn't added as a dependency yet.
- **Localization:** the app is set up to support other languages, using a String Catalog and a language manager.

## Architecture

### Services behind protocols

Each service that a view model depends on has a protocol, declared in the same file as the service:

| Protocol | Real implementation |
|---|---|
| `UserDefaultsManaging` | `UserDefaultsManager` |
| `NotificationsManaging` | `NotificationsManager` |
| `AlertsPresenting` | `AlertsManager` |
| `HapticsPlaying` | `ImpactFeedbackPlayer` |
| `NetworkMonitoring` | `NetworkManager` |
| `SubscriptionManaging` | `ApphudManager` |
| `RemoteConfigProviding` | `RemoteConfigsManager` |
| `FirebaseManaging` | `FirebaseManager` |

View models only know the protocols. None of the services has a `shared` instance.

### One composition root: `AppContainer`

`AppContainer` is the only place where the real services are created and wired together. Everything below it receives what it needs and never reaches for a global.

```swift
final class AppContainer {
    let defaults: UserDefaultsManaging
    let alerts: AlertsPresenting
    let subscription: SubscriptionManaging
    let configurator: AppConfigurator
    // ...
}
```

`AppDelegate` owns the container, because SwiftUI creates the delegate itself and can't pass it arguments. The `App` reads it through `delegate.container` and hands it to `ContentView`.

### Injected through `init`

View models, `AppConfigurator` and the services that depend on other services take their dependencies as required `init` parameters. There are no default values pointing at globals, so a missing dependency is a compile error. A test passes fakes:

```swift
init(onbCase: Int,
     stepsCount: Int,
     onFinish: @escaping () -> Void,
     defaults: UserDefaultsManaging,
     notifications: NotificationsManaging)
```

A few related choices:

- **Closures instead of view model coupling.** `OnboardingViewModel` calls an `onFinish` closure when the last step is done. It doesn't know about `RootViewModel`.
- **Haptics through the SwiftUI environment.** `CustomButton` reads `@Environment(\.haptics)`. The default is a no-op player, so previews and tests can't crash. `ContentView` injects the real player as its last modifier, so it also reaches the paywall's `fullScreenCover`.
## Tests

The tests are in `testSwiftUIminiAppTests` and use [Swift Testing](https://developer.apple.com/documentation/testing). Run them in Xcode with **⌘U**.

- **Fakes, not real services.** `Mocks.swift` has a hand-written fake for each protocol. The fakes keep state in memory and record what the view models do with them. View model tests never touch the real `UserDefaults`, never show a system permission dialog and never put an alert window on screen.
- **`TestEnvironment`.** `TestSupport.swift` builds the full object graph from fakes, so each test starts from a clean state with no shared state between tests.
- **What is covered:**
  - `AppConfiguratorTests`: configuration success, a network error and a service failure.
  - `OnboardingViewModelTests`: step flow, the notification permission request and finishing onboarding exactly once.
  - `RootViewModelTests`: routing to onboarding or home, error alerts, retry and connectivity changes.
  - `PaywallViewModelTests`: subscription state, the automatic paywall, the success alert and the remote config paywall type.
  - `HomeViewModelTests`: quote selection.
  - `ImpactFeedbackPlayerTests`: the haptics setting is loaded from and saved to the defaults.
  - `AppContainerTests`: two containers share no instances, and the services are wired to each other.
- **Not covered yet:**
  - The simulated purchase and restore flow, which is a placeholder until Apphud is wired up.
  - The SwiftUI views.
  - The alert window code in `AlertsManager`, which is UI.
  - Logging, which goes through the static `LogsManager` helper.

## Notes

To keep it simple, the app has no tab bar and no navigation bar.
