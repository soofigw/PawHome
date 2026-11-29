//
//  MapView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

struct MapView: View {
    var body: some View {
        ContentUnavailableView(
            "Mapa de búsqueda",
            systemImage: "map",
            description: Text(
                "Consulta mascotas y avistamientos cerca de ti."
            )
        )
        .navigationTitle("Mapa")
    }
}

#Preview {
    NavigationStack {
        MapView()
    }
}
