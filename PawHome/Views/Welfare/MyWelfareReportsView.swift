//
//  MyWelfareReportsView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData

struct MyWelfareReportsView: View {

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \WelfareReport.createdAt,
        order: .reverse
    )
    private var reports: [WelfareReport]

    @State private var selectedStatus: WelfareStatus?
    @State private var reportToDelete: WelfareReport?
    @State private var errorMessage: String?

    // MARK: - Filtered Reports

    private var filteredReports: [WelfareReport] {

        guard let selectedStatus else {
            return reports
        }

        return reports.filter {
            $0.status == selectedStatus
        }
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 0) {

            filtersSection
                .padding(.vertical, 14)

            if filteredReports.isEmpty {

                emptySection

            } else {

                reportsSection
            }
        }
        .background(AppTheme.background)
        .navigationTitle("Mis reportes")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Eliminar reporte",
            isPresented: Binding(
                get: { reportToDelete != nil },
                set: {
                    if !$0 {
                        reportToDelete = nil
                    }
                }
            ),
            titleVisibility: .visible,
            presenting: reportToDelete
        ) { report in

            Button("Eliminar", role: .destructive) {

                deleteReport(report)
                reportToDelete = nil
            }

            Button("Cancelar", role: .cancel) {
                reportToDelete = nil
            }

        } message: { _ in

            Text(
                "El reporte se eliminará permanentemente de PawHome."
            )
        }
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

    // MARK: - Filters

    private var filtersSection: some View {

        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {

            HStack(spacing: 8) {

                FilterChip(
                    title: "Todos",
                    isSelected: selectedStatus == nil
                ) {
                    selectedStatus = nil
                }

                ForEach(WelfareStatus.allCases) { status in

                    FilterChip(
                        title: status.title,
                        isSelected: selectedStatus == status
                    ) {
                        selectedStatus = status
                    }
                }
            }
            .padding(.horizontal, AppTheme.padding)
        }
    }

    // MARK: - Reports

    private var reportsSection: some View {

        List {

            ForEach(filteredReports) { report in

                NavigationLink {

                    WelfareDetailView(report: report)

                } label: {

                    WelfareReportCard(report: report)
                }
                .listRowInsets(
                    EdgeInsets(
                        top: 6,
                        leading: AppTheme.padding,
                        bottom: 6,
                        trailing: AppTheme.padding
                    )
                )
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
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
                }
                .contextMenu {

                    Button(role: .destructive) {

                        reportToDelete = report

                    } label: {

                        Label(
                            "Eliminar reporte",
                            systemImage: "trash"
                        )
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    // MARK: - Empty State

    private var emptySection: some View {

        VStack(spacing: 14) {

            Spacer()

            Image(systemName: "clipboard")
                .font(.system(size: 55))
                .foregroundStyle(
                    AppTheme.primary.opacity(0.6)
                )

            Text("Sin reportes")
                .font(.title3.bold())

            Text(
                "No tienes reportes de bienestar animal con este estado."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 30)

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Delete Report

    private func deleteReport(
        _ report: WelfareReport
    ) {

        modelContext.delete(report)

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            errorMessage =
                "No se pudo eliminar el reporte."
        }
    }
}
