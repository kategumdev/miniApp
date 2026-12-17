//
//  NotificationsManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import UserNotifications
import Combine

/// Abstraction over local notifications, so ViewModels never trigger real system permission dialogs in tests.
protocol NotificationsManaging {
    @discardableResult
    func requestAuthorization() async -> Bool
    func scheduleNotifications()
    func removeAllNotifications()
}

class NotificationsManager: NotificationsManaging {
    private let center = UNUserNotificationCenter.current()
    private let defaults: UserDefaultsManaging
    private let subscription: SubscriptionManaging
    private var cancellables = Set<AnyCancellable>()

    init(defaults: UserDefaultsManaging,
         subscription: SubscriptionManaging) {
        self.defaults = defaults
        self.subscription = subscription
        bind()
    }
    
    @discardableResult
    func requestAuthorization() async -> Bool {
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        LM.log(.info, data: granted ? "Notifications permission granted" : "Notifications permission not granted")
        defaults.notificationsEnabled = granted
        return granted
    }
    
    func checkNotificationsAuthStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { settings in
            completion(settings.authorizationStatus)
        }
    }
    
    func removeAllNotifications() {
        LM.log(.info, data: "Removing all pending notifications, if present")
        center.removeAllPendingNotificationRequests()
    }
    
    func scheduleNotifications() {
        removeAllNotifications()
        defaults.notificationsEnabled = true
        
        guard !subscription.isSubscribed else { return }
        LM.log(.info, data: "Scheduling/rescheduling notifications")
        
        let notifications: [Int : String] = [
            4: S.wednesdayNotification.localized,
            6: S.fridayNotification.localized,
            1: S.sundayNotification.localized
        ]

        for (weekday, message) in notifications {
            let content = UNMutableNotificationContent()
            content.body = message

            var dateComponents = DateComponents()
            dateComponents.hour = 16
            dateComponents.minute = 45
            dateComponents.weekday = weekday

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

            center.add(request)
        }
    }
    
    private func bind() {
        subscription.isSubscribedPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newValue in
                guard newValue else { return }
                self?.removeAllNotifications()
            }.store(in: &cancellables)
    }
}
