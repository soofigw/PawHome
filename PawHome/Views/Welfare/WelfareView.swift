//
//  WelfareView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

struct WelfareView: View {
    var body: some View {
        ContentUnavailableView(
            "Bienestar animal",
            systemImage: "heart.circle",
            description: Text(
                "Ayuda a los animales que más lo necesitan."
            )
        )
        .navigationTitle("Ayuda")
    }
}

#Preview {
    NavigationStack {
        WelfareView()
    }
}
