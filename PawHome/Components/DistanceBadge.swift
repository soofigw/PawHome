//
//  DistanceBadge.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import CoreLocation

struct DistanceBadge: View {

    let report: PetReport
    let userLocation: CLLocation

    private var distance: CLLocationDistance {
        DistanceHelper.distance(
            from: userLocation,
            to: report
        )
    }

    private var isNearby: Bool {
        DistanceHelper.isWithinSearchRadius(
            location: userLocation,
            report: report
        )
    }

    var body: some View {

        HStack(spacing: 5) {

            Image(
                systemName: isNearby
                ? "location.fill"
                : "location"
            )

            Text(
                DistanceHelper.formatted(distance)
            )

            Text("de ti")
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(
            isNearby
            ? AppTheme.primary
            : Color.secondary
        )
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            AppTheme.primary.opacity(
                isNearby ? 0.15 : 0.05
            )
        )
        .clipShape(Capsule())
    }
}
