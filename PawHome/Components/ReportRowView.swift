//
//  ReportRowView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct ReportRowView: View {

    let report: PetReport

    var body: some View {
        HStack(alignment: .center, spacing: 14) {

            PetPhotoView(report: report)
                .frame(width: 85, height: 90)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 14
                    )
                )

            VStack(alignment: .leading, spacing: 6) {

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
                .foregroundStyle(.secondary)

                if report.reportType == .lost &&
                    report.status == .active {

                    Text(missingDaysText)
                        .font(.caption)
                        .foregroundStyle(AppTheme.primary)

                } else {

                    Text(
                        report.incidentDate,
                        format: .dateTime.day().month().year()
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 5)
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
