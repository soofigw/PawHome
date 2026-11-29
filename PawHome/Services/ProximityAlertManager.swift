//
//  ProximityAlertManager.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation
import CoreLocation

@MainActor
final class ProximityAlertManager {

    static let shared = ProximityAlertManager()

    private let notificationManager =
        NotificationManager.shared

    private let defaults = UserDefaults.standard

    private let cooldown: TimeInterval = 24 * 60 * 60

    private var isChecking = false

    private init() {}

    // MARK: - Eligible Reports

    func isEligible(_ report: PetReport) -> Bool {

        report.hasActiveSearchArea &&
        report.alertsEnabled &&
        !report.isOwnReport
    }

    // MARK: - Check Nearby Pets

    func checkNearbyPets(
        location: CLLocation,
        reports: [PetReport],
        enabled: Bool,
        includeDemoReports: Bool = false
    ) async {

        guard enabled, !isChecking else {
            return
        }

        guard location.horizontalAccuracy >= 0,
              abs(location.timestamp.timeIntervalSinceNow) < 300 else {
            return
        }

        isChecking = true

        defer {
            isChecking = false
        }

        guard await notificationManager.isAuthorized() else {
            return
        }

        // Community reports are currently simulated.
        // Only enable them explicitly for testing.

        guard includeDemoReports else {
            return
        }

        for report in reports {

            guard isEligible(report),
                  CLLocationCoordinate2DIsValid(report.coordinate),
                  report.searchRadius > 0 else {
                continue
            }

            let targetLocation = report.searchCenterLocation
            
            let distance = location.distance(
                from: targetLocation
            )

            guard distance <= report.searchRadius else {
                continue
            }

            guard canNotify(report) else {
                continue
            }

            do {

                try await notificationManager.sendNotification(
                    title: "Mascota perdida cerca de ti",
                    body: "\(report.displayName) fue reportada en esta zona. Ayuda registrando un avistamiento.",
                    identifier: "proximity-\(report.id.uuidString)"
                )

                registerNotification(report)

            } catch {

                print("Notification error: \(error)")
            }
        }
    }

    // MARK: - Notification Cooldown

    private func notificationKey(
        _ report: PetReport
    ) -> String {

        "lastProximityAlert.\(report.id.uuidString)"
    }

    private func canNotify(
        _ report: PetReport
    ) -> Bool {

        let key = notificationKey(report)

        guard let lastNotification = defaults.object(
            forKey: key
        ) as? Date else {

            return true
        }

        return Date().timeIntervalSince(
            lastNotification
        ) >= cooldown
    }

    private func registerNotification(
        _ report: PetReport
    ) {

        defaults.set(
            Date(),
            forKey: notificationKey(report)
        )
    }

    // MARK: - Testing

    func resetNotificationHistory(
        reports: [PetReport]
    ) {

        for report in reports {

            defaults.removeObject(
                forKey: notificationKey(report)
            )
        }
    }
}
