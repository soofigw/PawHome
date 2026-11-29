//
//  PetStatusBadge.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct PetStatusBadge: View {

    let report: PetReport

    private var title: String {
        switch report.status {
        case .reunited:
            return "De vuelta en casa"
        case .closed:
            return "Cerrado"
        case .active:
            return report.reportType == .lost
                ? "En búsqueda"
                : "Encontrada"
        }
    }

    private var color: Color {
        switch report.status {
        case .reunited:
            return AppTheme.reunited
        case .closed:
            return .gray
        case .active:
            return report.reportType == .lost
                ? AppTheme.lost
                : AppTheme.found
        }
    }

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)

            Text(title)
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }
}
