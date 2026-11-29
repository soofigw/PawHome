//
//  VoiceRecorderView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct VoiceRecorderView: View {

    @Binding var audioData: Data?
    @Binding var audioDuration: Double

    @StateObject private var audioManager = AudioManager()

    @State private var showDeleteConfirmation = false
    @State private var isRequestingPermission = false

    // MARK: - Body

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text(
                "Graba tu voz llamando a tu mascota o utilizando una frase que reconozca."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if audioManager.isRecording {

                recordingSection

            } else if audioManager.audioData != nil {

                recordedAudioSection

            } else {

                emptySection
            }
        }
        .onAppear {

            audioManager.loadAudio(
                data: audioData,
                duration: audioDuration
            )
        }
        .onChange(of: audioManager.audioData) { _, newValue in

            audioData = newValue
            audioDuration = audioManager.audioDuration
        }
        .onChange(of: audioManager.audioDuration) { _, newValue in

            audioDuration = newValue
        }
        .onDisappear {

            audioManager.cancelRecording()
            audioManager.stopPlayback()
        }
        .confirmationDialog(
            "Eliminar grabación",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {

            Button("Eliminar", role: .destructive) {
                audioManager.deleteAudio()
            }

            Button("Cancelar", role: .cancel) {}

        } message: {

            Text("¿Deseas eliminar el audio de esta publicación?")
        }
        .alert(
            "Grabación de voz",
            isPresented: Binding(
                get: { audioManager.errorMessage != nil },
                set: {
                    if !$0 {
                        audioManager.errorMessage = nil
                    }
                }
            )
        ) {

            Button("Aceptar", role: .cancel) {
                audioManager.errorMessage = nil
            }

        } message: {

            Text(audioManager.errorMessage ?? "")
        }
    }

    // MARK: - Empty State

    private var emptySection: some View {

        VStack(spacing: 14) {

            Image(systemName: "mic.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.primary)

            Text("Graba tu voz")
                .font(.headline)

            Text("Máximo 30 segundos")
                .font(.caption)
                .foregroundStyle(.secondary)

            PrimaryButton(
                title: "Iniciar grabación",
                icon: "mic.fill"
            ) {
                startRecording()
            }
            .disabled(isRequestingPermission)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(AppTheme.background)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Recording State

    private var recordingSection: some View {

        VStack(spacing: 16) {

            HStack(spacing: 8) {

                Circle()
                    .fill(Color.red)
                    .frame(width: 9, height: 9)

                Text("Grabando...")
                    .font(.subheadline.bold())
                    .foregroundStyle(.red)
            }

            Text(
                "\(AudioManager.formattedTime(audioManager.recordingDuration)) / 00:30"
            )
            .font(.system(
                size: 26,
                weight: .semibold,
                design: .monospaced
            ))

            ProgressView(
                value: min(
                    audioManager.recordingDuration,
                    audioManager.maximumDuration
                ),
                total: audioManager.maximumDuration
            )
            .tint(.red)

            Button {

                audioManager.stopRecording()

            } label: {

                Label(
                    "Detener grabación",
                    systemImage: "stop.fill"
                )
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(Color.red)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)

            Button("Cancelar grabación") {
                audioManager.cancelRecording()
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(AppTheme.background)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Recorded Audio

    private var recordedAudioSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {

                Label(
                    "Grabación lista",
                    systemImage: "checkmark.circle.fill"
                )
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primary)

                Spacer()

                Text(
                    AudioManager.formattedTime(
                        audioManager.audioDuration
                    )
                )
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {

                Button {

                    if audioManager.isPlaying {
                        audioManager.pausePlayback()
                    } else {
                        audioManager.playAudio()
                    }

                } label: {

                    Image(
                        systemName: audioManager.isPlaying
                            ? "pause.fill"
                            : "play.fill"
                    )
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.primary)
                    .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    audioManager.isPlaying
                        ? "Pausar audio"
                        : "Reproducir audio"
                )

                VStack(alignment: .leading, spacing: 8) {

                    ProgressView(
                        value: min(
                            audioManager.playbackTime,
                            max(audioManager.audioDuration, 0.1)
                        ),
                        total: max(
                            audioManager.audioDuration,
                            0.1
                        )
                    )
                    .tint(AppTheme.primary)

                    HStack {

                        Text(
                            AudioManager.formattedTime(
                                audioManager.playbackTime
                            )
                        )

                        Spacer()

                        Text(
                            AudioManager.formattedTime(
                                audioManager.audioDuration
                            )
                        )
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
            }

            Divider()

            HStack {

                Button {

                    startRecording()

                } label: {

                    Label(
                        "Volver a grabar",
                        systemImage: "mic.fill"
                    )
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.primary)
                }
                .disabled(isRequestingPermission)

                Spacer()

                Button(role: .destructive) {

                    showDeleteConfirmation = true

                } label: {

                    Label(
                        "Eliminar",
                        systemImage: "trash"
                    )
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.red)
                }
            }
        }
        .padding(16)
        .background(AppTheme.background)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Actions

    private func startRecording() {

        guard !isRequestingPermission else {
            return
        }

        isRequestingPermission = true

        Task {

            await audioManager.startRecording()

            isRequestingPermission = false
        }
    }
}
