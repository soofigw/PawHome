//
//  WelfareReportCard.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import UIKit

struct WelfareReportCard: View {

    let report: WelfareReport

    // MARK: - Body

    var body: some View {

        HStack(alignment: .top, spacing: 14) {

            photoSection

            VStack(alignment: .leading, spacing: 8) {

                statusBadge

                Text(report.type.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)

                Text(report.species.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label(
                    report.address,
                    systemImage: "mappin.circle"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)

                Text(
                    report.createdAt,
                    format: .dateTime
                        .day()
                        .month()
                        .year()
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Photo

    private var photoSection: some View {

        ZStack {

            RoundedRectangle(cornerRadius: 12)
                .fill(statusColor.opacity(0.10))

            if let data = report.primaryPhoto,
               let image = UIImage(data: data) {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()

            } else {

                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(statusColor)
            }
        }
        .frame(width: 95, height: 110)
        .clipShape(
            RoundedRectangle(cornerRadius: 12)
        )
    }

    // MARK: - Status Badge

    private var statusBadge: some View {

        HStack(spacing: 5) {

            Image(systemName: statusIcon)

            Text(report.status.title)
        }
        .font(.caption2.bold())
        .foregroundStyle(statusColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            statusColor.opacity(0.12)
        )
        .clipShape(Capsule())
    }

    // MARK: - Status Color

    private var statusColor: Color {

        switch report.status {

        case .pending:
            return AppTheme.sighting

        case .reported:
            return AppTheme.found

        case .resolved:
            return AppTheme.reunited
        }
    }

    // MARK: - Status Icon

    private var statusIcon: String {

        switch report.status {

        case .pending:
            return "clock.fill"

        case .reported:
            return "paperplane.fill"

        case .resolved:
            return "checkmark.circle.fill"
        }
    }
}
