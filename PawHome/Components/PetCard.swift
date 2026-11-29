//
//  PetCard.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct PetCard: View {

    let report: PetReport

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            ZStack(alignment: .topTrailing) {

                PetPhotoView(report: report)
                    .frame(height: 155)

                Button {
                    report.toggleFavorite()
                } label: {
                    Image(
                        systemName: report.isFavorite
                            ? "heart.fill"
                            : "heart"
                    )
                    .font(.system(size: 17))
                    .foregroundStyle(
                        report.isFavorite
                            ? Color.red
                            : Color.primary
                    )
                    .frame(width: 36, height: 36)
                    .background(.regularMaterial)
                    .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    report.isFavorite
                        ? "Quitar de favoritos"
                        : "Agregar a favoritos"
                )
                .padding(10)
            }

            VStack(alignment: .leading, spacing: 8) {

                PetStatusBadge(report: report)

                Text(report.displayName)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)

                Text(
                    report.breed.isEmpty
                        ? report.species.title
                        : report.breed
                )
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)

                Label {
                    Text(report.address.isEmpty
                         ? "Ubicación sin especificar"
                         : report.address)
                        .lineLimit(1)
                } icon: {
                    Image(systemName: "mappin")
                }
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText)

                if report.reportType == .lost &&
                    report.status == .active {

                    Label(
                        missingDaysText,
                        systemImage: "clock"
                    )
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.primary)
                }

                if let reward = report.reward,
                   reward > 0,
                   report.status == .active {

                    Text(
                        reward,
                        format: .currency(
                            code: report.currencyCode
                        )
                    )
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.primaryText)
                }
            }
            .padding(12)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
            .strokeBorder(
                Color.primary.opacity(0.06),
                lineWidth: 1
            )
        }
    }

    private var missingDaysText: String {
        switch report.daysMissing {
        case 0:
            return "Perdida hoy"
        case 1:
            return "1 día en búsqueda"
        default:
            return "\(report.daysMissing) días en búsqueda"
        }
    }
}
