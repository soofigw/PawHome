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

        if report.status == .reunited {
            return AppTheme.reunited
        }

        if report.status == .closed {
            return .gray
        }

        if report.isCurrentlyInTemporaryCare {
            return AppTheme.found
        }

        if report.isCurrentlySighted {
            return AppTheme.sighting
        }

        return AppTheme.lost
    }

    private var markerIcon: String {

        if report.status == .reunited {
            return "heart.fill"
        }

        if report.status == .closed {
            return "archivebox.fill"
        }

        if report.isCurrentlyInTemporaryCare {
            return "house.fill"
        }

        if report.isCurrentlySighted {
            return "eye.fill"
        }

        return "pawprint.fill"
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
