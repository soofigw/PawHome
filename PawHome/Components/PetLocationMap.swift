//
//  PetLocationMap.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import MapKit
import CoreLocation

struct PetLocationMap: View {
    
    let report: PetReport
    
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    // MARK: - Latest Sighting
    
    private var latestSighting: Sighting? {
        report.latestSighting
    }
    
    // MARK: - Body
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            mapSection
            
            legendSection
            
            if let sighting = latestSighting {
                latestSightingInformation(sighting)
            }
        }
        .onAppear {
            fitMap()
        }
        .onChange(of: report.updatedAt) { _, _ in
            fitMap()
        }
    }
    
    // MARK: - Map
    
    private var mapSection: some View {
        
        Map(position: $cameraPosition) {
            
            if report.hasActiveSearchArea {
                
                MapCircle(
                    center: report.searchCenterCoordinate,
                    radius: report.searchRadius
                )
                .foregroundStyle(
                    AppTheme.lost.opacity(0.10)
                )
                .stroke(
                    AppTheme.lost.opacity(0.5),
                    lineWidth: 1.5
                )
            }
            
            // Original reported location
            
            Marker(
                originalLocationTitle,
                systemImage: "pawprint.fill",
                coordinate: report.coordinate
            )
            .tint(originalLocationColor)
            
            // Latest sighting only
            
            if let sighting = latestSighting {
                
                Marker(
                    sighting.isInTemporaryCare
                    ? "Reporte de resguardo"
                    : "Último avistamiento",
                    systemImage: sighting.isInTemporaryCare
                    ? "house.fill"
                    : "eye.fill",
                    coordinate: sighting.coordinate
                )
                .tint(sightingColor(sighting))
            }
        }
        .mapStyle(.standard)
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .frame(height: 280)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .overlay(alignment: .bottomTrailing) {
            
            Button {
                fitMap()
            } label: {
                
                Image(
                    systemName: "arrow.up.left.and.arrow.down.right"
                )
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primary)
                .frame(width: 42, height: 42)
                .background(.regularMaterial)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
            .padding(12)
            .accessibilityLabel(
                "Mostrar todas las ubicaciones"
            )
        }
    }
    
    // MARK: - Original Location
    
    private var originalLocationTitle: String {
        
        report.reportType == .lost
        ? "Lugar de desaparición"
        : "Lugar del encuentro"
    }
    
    private var originalLocationColor: Color {
        
        if report.reportType == .lost {
            return AppTheme.lost
        }
        
        return report.isInTemporaryCare
        ? AppTheme.found
        : AppTheme.sighting
    }
    
    // MARK: - Sighting Color
    
    private func sightingColor(
        _ sighting: Sighting
    ) -> Color {
        
        sighting.isInTemporaryCare
        ? AppTheme.found
        : AppTheme.sighting
    }
    
    // MARK: - Legend
    
    private var legendSection: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            legendItem(
                title: originalLocationTitle,
                color: originalLocationColor
            )
            
            if let sighting = latestSighting {
                
                legendItem(
                    title: sighting.isInTemporaryCare
                    ? "Último reporte de resguardo"
                    : "Último avistamiento",
                    color: sightingColor(sighting)
                )
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 12)
        )
    }
    
    private func legendItem(
        title: String,
        color: Color
    ) -> some View {
        
        HStack(spacing: 8) {
            
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Latest Sighting Information
    
    private func latestSightingInformation(
        _ sighting: Sighting
    ) -> some View {
        
        HStack(alignment: .top, spacing: 12) {
            
            Image(
                systemName: sighting.isInTemporaryCare
                ? "house.fill"
                : "eye.fill"
            )
            .font(.title2)
            .foregroundStyle(
                sightingColor(sighting)
            )
            
            VStack(alignment: .leading, spacing: 6) {
                
                Text(
                    sighting.isInTemporaryCare
                    ? "Último reporte de resguardo"
                    : "Último avistamiento"
                )
                .font(.subheadline.bold())
                .foregroundStyle(
                    sightingColor(sighting)
                )
                
                Text(sighting.address)
                    .font(.subheadline)
                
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
                
                if sighting.isInTemporaryCare {
                    
                    Text(
                        "Ubicación donde fue encontrada. No necesariamente es su ubicación actual."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            sightingColor(sighting).opacity(0.10)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }
    
    // MARK: - Camera
    
    private func fitMap() {
        
        let center = MKMapPoint(
            report.searchCenterCoordinate
        )
        
        let radius = report.hasActiveSearchArea
        ? max(report.searchRadius, 400)
        : 400
        
        let mapRadius = radius *
        MKMapPointsPerMeterAtLatitude(
            report.searchCenterCoordinate.latitude
        )
        
        var mapRect = MKMapRect(
            x: center.x - mapRadius,
            y: center.y - mapRadius,
            width: mapRadius * 2,
            height: mapRadius * 2
        )
        
        let originalPoint = MKMapPoint(
            report.coordinate
        )
        
        let originalRect = MKMapRect(
            x: originalPoint.x,
            y: originalPoint.y,
            width: 1,
            height: 1
        )
        
        mapRect = mapRect.union(originalRect)
        
        if let sighting = latestSighting,
           CLLocationCoordinate2DIsValid(
            sighting.coordinate
           ) {
            
            let point = MKMapPoint(
                sighting.coordinate
            )
            
            let pointRect = MKMapRect(
                x: point.x,
                y: point.y,
                width: 1,
                height: 1
            )
            
            mapRect = mapRect.union(pointRect)
        }
        
        let paddedRect = mapRect.insetBy(
            dx: -mapRect.size.width * 0.20,
            dy: -mapRect.size.height * 0.20
        )
        
        withAnimation {
            cameraPosition = .rect(paddedRect)
        }
    }
    
}
