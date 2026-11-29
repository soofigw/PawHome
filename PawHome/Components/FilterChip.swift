//
//  FilterChip.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct FilterChip: View {

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .foregroundStyle(
                    isSelected
                        ? Color.white
                        : AppTheme.primaryText
                )
                .background(
                    isSelected
                        ? AppTheme.primary
                        : AppTheme.cardBackground
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }
}
