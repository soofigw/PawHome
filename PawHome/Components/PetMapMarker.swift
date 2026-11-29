//
//  PetMapMarker.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct PetMapMarker: View {

    let report: PetReport

    var isSelected = false

    private var markerColor: Color {

        if report.reportType == .lost {
            return AppTheme.lost
        }

        return report.isInTemporaryCare
            ? AppTheme.found
            : AppTheme.sighting
    }

    private var markerIcon: String {

        if report.reportType == .lost {
            return "pawprint.fill"
        }

        return report.isInTemporaryCare
            ? "house.fill"
            : "eye.fill"
    }

    var body: some View {

        VStack(spacing: -5) {

            ZStack {

                Circle()
                    .fill(markerColor)

                Circle()
                    .strokeBorder(.white, lineWidth: 3)

                Image(systemName: markerIcon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(
                width: isSelected ? 52 : 44,
                height: isSelected ? 52 : 44
            )

            Image(systemName: "triangle.fill")
                .font(.system(size: 13))
                .rotationEffect(.degrees(180))
                .foregroundStyle(markerColor)
        }
        .shadow(
            color: .black.opacity(0.18),
            radius: 4,
            y: 2
        )
        .accessibilityLabel(report.displayName)
    }
}
