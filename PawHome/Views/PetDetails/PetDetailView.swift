//
//  PetDetailView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData

struct PetDetailView: View {

    let report: PetReport

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.openURL)
    private var openURL

    @EnvironmentObject private var locationManager: LocationManager
    @State private var showEditReport = false
    @State private var errorMessage: String?
    @State private var showCreateSighting = false

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                PetPhotoGallery(report: report)

                VStack(alignment: .leading, spacing: 24) {

                    headerSection

                    TimelineView(.periodic(from: .now, by: 60)) { _ in
                        statusSection
                    }

                    petInformationSection

                    descriptionSection

                    if report.reportType == .lost &&
                        report.status == .active &&
                        report.hasAudio {

                        voiceSection
                    }

                    locationSection

                    if report.reportType == .lost {
                        sightingsSection
                    }

                    if report.reportType == .lost,
                       let reward = report.reward,
                       reward > 0,
                       report.status == .active {

                        rewardSection(reward)
                    }

                    if report.status == .active {
                        contactSection
                    }

                    publicationSection
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.bottom, 24)
            }
        }
        .background(AppTheme.background)
        .navigationTitle("Detalles")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItemGroup(placement: .topBarTrailing) {

                if report.isOwnReport {

                    Button {
                        showEditReport = true
                    } label: {
                        Image(systemName: "pencil")
                    }
                    .accessibilityLabel("Editar publicación")
                }

                Button {
                    toggleFavorite()
                } label: {

                    Image(
                        systemName: report.isFavorite
                        ? "heart.fill"
                        : "heart"
                    )
                    .foregroundStyle(
                        report.isFavorite
                        ? Color.red
                        : AppTheme.primary
                    )
                }
                .accessibilityLabel(
                    report.isFavorite
                    ? "Quitar de favoritos"
                    : "Agregar a favoritos"
                )
            }
        }
        .sheet(isPresented: $showEditReport) {

            NavigationStack {

                EditReportView(report: report)
                    .toolbar {

                        ToolbarItem(
                            placement: .cancellationAction
                        ) {
                            Button("Cancelar") {
                                showEditReport = false
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showCreateSighting) {

            NavigationStack {

                CreateSightingView(report: report)
            }
        }
        .alert(
            "Aviso",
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

    // MARK: - Header

    private var headerSection: some View {

        VStack(alignment: .leading, spacing: 10) {

            PetStatusBadge(report: report)

            Text(report.displayName)
                .font(.system(
                    size: 34,
                    weight: .bold,
                    design: .rounded
                ))

            Text(petSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if report.isOwnReport {

                Label(
                    "Mi publicación",
                    systemImage: "person.crop.circle"
                )
                .font(.caption)
                .foregroundStyle(AppTheme.primary)
            }
        }
    }

    private var petSubtitle: String {

        [
            report.species.title,
            report.sex.title,
            report.age
        ]
        .filter { !$0.isEmpty }
        .joined(separator: " · ")
    }

    // MARK: - Status

    private var statusSection: some View {

        Group {

            switch report.status {

            case .reunited:

                statusBanner(
                    title: "¡De vuelta en casa!",
                    subtitle: reunionMessage,
                    icon: "heart.fill",
                    color: AppTheme.reunited
                )

            case .closed:

                statusBanner(
                    title: "Publicación cerrada",
                    subtitle: "Esta publicación ya no está activa.",
                    icon: "archivebox.fill",
                    color: .gray
                )

            case .active:

                VStack(alignment: .leading, spacing: 12) {

                    if report.isCurrentlyInTemporaryCare {

                        statusBanner(
                            title: "Bajo resguardo temporal",
                            subtitle: "El último reporte indica que alguien está cuidando de la mascota. El reencuentro aún no ha sido confirmado.",
                            icon: "house.fill",
                            color: AppTheme.found
                        )

                    } else if report.isCurrentlySighted {

                        statusBanner(
                            title: "Mascota avistada",
                            subtitle: "Se ha reportado su ubicación, pero todavía no se confirma que esté en casa.",
                            icon: "eye.fill",
                            color: AppTheme.sighting
                        )
                    }

                    if report.reportType == .lost {

                        statusBanner(
                            title: missingDaysTitle,
                            subtitle: "Desde su desaparición",
                            icon: "calendar",
                            color: AppTheme.lost
                        )
                    }
                }
            }
        }
    }
    private var missingDaysTitle: String {

        switch report.daysMissing {

        case 0:
            return "Desapareció hoy"

        case 1:
            return "1 día en búsqueda"

        default:
            return "\(report.daysMissing) días en búsqueda"
        }
    }

    private var reunionMessage: String {

        if report.reportType == .found {
            return "La mascota regresó con su familia."
        }

        switch report.daysMissing {

        case 0:
            return "Regresó a casa el mismo día."

        case 1:
            return "Regresó a casa después de 1 día."

        default:
            return "Regresó a casa después de \(report.daysMissing) días."
        }
    }

    private func statusBanner(
        title: String,
        subtitle: String,
        icon: String,
        color: Color
    ) -> some View {

        HStack(alignment: .top, spacing: 14) {

            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.headline)
                    .foregroundStyle(color)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(color.opacity(0.10))
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
    }

    // MARK: - Pet Information

    private var petInformationSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(title: "Información de la mascota")

            LazyVGrid(columns: columns, spacing: 12) {

                PetInformationTile(
                    title: "Especie",
                    value: report.species.title,
                    icon: "pawprint.fill"
                )

                PetInformationTile(
                    title: "Raza",
                    value: report.breed,
                    icon: "tag.fill"
                )

                PetInformationTile(
                    title: "Sexo",
                    value: report.sex.title,
                    icon: "heart"
                )

                PetInformationTile(
                    title: "Tamaño",
                    value: report.size.title,
                    icon: "ruler"
                )

                PetInformationTile(
                    title: "Color",
                    value: report.color,
                    icon: "paintpalette.fill"
                )

                PetInformationTile(
                    title: "Edad",
                    value: report.age,
                    icon: "calendar"
                )
            }
        }
    }

    // MARK: - Description

    private var descriptionSection: some View {

        VStack(alignment: .leading, spacing: 18) {

            informationBlock(
                title: "Descripción",
                value: report.notes,
                icon: "text.alignleft"
            )

            informationBlock(
                title: "Características particulares",
                value: report.distinctiveFeatures,
                icon: "magnifyingglass"
            )

            informationBlock(
                title: "Comportamiento",
                value: report.behavior,
                icon: "pawprint"
            )

            informationBlock(
                title: "Información médica",
                value: report.medicalInformation,
                icon: "cross.case.fill"
            )
        }
    }

    @ViewBuilder
    private func informationBlock(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        if !value.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty {

            VStack(alignment: .leading, spacing: 10) {

                Label(title, systemImage: icon)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primary)

                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
            .padding(16)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
    }

    // MARK: - Location

    private var locationSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(
                title: report.reportType == .lost
                ? "Lugar de desaparición"
                : "Lugar del encuentro"
            )

            PetLocationMap(report: report)
            if report.status == .active {
                distanceSection
            }

            VStack(alignment: .leading, spacing: 16) {

                Label(
                    report.address.isEmpty
                    ? "Ubicación no especificada"
                    : report.address,
                    systemImage: "mappin.circle.fill"
                )
                .font(.subheadline.weight(.medium))

                Divider()

                Label {

                    Text(
                        report.incidentDate,
                        format: .dateTime
                            .day()
                            .month()
                            .year()
                            .hour()
                            .minute()
                    )

                } icon: {
                    Image(systemName: "calendar")
                }
                .font(.subheadline)

                if report.hasActiveSearchArea {

                    Divider()

                    Label(
                        "Radio de búsqueda: \(radiusText)",
                        systemImage: "location.circle"
                    )
                    .font(.subheadline)
                }
            }
            .foregroundStyle(AppTheme.primaryText)
            .padding(16)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
    }

    private var radiusText: String {

        if report.searchRadius >= 1000 {

            return String(
                format: "%.1f km",
                report.searchRadius / 1000
            )
        }

        return "\(Int(report.searchRadius)) m"
    }
    
    // MARK: - Reward

    private func rewardSection(
        _ reward: Double
    ) -> some View {

        HStack(spacing: 16) {

            Image(systemName: "gift.fill")
                .font(.largeTitle)
                .foregroundStyle(AppTheme.accent)

            VStack(alignment: .leading, spacing: 6) {

                Text("Recompensa")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(
                    reward,
                    format: .currency(
                        code: report.currencyCode
                    )
                )
                .font(.title2.bold())

                Text(report.currencyCode)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(18)
        .background(AppTheme.accent.opacity(0.12))
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
    }

    // MARK: - Contacts

    private var contactSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(title: "Información de contacto")

            if report.contacts.isEmpty {

                Text("No hay información de contacto disponible.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

            } else {

                ForEach(report.contacts) { contact in
                    contactCard(contact)
                }
            }
        }
    }

    private func contactCard(
        _ contact: Contact
    ) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack(spacing: 12) {

                Image(
                    systemName: "person.crop.circle.fill"
                )
                .font(.system(size: 42))
                .foregroundStyle(AppTheme.primary)

                VStack(alignment: .leading, spacing: 5) {

                    Text(contact.name)
                        .font(.headline)

                    Text(contact.internationalPhoneNumber)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if contact.isPrimary {

                        Text("Contacto principal")
                            .font(.caption)
                            .foregroundStyle(AppTheme.primary)
                    }
                }
            }

            HStack(spacing: 12) {

                if contact.allowsCalls {

                    contactButton(
                        title: "Llamar",
                        icon: "phone.fill",
                        color: AppTheme.primary
                    ) {
                        openContactURL(contact.callURL)
                    }
                }

                if contact.allowsWhatsApp {

                    contactButton(
                        title: "WhatsApp",
                        icon: "message.fill",
                        color: .green
                    ) {
                        openContactURL(contact.whatsAppURL)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    private func contactButton(
        title: String,
        icon: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(color.opacity(0.12))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Publication Information

    private var publicationSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Divider()

            Text(
                "Fecha de publicación: \(report.createdAt.formatted(date: .abbreviated, time: .omitted))"
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(
                "Última actualización: \(report.updatedAt.formatted(date: .abbreviated, time: .shortened))"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Sightings

    private var sortedSightings: [Sighting] {

        report.sightings.sorted {
            $0.date > $1.date
        }
    }

    private var sightingsSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {

                SectionHeader(title: "Avistamientos")

                Spacer()

                Text("\(report.sightings.count)")
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        AppTheme.primary.opacity(0.12)
                    )
                    .clipShape(Capsule())
            }

            if sortedSightings.isEmpty {

                VStack(spacing: 12) {

                    Image(systemName: "eye.slash")
                        .font(.largeTitle)
                        .foregroundStyle(AppTheme.primary)

                    Text("Sin avistamientos")
                        .font(.subheadline.bold())

                    Text(
                        "Todavía no se han registrado avistamientos de esta mascota."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(AppTheme.cardBackground)
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )

            } else {

                if let latestSighting = sortedSightings.first {

                    HStack(spacing: 10) {

                        Image(systemName: "clock.fill")
                            .foregroundStyle(AppTheme.primary)

                        VStack(alignment: .leading, spacing: 4) {

                            Text("Último avistamiento")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(
                                latestSighting.date,
                                style: .relative
                            )
                            .font(.subheadline.bold())
                        }

                        Spacer()
                    }
                    .padding(14)
                    .background(
                        AppTheme.primary.opacity(0.10)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 14)
                    )
                }

                ForEach(sortedSightings) { sighting in

                    SightingCard(sighting: sighting)
                }
            }

            if report.status == .active {

                PrimaryButton(
                    title: "He visto a esta mascota",
                    icon: "eye.fill"
                ) {

                    showCreateSighting = true
                }
            }
        }
    }

    // MARK: - Actions

    private func toggleFavorite() {

        report.toggleFavorite()

        do {
            try modelContext.save()

        } catch {
            modelContext.rollback()
            errorMessage = "No se pudieron guardar los cambios."
        }
    }

    private func openContactURL(_ url: URL?) {

        guard let url else {
            errorMessage = "El contacto no está disponible."
            return
        }

        openURL(url) { accepted in

            if !accepted {
                errorMessage = "No se pudo abrir la aplicación de contacto."
            }
        }
    }
    
    // MARK: - Distance Information

    private var distanceSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            if let location = locationManager.currentLocation {

                HStack(spacing: 14) {

                    Image(systemName: "location.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(AppTheme.primary)

                    VStack(alignment: .leading, spacing: 5) {

                        Text(
                            DistanceHelper.formatted(
                                DistanceHelper.distance(
                                    from: location,
                                    to: report
                                )
                            )
                        )
                        .font(.title2.bold())

                        Text("De tu ubicación actual")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }

                if DistanceHelper.isWithinSearchRadius(
                    location: location,
                    report: report
                ) {

                    Label(
                        "Estás dentro del radio de búsqueda",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.primary)
                }

            } else {

                Button {

                    locationManager.requestLocation()

                } label: {

                    HStack {

                        if locationManager.isLoading {
                            ProgressView()
                        } else {
                            Image(systemName: "location.fill")
                        }

                        Text("Calcular distancia desde mi ubicación")
                            .font(.subheadline.weight(.medium))

                        Spacer()
                    }
                    .foregroundStyle(AppTheme.primary)
                }
                .buttonStyle(.plain)
                .disabled(locationManager.isLoading)
            }

            if let message = locationManager.errorMessage {

                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.primary.opacity(0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }
    
    // MARK: - Owner Voice

    private var voiceSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            SectionHeader(title: "Voz del dueño")

            if let audioData = report.audioData {

                VoicePlayerView(
                    audioData: audioData,
                    audioDuration: report.audioDuration
                )
                .padding(16)
                .background(AppTheme.cardBackground)
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
            }
        }
    }
}
