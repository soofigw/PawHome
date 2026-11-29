//
//  PrimaryButton.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

struct PrimaryButton: View {

    let title: LocalizedStringKey
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(16)
                .foregroundStyle(.white)
                .background(AppTheme.primary)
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
    PrimaryButton(
        title: "Publicar mascota",
        icon: "plus.circle.fill",
        action: {}
    )
    .padding()
}
