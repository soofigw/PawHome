//
//  FormSection.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct FormSection<Content: View>: View {

    let title: String
    let icon: String

    private let content: Content

    init(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(AppTheme.primary)

            Divider()

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
    }
}

#Preview {
    FormSection(
        title: "Información de la mascota",
        icon: "pawprint.fill"
    ) {
        Text("Nombre")
        Text("Especie")
        Text("Raza")
    }
    .padding()
}
