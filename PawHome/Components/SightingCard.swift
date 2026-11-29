//
//  SightingCard.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import UIKit

struct SightingCard: View {

    let sighting: Sighting

    @Environment(\.openURL)
    private var openURL

    @State private var showContactError = false

    private var statusColor: Color {

        sighting.isInTemporaryCare
            ? AppTheme.found
            : AppTheme.sighting
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 14) {

            headerSection

            Divider()

            Label(
                sighting.address,
                systemImage: "mappin.circle.fill"
            )
            .font(.subheadline.weight(.medium))
            .foregroundStyle(AppTheme.primary)

            Text(sighting.notes)
                .font(.subheadline)
                .foregroundStyle(AppTheme.primaryText)

            if let direction = sighting.direction,
               !direction.isEmpty {

                Label(
                    direction,
                    systemImage: "arrow.turn.up.right"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            if let data = sighting.photoData,
               let image = UIImage(data: data) {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 200)
                    .frame(maxWidth: .infinity)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
            }

            if sighting.hasContact {

                Divider()

                contactSection
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
        .alert(
            "No se pudo abrir el contacto",
            isPresented: $showContactError
        ) {

            Button("Aceptar", role: .cancel) {}
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(
                systemName: sighting.isInTemporaryCare
                ? "house.fill"
                : "eye.fill"
            )
            .font(.title3)
            .foregroundStyle(statusColor)
            .frame(width: 42, height: 42)
            .background(statusColor.opacity(0.12))
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            VStack(alignment: .leading, spacing: 5) {

                Text(sighting.statusTitle)
                    .font(.headline)
                    .foregroundStyle(statusColor)

                Text(
                    sighting.date,
                    format: .dateTime
                        .day()
                        .month()
                        .year()
                        .hour()
                        .minute()
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    // MARK: - Contact

    private var contactSection: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("Información de contacto")
                .font(.subheadline.bold())

            Text(sighting.contactName)
                .font(.subheadline)

            Text("+52 \(sighting.normalizedPhoneNumber)")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {

                if let url = sighting.callURL {

                    contactButton(
                        title: "Llamar",
                        icon: "phone.fill",
                        color: AppTheme.primary,
                        url: url
                    )
                }

                if let url = sighting.whatsAppURL {

                    contactButton(
                        title: "WhatsApp",
                        icon: "message.fill",
                        color: .green,
                        url: url
                    )
                }
            }
        }
    }

    private func contactButton(
        title: String,
        icon: String,
        color: Color,
        url: URL
    ) -> some View {

        Button {

            openURL(url) { accepted in

                if !accepted {
                    showContactError = true
                }
            }

        } label: {

            Label(title, systemImage: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(color.opacity(0.12))
                .clipShape(
                    RoundedRectangle(cornerRadius: 10)
                )
        }
        .buttonStyle(.plain)
    }
}
