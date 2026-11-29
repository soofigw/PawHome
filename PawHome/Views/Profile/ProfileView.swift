//
//  ProfileView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

struct ProfileView: View {
    var body: some View {
        ContentUnavailableView(
            "Mi perfil",
            systemImage: "person.crop.circle",
            description: Text(
                "Administra tus publicaciones, favoritos y alertas."
            )
        )
        .navigationTitle("Perfil")
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
}
