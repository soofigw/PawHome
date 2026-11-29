//
//  CreateWelfareReportView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData

struct CreateWelfareReportView: View {

    var initialType: WelfareType = .injured
    var editingReport: WelfareReport? = nil

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    @State private var viewModel =
        WelfareFormViewModel()

    @State private var showLocationPicker = false
    @State private var hasLoadedReport = false

    private var isEditing: Bool {
        editingReport != nil
    }

    // MARK: - Body

    var body: some View {

        @Bindable var viewModel = viewModel

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                headerSection

                safetySection

                situationSection

                descriptionSection

                locationSection

                photosSection

                saveButton
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle(
            isEditing
                ? "Editar reporte"
                : "Nuevo reporte"
        )
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {

            ToolbarItem(placement: .cancellationAction) {

                Button("Cancelar") {
                    dismiss()
                }
            }
        }
        .onAppear {

            guard !hasLoadedReport else {
                return
            }

            if let editingReport {

                viewModel.loadReport(editingReport)

            } else {

                viewModel.type = initialType
            }

            hasLoadedReport = true
        }
        .sheet(isPresented: $showLocationPicker) {

            NavigationStack {

                LocationPickerView(
                    latitude: $viewModel.latitude,
                    longitude: $viewModel.longitude,
                    address: $viewModel.address
                )
            }
        }
        .alert(
            "Revisa la información",
            isPresented: Binding(
                get: {
                    viewModel.errorMessage != nil
                },
                set: {
                    if !$0 {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {

            Button("Aceptar", role: .cancel) {
                viewModel.errorMessage = nil
            }

        } message: {

            Text(viewModel.errorMessage ?? "")
        }
        .alert(
            isEditing
                ? "Cambios guardados"
                : "Reporte guardado",
            isPresented: $viewModel.showSuccess
        ) {

            Button("Aceptar") {
                dismiss()
            }

        } message: {

            Text(
                isEditing
                    ? "La información se actualizó correctamente."
                    : "Tu reporte se guardó en PawHome. Recuerda contactar a las autoridades para solicitar atención."
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(
                isEditing
                    ? "Actualizar reporte"
                    : "Ayuda a un animal"
            )
            .font(.system(
                size: 28,
                weight: .bold,
                design: .rounded
            ))

            Text(
                "Registra la situación y conserva la información necesaria para solicitar ayuda."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Safety Notice

    private var safetySection: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: "exclamationmark.shield.fill")
                .font(.title2)
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 6) {

                Text("Tu seguridad es importante")
                    .font(.subheadline.bold())

                Text(
                    "No te expongas a situaciones peligrosas ni confrontes a posibles agresores. Contacta a las autoridades correspondientes."
                )
                .font(.caption)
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

    // MARK: - Situation

    private var situationSection: some View {

        @Bindable var viewModel = viewModel

        return FormSection(
            title: "Tipo de situación",
            icon: "heart.text.square.fill"
        ) {

            Text("¿Qué sucede con el animal?")
                .font(.subheadline.weight(.medium))

            Picker(
                "Situación",
                selection: $viewModel.type
            ) {

                ForEach(WelfareType.allCases) { type in

                    Text(type.title)
                        .tag(type)
                }
            }
            .pickerStyle(.menu)
            .tint(AppTheme.primary)

            Divider()

            Text("Tipo de animal")
                .font(.subheadline.weight(.medium))

            Picker(
                "Animal",
                selection: $viewModel.species
            ) {

                ForEach(PetSpecies.allCases) { species in

                    Text(species.title)
                        .tag(species)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    // MARK: - Description

    private var descriptionSection: some View {

        @Bindable var viewModel = viewModel

        return FormSection(
            title: "Descripción",
            icon: "text.alignleft"
        ) {

            Text("Describe lo que observaste *")
                .font(.subheadline.weight(.medium))

            TextField(
                "Describe la situación, las condiciones del animal y cualquier referencia importante.",
                text: $viewModel.notes,
                axis: .vertical
            )
            .lineLimit(5...10)
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    // MARK: - Location

    private var locationSection: some View {

        FormSection(
            title: "Ubicación",
            icon: "location.fill"
        ) {

            Button {

                showLocationPicker = true

            } label: {

                HStack(spacing: 12) {

                    Image(systemName: "map.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)

                    VStack(alignment: .leading, spacing: 5) {

                        Text(
                            viewModel.hasLocation
                                ? "Ubicación seleccionada"
                                : "Seleccionar ubicación *"
                        )
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)

                        Text(
                            viewModel.address.isEmpty
                                ? "Utiliza el mapa o tu ubicación actual"
                                : viewModel.address
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundStyle(AppTheme.primary)
                }
                .padding(14)
                .background(
                    AppTheme.primary.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Photos

    private var photosSection: some View {

        @Bindable var viewModel = viewModel

        return FormSection(
            title: "Evidencia fotográfica",
            icon: "camera.fill"
        ) {

            Text(
                "Agrega fotografías únicamente si puedes hacerlo de manera segura."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            PhotoPickerView(
                photos: $viewModel.photos
            )

            Text("Las fotografías son opcionales.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Save

    private var saveButton: some View {

        PrimaryButton(
            title: isEditing
                ? "Guardar cambios"
                : "Guardar reporte",
            icon: "checkmark.circle.fill"
        ) {

            if let editingReport {

                viewModel.updateReport(
                    editingReport,
                    context: modelContext
                )

            } else {

                viewModel.saveReport(
                    context: modelContext
                )
            }
        }
    }
}
