//
//  WelfareView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI
import SwiftData

struct WelfareView: View {

    @Query private var reports: [WelfareReport]

    @State private var selectedType: WelfareType = .injured
    @State private var showCreateReport = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                headerSection

                bannerSection

                categoriesSection

                statisticsSection

                safetySection
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle("Bienestar animal")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreateReport) {

            NavigationStack {

                CreateWelfareReportView(
                    initialType: selectedType
                )
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Bienestar animal")
                .font(.system(
                    size: 30,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(AppTheme.primaryText)

            Label(
                "Torreón, Coahuila",
                systemImage: "location.fill"
            )
            .font(.subheadline)
            .foregroundStyle(AppTheme.primary)

            Text(
                "Juntos podemos ayudar a los animales que más lo necesitan."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Banner

    private var bannerSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Image(systemName: "heart.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.white)

            Text("Ellos también necesitan nuestra ayuda")
                .font(.system(
                    size: 24,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(.white)

            Text(
                "Registra situaciones de abandono, maltrato o animales en peligro."
            )
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.9))

            Button {

                openForm(type: .injured)

            } label: {

                Label(
                    "Crear reporte",
                    systemImage: "plus.circle.fill"
                )
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primary)
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(.white)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.primary)
        .clipShape(
            RoundedRectangle(cornerRadius: 22)
        )
    }

    // MARK: - Categories

    private var categoriesSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(
                title: "¿Qué situación deseas reportar?"
            )

            LazyVGrid(
                columns: columns,
                spacing: 12
            ) {

                ForEach(WelfareType.allCases) { type in

                    categoryCard(type)
                }
            }
        }
    }

    private func categoryCard(
        _ type: WelfareType
    ) -> some View {

        Button {

            openForm(type: type)

        } label: {

            VStack(alignment: .leading, spacing: 12) {

                Image(systemName: categoryIcon(type))
                    .font(.system(size: 23))
                    .foregroundStyle(categoryColor(type))
                    .frame(width: 46, height: 46)
                    .background(
                        categoryColor(type).opacity(0.12)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )

                Text(type.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text(categoryDescription(type))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .frame(height: 155)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Statistics

    private var statisticsSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack {

                SectionHeader(title: "Mis reportes")

                Spacer()

                NavigationLink {

                    MyWelfareReportsView()

                } label: {

                    HStack(spacing: 5) {

                        Text("Ver todos")
                            .font(.subheadline.weight(.medium))

                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                    }
                    .foregroundStyle(AppTheme.primary)
                }
            }

            HStack(spacing: 10) {

                statisticCard(
                    title: "Pendientes",
                    count: reports.filter {
                        $0.status == .pending
                    }.count,
                    color: .orange,
                    icon: "clock.fill"
                )

                statisticCard(
                    title: "Reportados",
                    count: reports.filter {
                        $0.status == .reported
                    }.count,
                    color: AppTheme.found,
                    icon: "paperplane.fill"
                )

                statisticCard(
                    title: "Resueltos",
                    count: reports.filter {
                        $0.status == .resolved
                    }.count,
                    color: AppTheme.reunited,
                    icon: "checkmark.circle.fill"
                )
            }

            Text(
                "Los estados se actualizan manualmente según el seguimiento que realices."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func statisticCard(
        title: String,
        count: Int,
        color: Color,
        icon: String
    ) -> some View {

        VStack(spacing: 9) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text("\(count)")
                .font(.system(
                    size: 25,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(AppTheme.primaryText)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - Safety

    private var safetySection: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: "exclamationmark.shield.fill")
                .font(.title2)
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 6) {

                Text("Actúa de manera segura")
                    .font(.subheadline.bold())

                Text(
                    "No confrontes a posibles agresores ni te acerques a animales que puedan representar un riesgo. Solicita ayuda a las autoridades."
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                Text(
                    "PawHome guarda tus reportes localmente y no sustituye los servicios de emergencia."
                )
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Category Icons

    private func categoryIcon(
        _ type: WelfareType
    ) -> String {

        switch type {

        case .injured:
            return "cross.case.fill"

        case .sick:
            return "heart.text.square.fill"

        case .abandoned:
            return "house.fill"

        case .abuse:
            return "exclamationmark.shield.fill"

        case .danger:
            return "exclamationmark.triangle.fill"

        case .other:
            return "ellipsis.circle.fill"
        }
    }

    // MARK: - Category Colors

    private func categoryColor(
        _ type: WelfareType
    ) -> Color {

        switch type {

        case .injured, .abuse:
            return AppTheme.lost

        case .sick, .danger:
            return AppTheme.sighting

        case .abandoned, .other:
            return AppTheme.primary
        }
    }

    // MARK: - Category Descriptions

    private func categoryDescription(
        _ type: WelfareType
    ) -> String {

        switch type {

        case .injured:
            return "Accidentes o lesiones visibles."

        case .sick:
            return "Signos de enfermedad."

        case .abandoned:
            return "Animales sin cuidado aparente."

        case .abuse:
            return "Situaciones de posible maltrato."

        case .danger:
            return "Situaciones de riesgo."

        case .other:
            return "Otras situaciones de ayuda."
        }
    }

    // MARK: - Actions

    private func openForm(
        type: WelfareType
    ) {

        selectedType = type
        showCreateReport = true
    }
}
