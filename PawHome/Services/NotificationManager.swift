//
//  NotificationManager.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation
import UserNotifications

final class NotificationManager:
    NSObject,
    UNUserNotificationCenterDelegate {

    static let shared = NotificationManager()

    private let center = UNUserNotificationCenter.current()

    private override init() {
        super.init()
        center.delegate = self
    }

    // MARK: - Authorization

    func requestAuthorization() async throws -> Bool {

        try await center.requestAuthorization(
            options: [.alert, .sound, .badge]
        )
    }

    func isAuthorized() async -> Bool {

        let settings = await center.notificationSettings()

        return settings.authorizationStatus == .authorized ||
            settings.authorizationStatus == .provisional
    }

    // MARK: - Send Notification

    func sendNotification(
        title: String,
        body: String,
        identifier: String
    ) async throws {

        let content = UNMutableNotificationContent()

        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: nil
        )

        try await center.add(request)
    }

    // MARK: - Test Notification

    func sendTestNotification() async throws {

        try await sendNotification(
            title: "Alertas de PawHome",
            body: "Las notificaciones de proximidad funcionan correctamente.",
            identifier: UUID().uuidString
        )
    }

    // MARK: - Foreground Notifications

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {

        [.banner, .sound, .list]
    }
}
