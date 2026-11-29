//
//  LocationPickerView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import MapKit
import CoreLocation

struct LocationPickerView: View {

    // MARK: - Environment

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - Bindings

    @Binding var latitude: Double?
    @Binding var longitude: Double?
    @Binding var address: String

    // MARK: - Location

    @StateObject private var locationManager = LocationManager()

    // MARK: - State

    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var addressText = ""

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: 25.5428,
                longitude: -103.4068
            ),
            span: MKCoordinateSpan(
                latitudeDelta: 0.06,
                longitudeDelta: 0.06
            )
        )
    )

    // MARK: - Body

    var body: some View {

        VStack(spacing: 0) {

            mapSection

            controlsSection
        }
        .background(AppTheme.background)
        .navigationTitle("Ubicación")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .cancellationAction) {

                Button("Cancelar") {
                    dismiss()
                }
            }
        }
        .onAppear {
            loadExistingLocation()
        }
        .onReceive(
            locationManager.$currentLocation
        ) { location in

            if let location {

                selectedCoordinate = location.coordinate

                centerMap(on: location.coordinate)
            }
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

    // MARK: - Map

    private var mapSection: some View {

        MapReader { proxy in

            Map(position: $cameraPosition) {

                if locationManager.isAuthorized {
                    UserAnnotation()
                }

                if let coordinate = selectedCoordinate {

                    Marker(
                        "Ubicación seleccionada",
                        coordinate: coordinate
                    )
                    .tint(AppTheme.primary)
                }
            }
            .mapControls {
                MapCompass()
                MapScaleView()
            }
            .onTapGesture { position in

                if let coordinate = proxy.convert(
                    position,
                    from: .local
                ) {

                    selectedCoordinate = coordinate
                }
            }
            .overlay(alignment: .bottomTrailing) {

                currentLocationButton
                    .padding(16)
            }
        }
    }

    // MARK: - Current Location Button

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
                color: .black.opacity(0.12),
                radius: 5
            )
        }
        .buttonStyle(.plain)
        .disabled(locationManager.isLoading)
        .accessibilityLabel("Usar mi ubicación actual")
    }

    // MARK: - Controls

    private var controlsSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Label(
                "Selecciona una ubicación",
                systemImage: "mappin.circle.fill"
            )
            .font(.headline)
            .foregroundStyle(AppTheme.primary)

            Text(
                "Toca un punto del mapa o utiliza tu ubicación actual."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Button {

                locationManager.requestLocation()

            } label: {

                HStack(spacing: 12) {

                    if locationManager.isLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "location.fill")
                    }

                    Text(
                        locationManager.isLoading
                        ? "Obteniendo ubicación..."
                        : "Usar mi ubicación actual"
                    )
                    .font(.subheadline.weight(.semibold))

                    Spacer()
                }
                .foregroundStyle(AppTheme.primary)
                .padding(14)
                .background(
                    AppTheme.primary.opacity(0.10)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
            .disabled(locationManager.isLoading)

            TextField(
                "Colonia, calle o referencia",
                text: $addressText
            )
            .padding(12)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            if let coordinate = selectedCoordinate {

                HStack(spacing: 6) {

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.primary)

                    Text("Ubicación seleccionada")
                        .font(.caption)
                        .foregroundStyle(AppTheme.primary)

                    Spacer()
                }

                Text(
                    "\(coordinate.latitude, specifier: "%.5f"), \(coordinate.longitude, specifier: "%.5f")"
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            PrimaryButton(
                title: "Confirmar ubicación",
                icon: "checkmark.circle.fill"
            ) {
                confirmLocation()
            }
            .disabled(!canConfirm)
            .opacity(canConfirm ? 1 : 0.5)
        }
        .padding(AppTheme.padding)
        .background(AppTheme.background)
    }

    // MARK: - Validation

    private var canConfirm: Bool {

        selectedCoordinate != nil &&
        !addressText.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }

    // MARK: - Actions

    private func confirmLocation() {

        guard let coordinate = selectedCoordinate else {
            return
        }

        latitude = coordinate.latitude
        longitude = coordinate.longitude

        address = addressText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        dismiss()
    }

    private func centerMap(
        on coordinate: CLLocationCoordinate2D
    ) {

        withAnimation {

            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(
                        latitudeDelta: 0.015,
                        longitudeDelta: 0.015
                    )
                )
            )
        }
    }

    private func loadExistingLocation() {

        addressText = address

        if let latitude, let longitude {

            let coordinate = CLLocationCoordinate2D(
                latitude: latitude,
                longitude: longitude
            )

            selectedCoordinate = coordinate

            centerMap(on: coordinate)
        }
    }
}
