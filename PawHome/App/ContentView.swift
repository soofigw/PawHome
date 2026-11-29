//
//  ContentView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import SwiftUI

enum AppTab: Hashable {
    case home
    case map
    case createReport
    case welfare
    case profile
}

struct ContentView: View {

    @State private var selectedTab: AppTab = .home
    @State private var selectedReportType: ReportType = .lost
    @StateObject private var locationManager = LocationManager()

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
                Label("Publicar", systemImage: "plus.circle.fill")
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
                Label("Perfil", systemImage: "person.crop.circle.fill")
            }
            .tag(AppTab.profile)
        }
        .tint(AppTheme.primary)
        .environmentObject(locationManager)
    }
}
