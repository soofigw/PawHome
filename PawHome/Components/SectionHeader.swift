//
//  SectionHeader.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

struct SectionHeader: View {

    let title: LocalizedStringKey
    var actionTitle: LocalizedStringKey? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.primaryText)

            Spacer()

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.primary)
                }
            }
        }
    }
}

#Preview {
    SectionHeader(
        title: "Mascotas cerca de ti",
        actionTitle: "Ver todas",
        action: {}
    )
    .padding()
}
