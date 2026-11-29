//
//  WelfareDetailView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData
import MapKit
import UIKit

struct WelfareDetailView: View {

    let report: WelfareReport

    @Environment(\.modelContext)
    private var modelContext
    @Environment(\.openURL)
    private var openURL

    @State private var showEditReport = false
    @State private var showStatusConfirmation = false
    @State private var errorMessage: String?

    @State private var selectedPhotoIndex = 0
    @State private var showFullscreenPhoto = false

    private var images: [UIImage] {

        report.photos.compactMap {
            UIImage(data: $0)
        }
    }

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                if !images.isEmpty {
                    photosSection
                }

                headerSection

                statusSection

                informationSection

                descriptionSection

                locationSection

                if report.status != .resolved {

                    contactSection
                }

                actionsSection
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle("Detalles del reporte")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Button {
                    showEditReport = true
                } label: {

                    Image(systemName: "pencil")
                        .foregroundStyle(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showEditReport) {

            NavigationStack {

                CreateWelfareReportView(
                    initialType: report.type,
                    editingReport: report
                )
            }
        }
        .fullScreenCover(
            isPresented: $showFullscreenPhoto
        ) {

            FullscreenPhotoView(
                images: images,
                selectedIndex: selectedPhotoIndex
            )
        }
        .confirmationDialog(
            "Actualizar estado",
            isPresented: $showStatusConfirmation,
            titleVisibility: .visible
        ) {

            Button("Confirmar") {
                updateStatus()
            }

            Button("Cancelar", role: .cancel) {}

        } message: {

            Text(statusConfirmationMessage)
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

    // MARK: - Photos

    private var photosSection: some View {

        VStack(spacing: 10) {

            TabView(selection: $selectedPhotoIndex) {

                ForEach(images.indices, id: \.self) { index in

                    Image(uiImage: images[index])
                        .resizable()
                        .scaledToFit()
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                        .background(AppTheme.cardBackground)
                        .contentShape(Rectangle())
                        .onTapGesture {

                            selectedPhotoIndex = index
                            showFullscreenPhoto = true
                        }
                        .tag(index)
                }
            }
            .tabViewStyle(
                .page(
                    indexDisplayMode: images.count > 1
                        ? .always
                        : .never
                )
            )
            .frame(height: 260)
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )

            Label(
                "Toca la fotografía para ampliarla",
                systemImage: "hand.tap"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .onChange(of: images.count) { _, count in

            selectedPhotoIndex = min(
                selectedPhotoIndex,
                max(count - 1, 0)
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(report.type.title)
                .font(.system(
                    size: 30,
                    weight: .bold,
                    design: .rounded
                ))

            Label(
                report.species.title,
                systemImage: "pawprint.fill"
            )
            .font(.subheadline)
            .foregroundStyle(AppTheme.primary)

            Text(
                report.createdAt,
                format: .dateTime
                    .day()
                    .month()
                    .year()
                    .hour()
                    .minute()
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Status

    private var statusSection: some View {

        HStack(alignment: .top, spacing: 14) {

            Image(systemName: statusIcon)
                .font(.system(size: 28))
                .foregroundStyle(statusColor)

            VStack(alignment: .leading, spacing: 6) {

                Text(report.status.title)
                    .font(.headline)
                    .foregroundStyle(statusColor)

                Text(statusDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(statusColor.opacity(0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Information

    private var informationSection: some View {

        FormSection(
            title: "Información del reporte",
            icon: "info.circle.fill"
        ) {

            informationRow(
                title: "Situación",
                value: report.type.title
            )

            Divider()

            informationRow(
                title: "Animal",
                value: report.species.title
            )

            Divider()

            informationRow(
                title: "Estado",
                value: report.status.title
            )

            if let reportedAt = report.reportedAt {

                Divider()

                informationRow(
                    title: "Fecha de reporte",
                    value: reportedAt.formatted(
                        date: .abbreviated,
                        time: .shortened
                    )
                )
            }
        }
    }

    private func informationRow(
        title: String,
        value: String
    ) -> some View {

        HStack(alignment: .top) {

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.medium))
                .multilineTextAlignment(.trailing)
        }
    }

    // MARK: - Description

    private var descriptionSection: some View {

        FormSection(
            title: "Descripción",
            icon: "text.alignleft"
        ) {

            Text(report.notes)
                .font(.subheadline)
                .foregroundStyle(AppTheme.primaryText)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
        }
    }

    // MARK: - Location

    private var locationSection: some View {

        FormSection(
            title: "Ubicación",
            icon: "location.fill"
        ) {

            Map(
                initialPosition: .region(
                    MKCoordinateRegion(
                        center: report.coordinate,
                        latitudinalMeters: 1000,
                        longitudinalMeters: 1000
                    )
                )
            ) {

                Marker(
                    report.type.title,
                    systemImage: "heart.fill",
                    coordinate: report.coordinate
                )
                .tint(statusColor)
            }
            .id(report.updatedAt)
            .frame(height: 230)
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )

            Label(
                report.address,
                systemImage: "mappin.circle.fill"
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Button {

                openInMaps()

            } label: {

                Label(
                    "Abrir en Mapas",
                    systemImage: "arrow.triangle.turn.up.right.diamond"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.primary)
            }
        }
    }
    
    // MARK: - Contact Authorities

    private var contactSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(title: "Solicitar ayuda")

            VStack(alignment: .leading, spacing: 16) {

                HStack(spacing: 12) {

                    Image(systemName: "building.2.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)
                        .frame(width: 48, height: 48)
                        .background(
                            AppTheme.primary.opacity(0.12)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                    VStack(alignment: .leading, spacing: 4) {

                        Text("Atención Ciudadana")
                            .font(.headline)

                        Text("Municipio de Torreón")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }

                Text(
                    "Contacta a las autoridades para solicitar apoyo y atención para este animal."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)

                PrimaryButton(
                    title: "Reportar por WhatsApp",
                    icon: "message.fill"
                ) {

                    contactViaWhatsApp()
                }

                Button {

                    callCitizenService()

                } label: {

                    Label(
                        "Llamar al 073",
                        systemImage: "phone.fill"
                    )
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(
                        AppTheme.primary.opacity(0.10)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }
                .buttonStyle(.plain)

                Divider()

                Label(
                    "Revisa el mensaje antes de enviarlo. Puedes adjuntar las fotografías manualmente desde WhatsApp.",
                    systemImage: "info.circle"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(title: "Seguimiento")

            if report.status == .pending {

                PrimaryButton(
                    title: "Marcar como reportado",
                    icon: "paperplane.fill"
                ) {
                    showStatusConfirmation = true
                }

            } else if report.status == .reported {

                PrimaryButton(
                    title: "Marcar como resuelto",
                    icon: "checkmark.circle.fill"
                ) {
                    showStatusConfirmation = true
                }

            } else {

                Label(
                    "Este reporte ha sido marcado como resuelto.",
                    systemImage: "checkmark.circle.fill"
                )
                .font(.subheadline)
                .foregroundStyle(AppTheme.reunited)
            }

            Text(
                "Los estados son actualizados por ti. PawHome no recibe confirmaciones oficiales de las autoridades."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Status Properties

    private var statusColor: Color {

        switch report.status {

        case .pending:
            return AppTheme.sighting

        case .reported:
            return AppTheme.found

        case .resolved:
            return AppTheme.reunited
        }
    }

    private var statusIcon: String {

        switch report.status {

        case .pending:
            return "clock.fill"

        case .reported:
            return "paperplane.fill"

        case .resolved:
            return "checkmark.circle.fill"
        }
    }

    private var statusDescription: String {

        switch report.status {

        case .pending:
            return "Guardaste el reporte, pero todavía no has confirmado que solicitaste atención."

        case .reported:
            return "Confirmaste que solicitaste atención a las autoridades."

        case .resolved:
            return "Confirmaste que la situación fue atendida."
        }
    }

    private var statusConfirmationMessage: String {

        if report.status == .pending {

            return "¿Confirmas que ya contactaste a una autoridad o servicio de atención animal?"
        }

        return "¿Confirmas que la situación del animal fue atendida?"
    }

    // MARK: - Update Status

    private func updateStatus() {

        switch report.status {

        case .pending:
            report.markAsReported()

        case .reported:
            report.markAsResolved()

        case .resolved:
            return
        }

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            errorMessage =
                "No se pudo actualizar el estado."
        }
    }

    // MARK: - Open Maps

    private func openInMaps() {

        let placemark = MKPlacemark(
            coordinate: report.coordinate
        )

        let mapItem = MKMapItem(
            placemark: placemark
        )

        mapItem.name = report.type.title

        mapItem.openInMaps()
    }
    
    // MARK: - Contact Actions

    private func contactViaWhatsApp() {

        guard let url =
            WelfareContactService.whatsAppURL(
                for: report
            ) else {

            errorMessage =
                "No se pudo generar el mensaje."

            return
        }

        openURL(url) { accepted in

            if !accepted {

                errorMessage =
                    "No se pudo abrir WhatsApp."
            }
        }
    }

    private func callCitizenService() {

        guard let url =
            WelfareContactService.phoneURL else {

            return
        }

        openURL(url) { accepted in

            if !accepted {

                errorMessage =
                    "No se pudo iniciar la llamada."
            }
        }
    }
}
