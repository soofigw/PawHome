//
//  AlertSettingsView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData
import UIKit

struct AlertSettingsView: View {

    @Environment(\.openURL)
    private var openURL

    @EnvironmentObject
    private var locationManager: LocationManager

    @Query private var reports: [PetReport]

    @AppStorage("proximityAlertsEnabled")
    private var alertsEnabled = false

    @AppStorage("includeDemoAlerts")
    private var includeDemoAlerts = false

    @State private var notificationsAuthorized = false
    @State private var message: String?

    private let notificationManager =
        NotificationManager.shared

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                headerSection

                preferencesSection

                permissionsSection

                testingSection
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle("Alertas de proximidad")
        .navigationBarTitleDisplayMode(.inline)
        .task {

            notificationsAuthorized =
                await notificationManager.isAuthorized()
        }
        .alert(
            "Alertas",
            isPresented: Binding(
                get: { message != nil },
                set: {
                    if !$0 {
                        message = nil
                    }
                }
            )
        ) {

            Button("Aceptar", role: .cancel) {
                message = nil
            }

        } message: {

            Text(message ?? "")
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        VStack(spacing: 14) {

            Image(systemName: "bell.badge.fill")
                .font(.system(size: 46))
                .foregroundStyle(AppTheme.primary)
                .frame(width: 90, height: 90)
                .background(
                    AppTheme.primary.opacity(0.12)
                )
                .clipShape(Circle())

            Text("Ayuda a las mascotas cercanas")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            Text(
                "Recibe alertas cuando te encuentres cerca de una zona de búsqueda."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Preferences

    private var preferencesSection: some View {

        FormSection(
            title: "Preferencias",
            icon: "bell.fill"
        ) {

            Toggle(
                "Alertas de proximidad",
                isOn: $alertsEnabled
            )
            .tint(AppTheme.primary)

            Text(
                "Recibe notificaciones de mascotas perdidas cerca de tu ubicación."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            Divider()

            Label(
                "Máximo una alerta por mascota cada 24 horas.",
                systemImage: "clock"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Permissions

    private var permissionsSection: some View {

        FormSection(
            title: "Permisos",
            icon: "lock.shield.fill"
        ) {

            permissionRow(
                title: "Notificaciones",
                enabled: notificationsAuthorized
            )

            Divider()

            permissionRow(
                title: "Ubicación",
                enabled: locationManager.isAuthorized
            )

            Divider()

            Button {

                Task {
                    await requestPermissions()
                }

            } label: {

                Label(
                    "Solicitar permisos",
                    systemImage: "checkmark.shield"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.primary)
            }

            Button {

                if let url = URL(
                    string: UIApplication.openSettingsURLString
                ) {

                    openURL(url)
                }

            } label: {

                Label(
                    "Abrir configuración de iOS",
                    systemImage: "gearshape"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.primary)
            }
        }
    }

    private func permissionRow(
        title: String,
        enabled: Bool
    ) -> some View {

        HStack {

            Text(title)
                .font(.subheadline)

            Spacer()

            Label(
                enabled ? "Permitido" : "No permitido",
                systemImage: enabled
                    ? "checkmark.circle.fill"
                    : "exclamationmark.circle"
            )
            .font(.caption.weight(.medium))
            .foregroundStyle(
                enabled ? AppTheme.primary : Color.orange
            )
        }
    }

    // MARK: - Testing

    private var testingSection: some View {

        FormSection(
            title: "Modo de prueba",
            icon: "wrench.and.screwdriver.fill"
        ) {

            Toggle(
                "Incluir mascotas de demostración",
                isOn: $includeDemoAlerts
            )
            .tint(AppTheme.primary)

            Text(
                "Activa esta opción únicamente para probar las alertas con datos ficticios."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            Divider()

            Button {

                Task {
                    await sendTestNotification()
                }

            } label: {

                Label(
                    "Enviar notificación de prueba",
                    systemImage: "bell.badge"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.primary)
            }

            Divider()

            Button {

                locationManager.requestLocation()

            } label: {

                Label(
                    "Comprobar mascotas cercanas",
                    systemImage: "location.fill"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.primary)
            }

            Divider()

            Button {

                ProximityAlertManager.shared
                    .resetNotificationHistory(
                        reports: reports
                    )

                message = "El historial de alertas se reinició."

            } label: {

                Label(
                    "Reiniciar historial de alertas",
                    systemImage: "arrow.counterclockwise"
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Actions

    private func requestPermissions() async {

        do {

            notificationsAuthorized =
                try await notificationManager
                    .requestAuthorization()

            locationManager.requestLocation()

        } catch {

            message = "No se pudieron solicitar los permisos."
        }
    }

    private func sendTestNotification() async {

        guard await notificationManager.isAuthorized() else {

            message = "Primero permite las notificaciones."
            return
        }

        do {

            try await notificationManager
                .sendTestNotification()

        } catch {

            message = "No se pudo enviar la notificación."
        }
    }
}
