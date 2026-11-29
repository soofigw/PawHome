//
//  MapView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI
import SwiftData
import MapKit
import CoreLocation

struct MapView: View {

    // MARK: - SwiftData

    @Query(
        sort: \PetReport.createdAt,
        order: .reverse
    )
    private var reports: [PetReport]

    // MARK: - Location

    @EnvironmentObject private var locationManager: LocationManager

    // MARK: - State

    @State private var selectedFilter: ReportFilter = .all
    @State private var selectedReport: PetReport?
    @State private var showSearchRadius = true

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: 25.5428,
                longitude: -103.4068
            ),
            span: MKCoordinateSpan(
                latitudeDelta: 0.10,
                longitudeDelta: 0.10
            )
        )
    )

    // MARK: - Body

    var body: some View {

        VStack(spacing: 0) {

            filtersSection

            mapSection

            if let selectedReport,
               filteredReports.contains(where: {
                   $0.id == selectedReport.id
               }) {

                selectedReportSection(selectedReport)
            }
        }
        .background(AppTheme.background)
        .navigationTitle("Mapa")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Button {
                    showSearchRadius.toggle()
                } label: {

                    Image(
                        systemName: showSearchRadius
                        ? "circle.dashed.inset.filled"
                        : "circle.dashed"
                    )
                }
                .accessibilityLabel(
                    showSearchRadius
                    ? "Ocultar radios de búsqueda"
                    : "Mostrar radios de búsqueda"
                )
            }
        }
        .onReceive(locationManager.$currentLocation) { location in

            if let location {
                centerMap(on: location.coordinate)
            }
        }
        .onChange(of: selectedFilter) { _, _ in
            selectedReport = nil
        }
        .alert(
            "Ubicación",
            isPresented: Binding(
                get: {
                    locationManager.errorMessage != nil
                },
                set: {
                    if !$0 {
                        locationManager.errorMessage = nil
                    }
                }
            )
        ) {

            Button("Aceptar", role: .cancel) {
                locationManager.errorMessage = nil
            }

        } message: {
            Text(locationManager.errorMessage ?? "")
        }
    }

    // MARK: - Filters

    private var filtersSection: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 10) {

                ForEach(ReportFilter.allCases) { filter in

                    FilterChip(
                        title: filter.title,
                        isSelected: selectedFilter == filter
                    ) {
                        selectedFilter = filter
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    // MARK: - Map

    private var mapSection: some View {

        Map(position: $cameraPosition) {

            if locationManager.isAuthorized {
                UserAnnotation()
            }

            ForEach(filteredReports) { report in

                if showSearchRadius &&
                    report.hasActiveSearchArea {

                    MapCircle(
                        center: report.searchCenterCoordinate,
                        radius: report.searchRadius
                    )
                    .foregroundStyle(
                        AppTheme.lost.opacity(0.10)
                    )
                    .stroke(
                        AppTheme.lost.opacity(0.55),
                        lineWidth: 1.5
                    )
                }

                Annotation(
                    report.displayName,
                    coordinate: report.searchCenterCoordinate,
                    anchor: .bottom
                ) {

                    Button {

                        withAnimation {
                            selectedReport = report
                        }

                    } label: {

                        PetMapMarker(
                            report: report,
                            isSelected:
                                selectedReport?.id == report.id
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .mapStyle(.standard)
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .overlay(alignment: .topLeading) {

            reportCountBadge
                .padding(14)
        }
        .overlay(alignment: .bottomTrailing) {

            currentLocationButton
                .padding(16)
        }
    }

    // MARK: - Report Count

    private var reportCountBadge: some View {

        Label(
            "\(filteredReports.count) publicaciones",
            systemImage: "pawprint.fill"
        )
        .font(.caption.weight(.semibold))
        .foregroundStyle(AppTheme.primary)
        .padding(12)
        .background(.regularMaterial)
        .clipShape(Capsule())
    }

    // MARK: - Current Location

    private var currentLocationButton: some View {

        Button {

            locationManager.requestLocation()

        } label: {

            Group {

                if locationManager.isLoading {

                    ProgressView()

                } else {

                    Image(systemName: "location.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)
                }
            }
            .frame(width: 50, height: 50)
            .background(.regularMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 15)
            )
            .shadow(
                color: .black.opacity(0.10),
                radius: 5
            )
        }
        .buttonStyle(.plain)
        .disabled(locationManager.isLoading)
        .accessibilityLabel("Mi ubicación")
    }

    private func centerMap(
        on coordinate: CLLocationCoordinate2D
    ) {

        withAnimation {

            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(
                        latitudeDelta: 0.025,
                        longitudeDelta: 0.025
                    )
                )
            )
        }
    }

    // MARK: - Selected Report

    private func selectedReportSection(
        _ report: PetReport
    ) -> some View {

        VStack(spacing: 12) {

            HStack {

                Text("Mascota seleccionada")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button {

                    withAnimation {
                        selectedReport = nil
                    }

                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }

            NavigationLink {

                PetDetailView(report: report)

            } label: {

                HStack {

                    ReportRowView(report: report)

                    Image(systemName: "chevron.right")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(AppTheme.cardBackground)
    }

    // MARK: - Filtered Reports

    private var filteredReports: [PetReport] {

        reports.filter { report in

            guard report.status == .active,
                  CLLocationCoordinate2DIsValid(
                    report.coordinate
                  ) else {
                return false
            }

            switch selectedFilter {

            case .all:
                return true

            case .lost:
                return report.reportType == .lost &&
                    !report.isCurrentlyInTemporaryCare

            case .found:
                return report.reportType == .found ||
                    report.isCurrentlyInTemporaryCare
            }
        }
    }
}
