//
//  ProfileStatCard.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct ProfileStatCard: View {

    let title: String
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text("\(value)")
                .font(.system(
                    size: 28,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(AppTheme.primaryText)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 110)
        .padding(10)
        .background(color.opacity(0.10))
        .clipShape(
            RoundedRectangle(
                cornerRadius: 18
            )
        )
    }
}

#Preview {
    HStack {
        ProfileStatCard(
            title: "Publicaciones",
            value: 3,
            icon: "doc.text.fill",
            color: AppTheme.primary
        )

        ProfileStatCard(
            title: "En búsqueda",
            value: 2,
            icon: "magnifyingglass",
            color: AppTheme.accent
        )

        ProfileStatCard(
            title: "Reencuentros",
            value: 1,
            icon: "heart.fill",
            color: AppTheme.primary
        )
    }
    .padding()
}
