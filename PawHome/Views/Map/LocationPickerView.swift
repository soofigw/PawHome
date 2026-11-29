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

    @Environment(\.dismiss)
    private var dismiss

    @Binding var latitude: Double?
    @Binding var longitude: Double?
    @Binding var address: String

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

    var body: some View {
        VStack(spacing: 0) {

            MapReader { proxy in

                Map(position: $cameraPosition) {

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
            }

            VStack(alignment: .leading, spacing: 16) {

                Label(
                    "Selecciona una ubicación",
                    systemImage: "mappin.circle.fill"
                )
                .font(.headline)
                .foregroundStyle(AppTheme.primary)

                Text("Toca un punto del mapa para marcar la ubicación.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField(
                    "Colonia, calle o referencia",
                    text: $addressText
                )
                .textFieldStyle(.roundedBorder)

                if let coordinate = selectedCoordinate {

                    Text(
                        "Latitud: \(coordinate.latitude, specifier: "%.5f")"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Text(
                        "Longitud: \(coordinate.longitude, specifier: "%.5f")"
                    )
                    .font(.caption)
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
            .padding(20)
            .background(AppTheme.background)
        }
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
    }

    private var canConfirm: Bool {
        selectedCoordinate != nil &&
        !addressText.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }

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

    private func loadExistingLocation() {

        addressText = address

        if let latitude, let longitude {

            let coordinate = CLLocationCoordinate2D(
                latitude: latitude,
                longitude: longitude
            )

            selectedCoordinate = coordinate

            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(
                        latitudeDelta: 0.02,
                        longitudeDelta: 0.02
                    )
                )
            )
        }
    }
}
