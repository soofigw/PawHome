//
//  CreateSightingView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct CreateSightingView: View {

    let report: PetReport

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    @State private var viewModel =
        SightingFormViewModel()

    @State private var showLocationPicker = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isLoadingPhoto = false

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                headerSection

                petSection

                situationSection

                locationSection

                informationSection

                photoSection

                contactSection

                saveButton
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle("Nuevo avistamiento")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {

            ToolbarItem(placement: .cancellationAction) {

                Button("Cancelar") {
                    dismiss()
                }
            }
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
        .onChange(of: selectedPhoto) { _, newValue in

            guard let newValue else {
                return
            }

            Task {
                await loadPhoto(newValue)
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
            "¡Avistamiento registrado!",
            isPresented: $viewModel.showSuccess
        ) {

            Button("Aceptar") {
                dismiss()
            }

        } message: {

            Text(
                "La información se agregó al historial de la mascota en este dispositivo."
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Ayuda a encontrar a \(report.displayName)")
                .font(.system(
                    size: 28,
                    weight: .bold,
                    design: .rounded
                ))

            Text(
                "Comparte información que pueda ayudar durante su búsqueda."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Pet

    private var petSection: some View {

        ReportRowView(report: report)
            .padding(14)
            .background(AppTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
    }

    // MARK: - Situation

    private var situationSection: some View {

        FormSection(
            title: "¿Qué ocurrió?",
            icon: "pawprint.fill"
        ) {

            situationOption(
                title: "Solo la vi",
                subtitle: "Conozco el lugar donde fue vista.",
                icon: "eye.fill",
                selected: !viewModel.isInTemporaryCare
            ) {

                viewModel.isInTemporaryCare = false
            }

            situationOption(
                title: "Está bajo mi resguardo",
                subtitle: "La mascota está temporalmente conmigo.",
                icon: "house.fill",
                selected: viewModel.isInTemporaryCare
            ) {

                viewModel.isInTemporaryCare = true
            }
        }
    }

    private func situationOption(
        title: String,
        subtitle: String,
        icon: String,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 5) {

                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(
                    systemName: selected
                    ? "checkmark.circle.fill"
                    : "circle"
                )
                .foregroundStyle(
                    selected
                    ? AppTheme.primary
                    : Color.gray
                )
            }
            .padding(14)
            .background(
                selected
                ? AppTheme.primary.opacity(0.12)
                : AppTheme.background
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Location

    private var locationSection: some View {

        FormSection(
            title: "Lugar del avistamiento",
            icon: "location.fill"
        ) {

            DatePicker(
                "Fecha y hora",
                selection: $viewModel.date,
                in: ...Date(),
                displayedComponents: [
                    .date,
                    .hourAndMinute
                ]
            )
            .font(.subheadline)

            Divider()

            Button {

                showLocationPicker = true

            } label: {

                HStack(spacing: 12) {

                    Image(systemName: "map.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)

                    VStack(alignment: .leading, spacing: 4) {

                        Text(
                            viewModel.hasLocation
                            ? "Ubicación seleccionada"
                            : "Seleccionar ubicación *"
                        )
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.primaryText)

                        Text(
                            viewModel.address.isEmpty
                            ? "Selecciona un punto o utiliza el GPS"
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
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if viewModel.isInTemporaryCare {

                Text(
                    "Indica dónde encontraste a la mascota. No es necesario compartir tu domicilio."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Information

    private var informationSection: some View {

        FormSection(
            title: "Información adicional",
            icon: "text.alignleft"
        ) {

            Text("Describe lo que ocurrió *")
                .font(.subheadline.weight(.medium))

            TextField(
                "¿Cómo estaba la mascota? ¿Qué sucedió?",
                text: $viewModel.notes,
                axis: .vertical
            )
            .lineLimit(3...6)
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            if !viewModel.isInTemporaryCare {

                Text("¿Hacia dónde se dirigía?")
                    .font(.subheadline.weight(.medium))

                TextField(
                    "Ej. Hacia el parque",
                    text: $viewModel.direction
                )
                .padding(12)
                .background(AppTheme.background)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
        }
    }

    // MARK: - Photo

    private var photoSection: some View {

        FormSection(
            title: "Fotografía (opcional)",
            icon: "photo.fill"
        ) {

            if let data = viewModel.photoData,
               let image = UIImage(data: data) {

                ZStack(alignment: .topTrailing) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )

                    Button {

                        viewModel.photoData = nil
                        selectedPhoto = nil

                    } label: {

                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .shadow(radius: 4)
                    }
                    .padding(8)
                    .disabled(isLoadingPhoto)
                }
            }

            PhotosPicker(
                selection: $selectedPhoto,
                matching: .images
            ) {

                Label(
                    viewModel.photoData == nil
                    ? "Agregar fotografía"
                    : "Cambiar fotografía",
                    systemImage: "photo.badge.plus"
                )
                .font(.subheadline.weight(.semibold))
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
            .disabled(isLoadingPhoto)

            if isLoadingPhoto {
                ProgressView("Cargando fotografía...")
            }
        }
    }

    // MARK: - Contact

    private var contactSection: some View {

        FormSection(
            title: "Información de contacto",
            icon: "phone.fill"
        ) {

            Text(
                viewModel.isInTemporaryCare
                ? "Agrega tus datos para que puedan contactarte."
                : "Puedes proporcionar tus datos si deseas ayudar con más información."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            TextField(
                viewModel.isInTemporaryCare
                ? "Nombre *"
                : "Nombre (opcional)",
                text: $viewModel.contactName
            )
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            HStack(spacing: 12) {

                Text("+52")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primary)

                Divider()
                    .frame(height: 22)

                TextField(
                    viewModel.isInTemporaryCare
                    ? "Teléfono *"
                    : "Teléfono (opcional)",
                    text: $viewModel.phoneNumber
                )
                .keyboardType(.phonePad)
            }
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            if viewModel.isInTemporaryCare ||
                !viewModel.phoneNumber.isEmpty {

                Toggle(
                    "Permitir llamadas",
                    isOn: $viewModel.allowsCalls
                )
                .tint(AppTheme.primary)

                Toggle(
                    "Permitir WhatsApp",
                    isOn: $viewModel.allowsWhatsApp
                )
                .tint(AppTheme.primary)
            }

            Label(
                "Comparte únicamente datos de contacto que desees proporcionar.",
                systemImage: "info.circle"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Save

    private var saveButton: some View {

        VStack(spacing: 10) {

            PrimaryButton(
                title: "Registrar avistamiento",
                icon: "checkmark.circle.fill"
            ) {

                viewModel.saveSighting(
                    for: report,
                    context: modelContext
                )
            }
            .disabled(isLoadingPhoto)

            Text(
                "El avistamiento no finalizará la búsqueda de la mascota."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .padding(.bottom, 12)
    }

    // MARK: - Photo Loading

    @MainActor
    private func loadPhoto(
        _ item: PhotosPickerItem
    ) async {

        isLoadingPhoto = true

        defer {
            isLoadingPhoto = false
        }

        do {

            guard let data = try await item.loadTransferable(
                type: Data.self
            ),
            let image = UIImage(data: data) else {

                viewModel.errorMessage =
                    "No se pudo cargar la fotografía."

                return
            }

            let largestSide = max(
                image.size.width,
                image.size.height
            )

            let scale = min(
                1,
                1600 / largestSide
            )

            let newSize = CGSize(
                width: image.size.width * scale,
                height: image.size.height * scale
            )

            let format = UIGraphicsImageRendererFormat()
            format.scale = 1

            let renderer = UIGraphicsImageRenderer(
                size: newSize,
                format: format
            )

            let resizedImage = renderer.image { _ in

                image.draw(
                    in: CGRect(
                        origin: .zero,
                        size: newSize
                    )
                )
            }

            guard let compressedData = resizedImage.jpegData(
                compressionQuality: 0.75
            ) else {

                viewModel.errorMessage =
                    "No se pudo procesar la fotografía."

                return
            }

            viewModel.photoData = compressedData

        } catch {

            viewModel.errorMessage =
                "No se pudo cargar la fotografía."
        }
    }
}
