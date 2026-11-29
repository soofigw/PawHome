//
//  ProfileView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI
import SwiftData

struct ProfileView: View {

    @Query(
        sort: \PetReport.createdAt,
        order: .reverse
    )
    private var reports: [PetReport]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                profileHeader

                statisticsSection

                myReportsSection

                communitySection

                aboutSection
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle("Perfil")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        HStack(spacing: 16) {

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 65))
                .foregroundStyle(AppTheme.primary)

            VStack(alignment: .leading, spacing: 5) {

                Text("Mi actividad")
                    .font(.title2.bold())

                Text("Comunidad PawHome")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    // MARK: - Statistics

    private var statisticsSection: some View {
        HStack(spacing: 10) {

            ProfileStatCard(
                title: "Publicaciones",
                value: ownReports.count,
                icon: "doc.text.fill",
                color: AppTheme.primary
            )

            ProfileStatCard(
                title: "En búsqueda",
                value: activeLostReports.count,
                icon: "magnifyingglass",
                color: AppTheme.accent
            )

            ProfileStatCard(
                title: "Reencuentros",
                value: reunitedReports.count,
                icon: "heart.fill",
                color: AppTheme.primary
            )
        }
    }

    // MARK: - My Reports

    private var myReportsSection: some View {
        VStack(alignment: .leading, spacing: 14) {

            SectionHeader(title: "Mis publicaciones")

            if ownReports.isEmpty {

                VStack(spacing: 10) {

                    Image(systemName: "pawprint")
                        .font(.largeTitle)
                        .foregroundStyle(AppTheme.primary)

                    Text("Aún no tienes publicaciones")
                        .font(.subheadline.bold())

                    Text("Tus reportes aparecerán en esta sección.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)

            } else {

                ForEach(Array(ownReports.prefix(3))) { report in

                    NavigationLink {
                        PetDetailView(report: report)
                    } label: {
                        ReportRowView(report: report)
                            .padding(12)
                            .background(AppTheme.cardBackground)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 18)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            NavigationLink {
                MyReportsView()
            } label: {
                Label(
                    "Administrar publicaciones",
                    systemImage: "list.bullet.rectangle"
                )
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(14)
                .foregroundStyle(AppTheme.primary)
                .background(
                    AppTheme.primary.opacity(0.10)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Community

    private var communitySection: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionHeader(title: "Mi comunidad")

            NavigationLink {
                FavoritesView()
            } label: {
                menuRow(
                    title: "Mis favoritos",
                    subtitle: "\(favoriteReports.count) mascotas guardadas",
                    icon: "heart.fill"
                )
            }
            .buttonStyle(.plain)
            
            NavigationLink {

                AlertSettingsView()

            } label: {

                menuRow(
                    title: "Alertas de proximidad",
                    subtitle: "Configura tus notificaciones",
                    icon: "bell.fill"
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(spacing: 10) {

            Image(systemName: "pawprint.fill")
                .font(.title)
                .foregroundStyle(AppTheme.primary)

            Text("PawHome")
                .font(.headline)

            Text("Cada huellita merece volver a casa.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("Versión 1.0")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Reusable Menu Row

    private func menuRow(
        title: String,
        subtitle: String,
        icon: String
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 44, height: 44)
                .background(
                    AppTheme.primary.opacity(0.10)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

            VStack(alignment: .leading, spacing: 4) {

                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Statistics

    private var ownReports: [PetReport] {
        reports.filter {
            $0.isOwnReport
        }
    }

    private var activeLostReports: [PetReport] {
        ownReports.filter {
            $0.reportType == .lost &&
            $0.status == .active
        }
    }

    private var reunitedReports: [PetReport] {
        ownReports.filter {
            $0.status == .reunited
        }
    }

    private var favoriteReports: [PetReport] {
        reports.filter {
            $0.isFavorite
        }
    }
}
