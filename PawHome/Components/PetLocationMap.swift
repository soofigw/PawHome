//
//  PetLocationMap.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import MapKit

struct PetLocationMap: View {

    let report: PetReport

    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {

        Map(position: $cameraPosition) {

            if report.reportType == .lost &&
                report.status == .active {

                MapCircle(
                    center: report.coordinate,
                    radius: report.searchRadius
                )
                .foregroundStyle(
                    AppTheme.lost.opacity(0.12)
                )
                .stroke(
                    AppTheme.lost.opacity(0.6),
                    lineWidth: 1.5
                )
            }

            Annotation(
                report.displayName,
                coordinate: report.coordinate,
                anchor: .bottom
            ) {
                PetMapMarker(report: report)
            }
        }
        .mapStyle(.standard)
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .frame(height: 240)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .onAppear {
            updateCamera()
        }
        .onChange(of: report.updatedAt) { _, _ in
            updateCamera()
        }
    }

    private func updateCamera() {

        let distance = report.reportType == .lost &&
            report.status == .active
            ? max(report.searchRadius * 3, 1000)
            : 1000

        cameraPosition = .region(
            MKCoordinateRegion(
                center: report.coordinate,
                latitudinalMeters: distance,
                longitudinalMeters: distance
            )
        )
    }
}
