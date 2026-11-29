//
//  MyReportsView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData

struct MyReportsView: View {

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \PetReport.createdAt,
        order: .reverse
    )
    private var reports: [PetReport]

    @State private var reportToEdit: PetReport?
    @State private var reportToDelete: PetReport?
    @State private var reportToReunite: PetReport?
    @State private var selectedStatus: ReportStatus?
    @State private var errorMessage: String?

    var body: some View {

        VStack(spacing: 12) {

            filtersSection

            if filteredReports.isEmpty {

                ContentUnavailableView(
                    "No hay publicaciones",
                    systemImage: "pawprint",
                    description: Text(
                        "Tus publicaciones aparecerán aquí."
                    )
                )

            } else {

                List {
                    ForEach(filteredReports) { report in

                        reportRow(report)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Mis publicaciones")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - Edit Sheet

        .sheet(item: $reportToEdit) { report in

            NavigationStack {

                EditReportView(report: report)
                    .toolbar {

                        ToolbarItem(
                            placement: .cancellationAction
                        ) {
                            Button("Cancelar") {
                                reportToEdit = nil
                            }
                        }
                    }
            }
        }

        // MARK: - Delete Confirmation

        .alert(
            "Eliminar publicación",
            isPresented: Binding(
                get: { reportToDelete != nil },
                set: {
                    if !$0 {
                        reportToDelete = nil
                    }
                }
            ),
            presenting: reportToDelete
        ) { report in

            Button("Cancelar", role: .cancel) {
                reportToDelete = nil
            }

            Button("Eliminar", role: .destructive) {
                deleteReport(report)
                reportToDelete = nil
            }

        } message: { report in

            Text(
                "Se eliminará la publicación de \(report.displayName) y sus datos asociados."
            )
        }

        // MARK: - Reunion Confirmation

        .alert(
            "¿Ya está en casa?",
            isPresented: Binding(
                get: { reportToReunite != nil },
                set: {
                    if !$0 {
                        reportToReunite = nil
                    }
                }
            ),
            presenting: reportToReunite
        ) { report in

            Button("Cancelar", role: .cancel) {
                reportToReunite = nil
            }

            Button("Confirmar reencuentro") {
                markAsReunited(report)
                reportToReunite = nil
            }

        } message: { report in

            Text(
                "Confirma únicamente si \(report.displayName) ya regresó con su familia. Se finalizará la búsqueda."
            )
        }

        // MARK: - Error Alert

        .alert(
            "Error",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: {
                    if !$0 {
                        errorMessage = nil
                    }
                }
            )
        ) {

            Button("Aceptar", role: .cancel) {
                errorMessage = nil
            }

        } message: {

            Text(errorMessage ?? "")
        }
    }

    // MARK: - Report Row

    private func reportRow(
        _ report: PetReport
    ) -> some View {

        HStack(spacing: 10) {

            NavigationLink {
                PetDetailView(report: report)
            } label: {
                ReportRowView(report: report)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Menu {

                Button {
                    reportToEdit = report
                } label: {
                    Label(
                        "Editar publicación",
                        systemImage: "pencil"
                    )
                }

                if report.status == .active {

                    Button {
                        reportToReunite = report
                    } label: {
                        Label(
                            "Ya está en casa",
                            systemImage: "heart.fill"
                        )
                    }

                    Button {
                        closeReport(report)
                    } label: {
                        Label(
                            "Cerrar publicación",
                            systemImage: "archivebox"
                        )
                    }

                } else {

                    Button {
                        reopenReport(report)
                    } label: {
                        Label(
                            "Reabrir publicación",
                            systemImage: "arrow.counterclockwise"
                        )
                    }
                }

                Button(role: .destructive) {
                    reportToDelete = report
                } label: {
                    Label(
                        "Eliminar publicación",
                        systemImage: "trash"
                    )
                }

            } label: {

                Image(systemName: "ellipsis.circle")
                    .font(.title2)
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.borderless)
        }

        // MARK: - Trailing Swipe

        .swipeActions(
            edge: .trailing,
            allowsFullSwipe: false
        ) {

            Button(role: .destructive) {
                reportToDelete = report
            } label: {
                Label(
                    "Eliminar",
                    systemImage: "trash"
                )
            }

            if report.status == .active {

                Button {
                    reportToReunite = report
                } label: {
                    Label(
                        "Ya está en casa",
                        systemImage: "heart.fill"
                    )
                }
                .tint(AppTheme.primary)
            }
        }

        // MARK: - Leading Swipe

        .swipeActions(
            edge: .leading,
            allowsFullSwipe: false
        ) {

            Button {
                reportToEdit = report
            } label: {
                Label(
                    "Editar",
                    systemImage: "pencil"
                )
            }
            .tint(.blue)

            if report.status == .active {

                Button {
                    closeReport(report)
                } label: {
                    Label(
                        "Cerrar",
                        systemImage: "archivebox"
                    )
                }
                .tint(.orange)

            } else {

                Button {
                    reopenReport(report)
                } label: {
                    Label(
                        "Reabrir",
                        systemImage: "arrow.counterclockwise"
                    )
                }
                .tint(AppTheme.primary)
            }
        }

        // MARK: - Context Menu

        .contextMenu {

            Button {
                reportToEdit = report
            } label: {
                Label(
                    "Editar publicación",
                    systemImage: "pencil"
                )
            }

            if report.status == .active {

                Button {
                    reportToReunite = report
                } label: {
                    Label(
                        "Ya está en casa",
                        systemImage: "heart.fill"
                    )
                }

                Button {
                    closeReport(report)
                } label: {
                    Label(
                        "Cerrar publicación",
                        systemImage: "archivebox"
                    )
                }

            } else {

                Button {
                    reopenReport(report)
                } label: {
                    Label(
                        "Reabrir publicación",
                        systemImage: "arrow.counterclockwise"
                    )
                }
            }

            Button(role: .destructive) {
                reportToDelete = report
            } label: {
                Label(
                    "Eliminar publicación",
                    systemImage: "trash"
                )
            }
        }
    }

    // MARK: - Filters

    private var filtersSection: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 8) {

                FilterChip(
                    title: "Todas",
                    isSelected: selectedStatus == nil
                ) {
                    selectedStatus = nil
                }

                ForEach(ReportStatus.allCases) { status in

                    FilterChip(
                        title: status.title,
                        isSelected: selectedStatus == status
                    ) {
                        selectedStatus = status
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Filtered Reports

    private var filteredReports: [PetReport] {

        reports.filter { report in

            guard report.isOwnReport else {
                return false
            }

            if let selectedStatus {
                return report.status == selectedStatus
            }

            return true
        }
    }

    // MARK: - Report Actions

    private func markAsReunited(_ report: PetReport) {

        report.markAsReunited()
        saveChanges()
    }

    private func closeReport(_ report: PetReport) {

        report.closeReport()
        saveChanges()
    }

    private func reopenReport(_ report: PetReport) {

        report.reopenReport()
        saveChanges()
    }

    private func deleteReport(_ report: PetReport) {

        modelContext.delete(report)
        saveChanges()
    }

    private func saveChanges() {

        do {
            try modelContext.save()

        } catch {
            modelContext.rollback()
            errorMessage = "No se pudieron guardar los cambios."
        }
    }
}
