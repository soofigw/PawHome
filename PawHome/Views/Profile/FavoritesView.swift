//
//  FavoritesView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData

struct FavoritesView: View {

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \PetReport.createdAt,
        order: .reverse
    )
    private var reports: [PetReport]

    @State private var showError = false

    var body: some View {
        Group {

            if favoriteReports.isEmpty {

                ContentUnavailableView(
                    "Aún no tienes favoritos",
                    systemImage: "heart",
                    description: Text(
                        "Guarda mascotas para dar seguimiento a su búsqueda."
                    )
                )

            } else {

                List {
                    ForEach(favoriteReports) { report in

                        HStack {

                            NavigationLink {
                                PetDetailView(report: report)
                            } label: {
                                ReportRowView(report: report)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            Button {
                                removeFavorite(report)
                            } label: {
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(.red)
                                    .font(.title3)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(
                                "Quitar de favoritos"
                            )
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                removeFavorite(report)
                            } label: {
                                Label(
                                    "Quitar",
                                    systemImage: "heart.slash"
                                )
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Mis favoritos")
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            "No se pudieron guardar los cambios",
            isPresented: $showError
        ) {
            Button("Aceptar", role: .cancel) {}
        }
    }

    private var favoriteReports: [PetReport] {
        reports.filter {
            $0.isFavorite
        }
    }

    private func removeFavorite(_ report: PetReport) {
        report.toggleFavorite()

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            showError = true
        }
    }
}
