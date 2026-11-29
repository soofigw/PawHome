//
//  ContentView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import SwiftUI
import SwiftData
import CoreLocation

enum AppTab: Hashable {

    case home
    case map
    case createReport
    case welfare
    case profile
}

struct ContentView: View {
    
    @Environment(\.scenePhase)
    private var scenePhase

    // MARK: - Navigation

    @State private var selectedTab: AppTab = .home

    @State private var selectedReportType: ReportType = .lost
    

    // MARK: - Location

    @StateObject private var locationManager =
        LocationManager()

    // MARK: - SwiftData

    @Query private var reports: [PetReport]

    // MARK: - Alert Preferences

    @AppStorage("proximityAlertsEnabled")
    private var alertsEnabled = false

    @AppStorage("includeDemoAlerts")
    private var includeDemoAlerts = false

    // MARK: - Body

    var body: some View {

        TabView(selection: $selectedTab) {

            // MARK: - Home

            NavigationStack {

                HomeView(
                    selectedTab: $selectedTab,
                    selectedReportType: $selectedReportType
                )
            }
            .tabItem {
                Label("Inicio", systemImage: "house.fill")
            }
            .tag(AppTab.home)

            // MARK: - Map

            NavigationStack {

                MapView()
            }
            .tabItem {
                Label("Mapa", systemImage: "map.fill")
            }
            .tag(AppTab.map)

            // MARK: - Create Report

            NavigationStack {

                CreateReportView(
                    selectedReportType: $selectedReportType,
                    selectedTab: $selectedTab
                )
            }
            .tabItem {
                Label(
                    "Publicar",
                    systemImage: "plus.circle.fill"
                )
            }
            .tag(AppTab.createReport)

            // MARK: - Animal Welfare

            NavigationStack {

                WelfareView()
            }
            .tabItem {
                Label("Ayuda", systemImage: "heart.fill")
            }
            .tag(AppTab.welfare)

            // MARK: - Profile

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label(
                    "Perfil",
                    systemImage: "person.crop.circle.fill"
                )
            }
            .tag(AppTab.profile)
        }
        .tint(AppTheme.primary)
        .environmentObject(locationManager)
        .onReceive(
            locationManager.$currentLocation
        ) { location in

            guard let location else {
                return
            }

            Task {
                await checkProximityAlerts(
                    location: location
                )
            }
        }
        .onAppear {
            updateLocationTracking()
        }
        .onChange(of: alertsEnabled) { _, _ in
            updateLocationTracking()
        }
        .onChange(of: includeDemoAlerts) { _, _ in
            updateLocationTracking()
        }
        .onChange(of: scenePhase) { _, _ in
            updateLocationTracking()
        }
    }

    // MARK: - Proximity Alerts

    private func checkProximityAlerts(
        location: CLLocation
    ) async {

        await ProximityAlertManager.shared
            .checkNearbyPets(
                location: location,
                reports: reports,
                enabled: alertsEnabled,
                includeDemoReports: includeDemoAlerts
            )
    }
    
    // MARK: - Automatic Tracking

    private func updateLocationTracking() {

        if alertsEnabled &&
            includeDemoAlerts &&
            scenePhase == .active {

            locationManager.startTracking()

        } else {

            locationManager.stopTracking()
        }
    }
}
