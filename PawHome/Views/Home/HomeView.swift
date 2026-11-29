import SwiftUI
import SwiftData

struct HomeView: View {
    
    @EnvironmentObject private var locationManager: LocationManager

    @State private var sortByDistance = false
    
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
    @State private var selectedReportFilter: ReportFilter = .all
    @State private var selectedSpeciesFilter: SpeciesFilter = .all
    
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    // MARK: - Body
    
    var body: some View {
        
        ScrollView {
            
            VStack(alignment: .leading, spacing: 24) {
                
                welcomeSection
                
                quickActionsSection
                
                searchSection
                
                reportFiltersSection
                
                speciesFiltersSection

                distanceControlsSection

                reportsSection
                
                reunitedSection
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            
            ToolbarItem(placement: .principal) {
                
                HStack(spacing: 8) {
                    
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
            "Ubicación",
            isPresented: Binding(
                get: {
                    locationManager.errorMessage != nil
                },
                set: {
                    if !$0 {
                        locationManager.errorMessage = nil
                    }
                }
            )
        ) {

            Button("Aceptar", role: .cancel) {
                locationManager.errorMessage = nil
            }

        } message: {
            Text(locationManager.errorMessage ?? "")
        }
    }
    
    // MARK: - Welcome
    
    private var welcomeSection: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            Label(
                "Torreón, Coahuila",
                systemImage: "location.fill"
            )
            .font(.subheadline)
            .foregroundStyle(AppTheme.primary)
            
            Text("Cada huellita merece volver a casa.")
                .font(.system(
                    size: 28,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(AppTheme.primaryText)
            
            Text("Ayudemos juntos a reunir mascotas con sus familias.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            HStack(spacing: 12) {
                
                quickActionCard(
                    title: "Perdí mi mascota",
                    subtitle: "Iniciar búsqueda",
                    icon: "magnifyingglass",
                    color: AppTheme.primary
                ) {
                    
                    selectedReportType = .lost
                    selectedTab = .createReport
                }
                
                quickActionCard(
                    title: "Encontré una mascota",
                    subtitle: "Ayudarla a volver",
                    icon: "pawprint.fill",
                    color: AppTheme.accent
                ) {
                    
                    selectedReportType = .found
                    selectedTab = .createReport
                }
            }
            
            Button {
                
                selectedTab = .welfare
                
            } label: {
                
                HStack(spacing: 14) {
                    
                    Image(systemName: "heart.text.square.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        
                        Text("Bienestar animal")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppTheme.primaryText)
                        
                        Text("Ayuda a una mascota que lo necesita.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.primary)
                }
                .padding(16)
                .background(AppTheme.cardBackground)
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
    
    private func quickActionCard(
        title: String,
        subtitle: String,
        icon: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        
        Button(action: action) {
            
            VStack(alignment: .leading, spacing: 10) {
                
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(color)
                
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(
                maxWidth: .infinity,
                minHeight: 110,
                alignment: .leading
            )
            .padding(16)
            .background(color.opacity(0.12))
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppTheme.cornerRadius
                )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Search
    
    private var searchSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            SectionHeader(title: "Mascotas en la comunidad")
            
            HStack(spacing: 12) {
                
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                
                TextField(
                    "Buscar mascotas...",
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
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
        }
    }
    
    // MARK: - Report Filters
    
    private var reportFiltersSection: some View {
        
        ScrollView(.horizontal, showsIndicators: false) {
            
            HStack(spacing: 8) {
                
                ForEach(ReportFilter.allCases) { filter in
                    
                    FilterChip(
                        title: filter.title,
                        isSelected: selectedReportFilter == filter
                    ) {
                        
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedReportFilter = filter
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Species Filters
    
    private var speciesFiltersSection: some View {
        
        ScrollView(.horizontal, showsIndicators: false) {
            
            HStack(spacing: 8) {
                
                ForEach(SpeciesFilter.allCases) { filter in
                    
                    FilterChip(
                        title: filter.title,
                        isSelected: selectedSpeciesFilter == filter
                    ) {
                        
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedSpeciesFilter = filter
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Active Reports
    
    private var reportsSection: some View {
        
        Group {
            
            if filteredReports.isEmpty {
                
                ContentUnavailableView(
                    "No hay mascotas",
                    systemImage: "pawprint",
                    description: Text(
                        "No encontramos publicaciones con estos filtros."
                    )
                )
                .frame(minHeight: 200)
                
            } else {
                
                LazyVGrid(
                    columns: columns,
                    alignment: .leading,
                    spacing: 16
                ) {
                    
                    ForEach(sortedReports) { report in

                        VStack(alignment: .leading, spacing: 8) {

                            NavigationLink {

                                PetDetailView(report: report)

                            } label: {

                                PetCard(report: report)
                            }
                            .buttonStyle(.plain)

                            if let location = locationManager.currentLocation {

                                DistanceBadge(
                                    report: report,
                                    userLocation: location
                                )
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Reunited Pets
    
    @ViewBuilder
    private var reunitedSection: some View {
        
        if !reunitedReports.isEmpty {
            
            VStack(alignment: .leading, spacing: 16) {
                
                SectionHeader(title: "De vuelta en casa")
                
                Text("Historias que nos recuerdan que cada ayuda cuenta.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                ForEach(reunitedReports) { report in
                    
                    reunitedCard(report: report)
                }
            }
        }
    }
    
    private func reunitedCard(
        report: PetReport
    ) -> some View {
        
        HStack(spacing: 12) {
            
            NavigationLink {
                
                PetDetailView(report: report)
                
            } label: {
                
                HStack(spacing: 14) {
                    
                    PetPhotoView(report: report)
                        .frame(width: 90, height: 90)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        
                        PetStatusBadge(report: report)
                        
                        Text(report.displayName)
                            .font(.headline)
                            .foregroundStyle(AppTheme.primaryText)
                        
                        Text(reunionText(report))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Button {
                
                toggleFavorite(report)
                
            } label: {
                
                Image(
                    systemName: report.isFavorite
                    ? "heart.fill"
                    : "heart"
                )
                .font(.title3)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 36, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                report.isFavorite
                ? "Quitar de favoritos"
                : "Agregar a favoritos"
            )
        }
        .padding(12)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
    }
    
    private func reunionText(
        _ report: PetReport
    ) -> String {
        
        if report.reportType == .found {
            return "Regresó con su familia"
        }
        
        switch report.daysMissing {
            
        case 0:
            return "Regresó el mismo día"
            
        case 1:
            return "Regresó después de 1 día"
            
        default:
            return "Regresó después de \(report.daysMissing) días"
        }
    }
    
    // MARK: - Filtered Reports
    
    private var filteredReports: [PetReport] {
        
        reports.filter { report in
            
            guard report.status == .active else {
                return false
            }
            
            let matchesReportType: Bool
            
            switch selectedReportFilter {

            case .all:
                matchesReportType = true

            case .lost:
                matchesReportType =
                    report.reportType == .lost &&
                    !report.isCurrentlyInTemporaryCare

            case .found:
                matchesReportType =
                    report.reportType == .found ||
                    report.isCurrentlyInTemporaryCare
            }
            
            let matchesSpecies: Bool
            
            switch selectedSpeciesFilter {
                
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
                report.name,
                report.displayName,
                report.species.title,
                report.breed,
                report.color,
                report.address,
                report.distinctiveFeatures,
                report.notes
            ]
            
            let matchesSearch =
            query.isEmpty ||
            searchableFields.contains {
                $0.localizedStandardContains(query)
            }
            
            return matchesReportType &&
            matchesSpecies &&
            matchesSearch
        }
    }
    
    // MARK: - Sorted Reports

    private var sortedReports: [PetReport] {

        guard sortByDistance,
              let location = locationManager.currentLocation else {

            return filteredReports
        }

        return filteredReports.sorted {

            DistanceHelper.distance(
                from: location,
                to: $0
            ) <

            DistanceHelper.distance(
                from: location,
                to: $1
            )
        }
    }
    
    // MARK: - Reunited Reports
    
    private var reunitedReports: [PetReport] {
        
        reports
            .filter {
                $0.status == .reunited
            }
            .sorted {
                ($0.reunitedAt ?? $0.updatedAt) >
                ($1.reunitedAt ?? $1.updatedAt)
            }
    }
    
    // MARK: - Favorites
    
    private func toggleFavorite(_ report: PetReport) {
        
        report.toggleFavorite()
        
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            print("Failed to update favorite: \(error)")
        }
    }
    
    // MARK: - Sample Data
    
    private func loadSampleData() {
        do {
            try SampleData.seedIfNeeded(
                context: modelContext
            )
        } catch {
            print("Failed to load sample data: \(error)")
        }
    }
    
    // MARK: - Distance Controls

    private var distanceControlsSection: some View {

        HStack(spacing: 10) {

            Button {

                locationManager.requestLocation()

            } label: {

                HStack(spacing: 6) {

                    if locationManager.isLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "location.fill")
                    }

                    Text(
                        locationManager.currentLocation == nil
                        ? "Activar ubicación"
                        : "Actualizar ubicación"
                    )
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.primary)
            }
            .buttonStyle(.plain)
            .disabled(locationManager.isLoading)

            Spacer()

            Menu {

                Button {
                    sortByDistance = false
                } label: {
                    Label(
                        "Más recientes",
                        systemImage: "calendar"
                    )
                }

                Button {
                    sortByDistance = true
                } label: {
                    Label(
                        "Más cercanas",
                        systemImage: "location"
                    )
                }
                .disabled(
                    locationManager.currentLocation == nil
                )

            } label: {

                Label(
                    sortByDistance
                    ? "Más cercanas"
                    : "Más recientes",
                    systemImage: "arrow.up.arrow.down"
                )
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.primary)
            }
        }
        .padding(.vertical, 8)
    }
}


