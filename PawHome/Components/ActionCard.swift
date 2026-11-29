//
//  ActionCard.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import SwiftUI

struct ActionCard: View {

    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundStyle(color)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)

                Spacer(minLength: 0)
            }
            .frame(
                maxWidth: .infinity,
                minHeight: 135,
                alignment: .topLeading
            )
            .padding(16)
            .background(color.opacity(0.12))
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppTheme.cornerRadius
                )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        ActionCard(
            title: "Perdí mi mascota",
            subtitle: "Crea una alerta de búsqueda",
            icon: "magnifyingglass",
            color: AppTheme.primary,
            action: {}
        )

        ActionCard(
            title: "Encontré una mascota",
            subtitle: "Ayuda a encontrar a su dueño",
            icon: "pawprint.fill",
            color: AppTheme.accent,
            action: {}
        )
    }
    .padding()
}
