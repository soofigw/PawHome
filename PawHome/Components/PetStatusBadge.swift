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
            return "Cerrada"

        case .active:

            if report.isCurrentlyInTemporaryCare {
                return "Bajo resguardo"
            }

            if report.isCurrentlySighted {
                return "Avistada"
            }

            return "En búsqueda"
        }
    }

    private var color: Color {

        switch report.status {

        case .reunited:
            return AppTheme.reunited

        case .closed:
            return .gray

        case .active:

            if report.isCurrentlyInTemporaryCare {
                return AppTheme.found
            }

            if report.isCurrentlySighted {
                return AppTheme.sighting
            }

            return AppTheme.lost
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
