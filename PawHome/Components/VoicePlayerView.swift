//
//  VoicePlayerView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct VoicePlayerView: View {

    let audioData: Data
    let audioDuration: Double

    @StateObject private var audioManager = AudioManager()

    // MARK: - Body

    var body: some View {

        VStack(alignment: .leading, spacing: 14) {

            Text(
                "Reproduce esta grabación para intentar atraer la atención de la mascota."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            playerSection

            Label(
                "Reproduce el audio a un volumen moderado y evita asustar a la mascota.",
                systemImage: "info.circle"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .onAppear {
            loadAudio()
        }
        .onChange(of: audioData) { _, _ in
            loadAudio()
        }
        .onChange(of: audioDuration) { _, _ in
            loadAudio()
        }
        .onDisappear {
            audioManager.stopPlayback()
        }
        .alert(
            "Reproducción de audio",
            isPresented: Binding(
                get: {
                    audioManager.errorMessage != nil
                },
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

    // MARK: - Audio Player

    private var playerSection: some View {

        HStack(spacing: 16) {

            playbackButton

            VStack(alignment: .leading, spacing: 10) {

                Text("Grabación de voz")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)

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
        .padding(16)
        .background(AppTheme.background)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Playback Button

    private var playbackButton: some View {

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
            .font(.title3.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: 50, height: 50)
            .background(AppTheme.primary)
            .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            audioManager.isPlaying
                ? "Pausar audio"
                : "Reproducir audio"
        )
    }

    // MARK: - Load Audio

    private func loadAudio() {

        audioManager.loadAudio(
            data: audioData,
            duration: audioDuration
        )
    }
}
