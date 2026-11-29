//
//  CreateReportView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

struct CreateReportView: View {
    var body: some View {
        ContentUnavailableView(
            "Nueva publicación",
            systemImage: "plus.circle",
            description: Text(
                "Reporta una mascota perdida o encontrada."
            )
        )
        .navigationTitle("Publicar")
    }
}

#Preview {
    NavigationStack {
        CreateReportView()
    }
}
