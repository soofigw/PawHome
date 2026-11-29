//
//  LocationManager.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation
import CoreLocation
import Combine

final class LocationManager: NSObject,
                             ObservableObject,
                             CLLocationManagerDelegate {

    // MARK: - Properties

    private let manager = CLLocationManager()
    private var isTrackingEnabled = false

    @Published private(set) var currentLocation: CLLocation?

    @Published private(set) var authorizationStatus:
        CLAuthorizationStatus = .notDetermined

    @Published private(set) var isLoading = false

    @Published var errorMessage: String?

    // MARK: - Initialization

    override init() {
        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest

        authorizationStatus = manager.authorizationStatus
    }

    // MARK: - Authorization

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse ||
        authorizationStatus == .authorizedAlways
    }

    var isDenied: Bool {
        authorizationStatus == .denied ||
        authorizationStatus == .restricted
    }

    func requestLocation() {

        errorMessage = nil

        switch manager.authorizationStatus {

        case .notDetermined:
            isLoading = true
            manager.requestWhenInUseAuthorization()

        case .authorizedWhenInUse, .authorizedAlways:
            isLoading = true
            manager.requestLocation()

        case .denied, .restricted:
            isLoading = false
            errorMessage = "Permite el acceso a tu ubicación desde Configuración."

        @unknown default:
            isLoading = false
            errorMessage = "No se pudo acceder a tu ubicación."
        }
    }

    // MARK: - Location Updates

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {

        currentLocation = locations.last
        isLoading = false
        errorMessage = nil
    }

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {

        authorizationStatus = manager.authorizationStatus

        if isAuthorized && isLoading {
            manager.requestLocation()

        } else if isDenied {
            isLoading = false
            errorMessage = "No tenemos permiso para acceder a tu ubicación."
        }
        if isAuthorized && isTrackingEnabled {

            manager.startUpdatingLocation()

        } else if isDenied {

            manager.stopUpdatingLocation()
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {

        isLoading = false
        errorMessage = "No se pudo obtener tu ubicación. Intenta nuevamente."

        print("Location error: \(error.localizedDescription)")
    }
    
    // MARK: - Automatic Location Tracking

    func startTracking() {

        isTrackingEnabled = true

        guard isAuthorized else {
            return
        }

        manager.desiredAccuracy =
            kCLLocationAccuracyNearestTenMeters

        manager.distanceFilter = 50

        manager.startUpdatingLocation()
    }

    func stopTracking() {

        isTrackingEnabled = false

        manager.stopUpdatingLocation()
    }
}


