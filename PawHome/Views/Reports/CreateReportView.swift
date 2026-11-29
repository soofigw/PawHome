//
//  CreateReportView.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI
import SwiftData

struct CreateReportView: View {
    
    // MARK: - Edit Mode

    var editingReport: PetReport? = nil

    @Environment(\.dismiss)
    private var dismiss

    @State private var hasLoadedReport = false

    private var isEditing: Bool {
        editingReport != nil
    }

    // MARK: - Navigation

    @Binding var selectedReportType: ReportType
    @Binding var selectedTab: AppTab

    // MARK: - SwiftData

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - State

    @State private var viewModel = ReportFormViewModel()
    @State private var showLocationPicker = false

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                headerSection

                if !isEditing {
                    reportTypeSection
                }

                informationBanner

                photosSection

                petInformationSection

                descriptionSection
                if viewModel.reportType == .lost {

                    voiceSection
                }

                locationSection

                if viewModel.isLostReport {
                    rewardSection
                } else {
                    temporaryCareSection
                }

                contactSection

                publishButton
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background)
        .navigationTitle(
            isEditing ? "Editar publicación" : "Publicar"
        )
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            if let editingReport {
                if !hasLoadedReport {
                    viewModel.loadReport(editingReport)
                    hasLoadedReport = true
                }
            } else {
                viewModel.reportType = selectedReportType
            }
        }
        .onChange(of: selectedReportType) { _, newValue in
            if !isEditing {
                viewModel.reportType = newValue
            }
        }
        .onChange(of: viewModel.reportType) { _, newValue in
            if !isEditing {
                selectedReportType = newValue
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
        .alert(
            "Revisa tu publicación",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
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
                ? "¡Cambios guardados!"
                : "¡Publicación guardada!",
            isPresented: $viewModel.showSuccess
        ) {
            Button(isEditing ? "Aceptar" : "Ir al inicio") {

                if isEditing {
                    dismiss()
                } else {
                    viewModel.reset()
                    selectedTab = .home
                }
            }
        } message: {
            Text(
                isEditing
                    ? "La publicación se actualizó correctamente."
                    : "La información de la mascota se guardó correctamente en este dispositivo."
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(
                isEditing
                    ? "Editar publicación"
                    : "Nueva publicación"
            )
            .font(.system(
                size: 30,
                weight: .bold,
                design: .rounded
            ))

            Text(
                isEditing
                    ? "Actualiza la información de la mascota."
                    : "Cuéntanos sobre la mascota y ayuda a que regrese a casa."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Report Type

    private var reportTypeSection: some View {

        Picker(
            "Tipo de publicación",
            selection: $viewModel.reportType
        ) {

            Text("Perdí mi mascota")
                .tag(ReportType.lost)

            Text("Encontré una")
                .tag(ReportType.found)
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Information Banner

    private var informationBanner: some View {

        HStack(alignment: .top, spacing: 14) {

            Image(
                systemName: viewModel.isLostReport
                    ? "magnifyingglass"
                    : "pawprint.fill"
            )
            .font(.title)
            .foregroundStyle(bannerColor)

            VStack(alignment: .leading, spacing: 6) {

                Text(
                    viewModel.isLostReport
                    ? "Ayudemos a encontrarla"
                    : "Ayúdala a volver a casa"
                )
                .font(.headline)

                Text(
                    viewModel.isLostReport
                    ? "Comparte información que facilite su búsqueda."
                    : "Describe a la mascota para localizar a su familia."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(bannerColor.opacity(0.12))
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
    }

    private var bannerColor: Color {
        viewModel.isLostReport
            ? AppTheme.primary
            : AppTheme.accent
    }

    // MARK: - Photos

    private var photosSection: some View {

        FormSection(
            title: "Fotografías",
            icon: "photo.on.rectangle"
        ) {

            Text("Agrega al menos una fotografía clara de la mascota.")
                .font(.caption)
                .foregroundStyle(.secondary)

            PhotoPickerView(
                photos: $viewModel.photos
            )
        }
    }

    // MARK: - Pet Information

    private var petInformationSection: some View {

        FormSection(
            title: "Información de la mascota",
            icon: "pawprint.fill"
        ) {

            formField(
                title: viewModel.isLostReport
                    ? "Nombre *"
                    : "Nombre (si lo conoces)",
                placeholder: "Ej. Luna",
                text: $viewModel.name
            )

            Divider()

            HStack {

                Text("Especie")
                    .font(.subheadline.weight(.medium))

                Spacer()

                Picker(
                    "Especie",
                    selection: $viewModel.species
                ) {
                    ForEach(PetSpecies.allCases) { species in
                        Text(species.title)
                            .tag(species)
                    }
                }
                .labelsHidden()
            }

            Divider()

            formField(
                title: "Raza",
                placeholder: "Ej. Golden Retriever",
                text: $viewModel.breed
            )

            formField(
                title: "Color *",
                placeholder: "Ej. Café y blanco",
                text: $viewModel.color
            )

            formField(
                title: "Edad aproximada",
                placeholder: "Ej. 3 años",
                text: $viewModel.age
            )

            Divider()

            HStack {

                Text("Sexo")
                    .font(.subheadline.weight(.medium))

                Spacer()

                Picker(
                    "Sexo",
                    selection: $viewModel.sex
                ) {
                    ForEach(PetSex.allCases) { sex in
                        Text(sex.title)
                            .tag(sex)
                    }
                }
                .labelsHidden()
            }

            Divider()

            HStack {

                Text("Tamaño")
                    .font(.subheadline.weight(.medium))

                Spacer()

                Picker(
                    "Tamaño",
                    selection: $viewModel.size
                ) {
                    ForEach(PetSize.allCases) { size in
                        Text(size.title)
                            .tag(size)
                    }
                }
                .labelsHidden()
            }
        }
    }

    // MARK: - Description

    private var descriptionSection: some View {

        FormSection(
            title: "Descripción",
            icon: "text.alignleft"
        ) {

            multilineField(
                title: "¿Qué ocurrió? *",
                placeholder: viewModel.isLostReport
                    ? "Describe cómo se perdió tu mascota..."
                    : "Describe cómo encontraste a la mascota...",
                text: $viewModel.notes
            )

            multilineField(
                title: "Características particulares",
                placeholder: "Collar, manchas, cicatrices u otras características...",
                text: $viewModel.distinctiveFeatures
            )

            multilineField(
                title: "Comportamiento",
                placeholder: "Amigable, nerviosa, asustadiza...",
                text: $viewModel.behavior
            )

            if viewModel.isLostReport {

                multilineField(
                    title: "Información médica",
                    placeholder: "Medicamentos o cuidados especiales...",
                    text: $viewModel.medicalInformation
                )
            }
        }
    }

    // MARK: - Location

    private var locationSection: some View {

        FormSection(
            title: viewModel.isLostReport
                ? "Lugar de desaparición"
                : "Lugar del encuentro",
            icon: "location.fill"
        ) {

            DatePicker(
                viewModel.isLostReport
                    ? "Fecha de desaparición"
                    : "Fecha del encuentro",
                selection: $viewModel.incidentDate,
                in: ...Date(),
                displayedComponents: [.date, .hourAndMinute]
            )
            .font(.subheadline)

            Divider()

            Button {
                print("Opening location picker")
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
                        .foregroundStyle(.primary)

                        Text(
                            viewModel.address.isEmpty
                            ? "Elige un punto en el mapa"
                            : viewModel.address
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.primary)
                }
                .padding(14)
                .background(
                    AppTheme.primary.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if viewModel.isLostReport {

                Divider()

                HStack {

                    Text("Radio de búsqueda")
                        .font(.subheadline.weight(.medium))

                    Spacer()

                    Picker(
                        "Radio",
                        selection: $viewModel.searchRadius
                    ) {

                        Text("250 m").tag(250.0)
                        Text("500 m").tag(500.0)
                        Text("1 km").tag(1000.0)
                        Text("3 km").tag(3000.0)
                        Text("5 km").tag(5000.0)
                    }
                    .labelsHidden()
                }

                Text("Área alrededor del lugar donde se perdió la mascota.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Reward

    private var rewardSection: some View {

        FormSection(
            title: "Recompensa (opcional)",
            icon: "gift.fill"
        ) {

            HStack(spacing: 10) {

                Text("$")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primary)

                TextField(
                    "0.00",
                    text: $viewModel.rewardText
                )
                .keyboardType(.decimalPad)

                Text("MXN")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            Text("No es necesario ofrecer una recompensa para publicar.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Temporary Care

    private var temporaryCareSection: some View {

        FormSection(
            title: "Resguardo de la mascota",
            icon: "house.fill"
        ) {

            Toggle(
                "Está bajo mi resguardo",
                isOn: $viewModel.isInTemporaryCare
            )
            .tint(AppTheme.primary)

            Text(
                viewModel.isInTemporaryCare
                ? "La mascota se encuentra temporalmente bajo tu cuidado."
                : "Viste a la mascota, pero no está bajo tu cuidado."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Contact

    private var contactSection: some View {

        FormSection(
            title: "Información de contacto",
            icon: "phone.fill"
        ) {

            formField(
                title: "Nombre del contacto *",
                placeholder: "Nombre completo",
                text: $viewModel.contactName
            )

            phoneField(
                title: "Teléfono principal *",
                text: $viewModel.phoneNumber
            )

            phoneField(
                title: "Teléfono alternativo",
                text: $viewModel.alternativePhoneNumber
            )

            Divider()

            Text("Métodos de contacto")
                .font(.subheadline.bold())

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

            Label(
                "Estos datos podrán incluirse en publicaciones que decidas compartir.",
                systemImage: "info.circle"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Publish Button

    private var publishButton: some View {

        VStack(spacing: 12) {

            Text("* Campos obligatorios")
                .font(.caption)
                .foregroundStyle(.secondary)

            PrimaryButton(
                title: isEditing
                    ? "Guardar cambios"
                    : "Publicar mascota",
                icon: isEditing
                    ? "checkmark.circle.fill"
                    : "pawprint.fill"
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

            Text("Por ahora, las publicaciones se almacenan únicamente en este dispositivo.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 12)
    }

    // MARK: - Reusable Form Fields

    private func formField(
        title: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.medium))

            TextField(
                placeholder,
                text: text
            )
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    private func multilineField(
        title: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.medium))

            TextField(
                placeholder,
                text: text,
                axis: .vertical
            )
            .lineLimit(3...6)
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    private func phoneField(
        title: String,
        text: Binding<String>
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.medium))

            HStack(spacing: 12) {

                Text("+52")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primary)

                Divider()
                    .frame(height: 22)

                TextField(
                    "871 000 0000",
                    text: text
                )
                .keyboardType(.phonePad)
            }
            .padding(12)
            .background(AppTheme.background)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
    }
    // MARK: - Voice Recording

    private var voiceSection: some View {

        FormSection(
            title: "Voz del dueño (opcional)",
            icon: "waveform"
        ) {

            VoiceRecorderView(
                audioData: $viewModel.audioData,
                audioDuration: $viewModel.audioDuration
            )

            Label(
                "El audio estará disponible para las personas que consulten tu publicación.",
                systemImage: "info.circle"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}
