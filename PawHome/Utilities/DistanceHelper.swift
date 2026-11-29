//
//  DistanceHelper.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation
import CoreLocation

enum DistanceHelper {

    // MARK: - Distance Calculation

    static func distance(
        from location: CLLocation,
        to report: PetReport
    ) -> CLLocationDistance {

        location.distance(from: report.location)
    }

    // MARK: - Distance Formatting

    static func formatted(
        _ distance: CLLocationDistance
    ) -> String {

        if distance < 1000 {
            return "\(Int(distance.rounded())) m"
        }

        return String(
            format: "%.1f km",
            distance / 1000
        )
    }

    // MARK: - Search Radius

    static func isWithinSearchRadius(
        location: CLLocation,
        report: PetReport
    ) -> Bool {

        guard report.reportType == .lost,
              report.status == .active else {
            return false
        }

        return distance(
            from: location,
            to: report
        ) <= report.searchRadius
    }
}
