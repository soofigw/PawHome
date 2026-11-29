import SwiftUI
import SwiftData

struct HomeView: View {

    // MARK: - Navigation

    @Binding var selectedTab: AppTab
    @Binding var selectedReportType: ReportType

    // MARK: - SwiftData

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \PetReport.createdAt,
        order: .reverse
    )
    private var reports: [PetReport]

    // MARK: - State

    @State private var searchText = ""
    @State private var reportFilter: ReportFilter = .all
    @State private var speciesFilter: SpeciesFilter = .all
    @State private var errorMessage: String?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                headerSection

                searchSection

                quickActionsSection

                welfareSection

                petsSection

                if !reunitedReports.isEmpty {
                    reunionsSection
                }
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 7) {
                    Image(systemName: "pawprint.fill")
                        .foregroundStyle(AppTheme.primary)

                    Text("PawHome")
                        .font(.title2.bold())
                }
            }
        }
        .task {
            loadSampleData()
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

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {

            Label(
                "Torreón, Coahuila",
                systemImage: "location.fill"
            )
            .font(.subheadline)
            .foregroundStyle(AppTheme.primary)

            Text("Cada huellita merece volver a casa.")
                .font(.system(
                    size: 30,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(AppTheme.primaryText)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            Text("Encuentra mascotas y ayuda a tu comunidad.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    // MARK: - Search

    private var searchSection: some View {
        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)

            TextField(
                "Buscar una mascota...",
                text: $searchText
            )
            .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Limpiar búsqueda")
            }
        }
        .padding(15)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        HStack(alignment: .top, spacing: 12) {

            ActionCard(
                title: "Perdí mi mascota",
                subtitle: "Crea una alerta de búsqueda",
                icon: "magnifyingglass",
                color: AppTheme.primary
            ) {
                selectedReportType = .lost
                selectedTab = .createReport
            }

            ActionCard(
                title: "Encontré una mascota",
                subtitle: "Ayuda a encontrar a su dueño",
                icon: "pawprint.fill",
                color: AppTheme.accent
            ) {
                selectedReportType = .found
                selectedTab = .createReport
            }
        }
    }

    // MARK: - Animal Welfare

    private var welfareSection: some View {
        Button {
            selectedTab = .welfare
        } label: {
            HStack(spacing: 14) {

                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 48, height: 48)
                    .background(
                        AppTheme.primary.opacity(0.12)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 14)
                    )

                VStack(alignment: .leading, spacing: 4) {

                    Text("Un animal necesita ayuda")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)

                    Text("Bienestar animal")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.primary)
            }
            .padding(14)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Pet Reports

    private var petsSection: some View {
        VStack(alignment: .leading, spacing: 16) {

            SectionHeader(
                title: "Mascotas en tu comunidad"
            )

            Text(
                "Publicaciones de mascotas perdidas y encontradas"
            )
            .font(.caption)
            .foregroundStyle(AppTheme.secondaryText)

            reportFiltersSection

            speciesFiltersSection

            if filteredReports.isEmpty {

                ContentUnavailableView(
                    "No hay mascotas",
                    systemImage: "pawprint",
                    description: Text(
                        "No encontramos publicaciones con estos filtros."
                    )
                )
                .padding(.vertical, 15)

            } else {

                LazyVGrid(
                    columns: columns,
                    alignment: .leading,
                    spacing: 16
                ) {
                    ForEach(filteredReports) { report in
                        PetCard(report: report)
                    }
                }
            }
        }
    }

    // MARK: - Report Filters

    private var reportFiltersSection: some View {
        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {
            HStack(spacing: 8) {

                ForEach(ReportFilter.allCases) { filter in

                    FilterChip(
                        title: filter.title,
                        isSelected: reportFilter == filter
                    ) {
                        reportFilter = filter
                    }
                }
            }
        }
    }

    // MARK: - Species Filters

    private var speciesFiltersSection: some View {
        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {
            HStack(spacing: 8) {

                ForEach(SpeciesFilter.allCases) { filter in

                    FilterChip(
                        title: filter.title,
                        isSelected: speciesFilter == filter
                    ) {
                        speciesFilter = filter
                    }
                }
            }
        }
    }

    // MARK: - Reunions

    private var reunionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(
                title: "De vuelta en casa"
            )

            Text(
                "Historias que nos recuerdan que cada ayuda cuenta."
            )
            .font(.subheadline)
            .foregroundStyle(AppTheme.secondaryText)

            ForEach(reunitedReports) { report in

                HStack(spacing: 14) {

                    PetPhotoView(report: report)
                        .frame(width: 90, height: 90)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )

                    VStack(alignment: .leading, spacing: 7) {

                        PetStatusBadge(report: report)

                        Text(report.displayName)
                            .font(.headline)

                        if report.reportType == .lost {
                            Text(
                                "Regresó después de \(report.daysMissing) días"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    Image(systemName: "heart.fill")
                        .foregroundStyle(AppTheme.primary)
                }
                .padding(12)
                .background(AppTheme.cardBackground)
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )
            }
        }
    }

    // MARK: - Filtered Reports

    private var filteredReports: [PetReport] {

        reports.filter { report in

            guard report.status == .active else {
                return false
            }

            let matchesReportType: Bool

            switch reportFilter {

            case .all:
                matchesReportType = true

            case .lost:
                matchesReportType = report.reportType == .lost

            case .found:
                matchesReportType = report.reportType == .found
            }

            let matchesSpecies: Bool

            switch speciesFilter {

            case .all:
                matchesSpecies = true

            case .dogs:
                matchesSpecies = report.species == .dog

            case .cats:
                matchesSpecies = report.species == .cat

            case .others:
                matchesSpecies = report.species == .other
            }

            let query = searchText.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            let searchableFields = [
                report.displayName,
                report.breed,
                report.color,
                report.species.title,
                report.address,
                report.distinctiveFeatures,
                report.notes
            ]

            let matchesSearch = query.isEmpty ||
                searchableFields.contains {
                    $0.localizedStandardContains(query)
                }

            return matchesReportType &&
                matchesSpecies &&
                matchesSearch
        }
    }

    // MARK: - Reunited Reports

    private var reunitedReports: [PetReport] {
        reports.filter {
            $0.status == .reunited
        }
    }

    // MARK: - Sample Data

    private func loadSampleData() {
        do {
            try SampleData.seedIfNeeded(
                context: modelContext
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        HomeView(
            selectedTab: .constant(.home),
            selectedReportType: .constant(.lost)
        )
    }
    .modelContainer(
        for: [
            PetReport.self,
            Sighting.self,
            FrequentPlace.self,
            Contact.self,
            WelfareReport.self
        ],
        inMemory: true
    )
}
