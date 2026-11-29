//
//  PetInformationTile.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct PetInformationTile: View {

    let title: String
    let value: String
    let icon: String

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            HStack(spacing: 8) {

                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(AppTheme.primary)

                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text(
                value.isEmpty
                ? "No especificado"
                : value
            )
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppTheme.primaryText)
            .lineLimit(4)
            .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(
            maxWidth: .infinity,
            alignment: .topLeading
        )
        .frame(height: 130, alignment: .topLeading)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }
}
