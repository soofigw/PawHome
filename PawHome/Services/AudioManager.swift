//
//  AudioManager.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation
import AVFoundation
import Combine

@MainActor
final class AudioManager: NSObject, ObservableObject {

    // MARK: - Published Properties

    @Published private(set) var isRecording = false
    @Published private(set) var isPlaying = false

    @Published private(set) var recordingDuration: Double = 0
    @Published private(set) var playbackTime: Double = 0

    @Published private(set) var audioData: Data?
    @Published private(set) var audioDuration: Double = 0

    @Published var errorMessage: String?

    // MARK: - Private Properties

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?

    private var recordingURL: URL?

    private var recordingTask: Task<Void, Never>?
    private var playbackTask: Task<Void, Never>?

    let maximumDuration: Double = 30

    // MARK: - Permissions

    func requestPermission() async -> Bool {

        await AVAudioApplication.requestRecordPermission()
    }

    // MARK: - Start Recording

    func startRecording() async {

        guard !isRecording else {
            return
        }

        guard await requestPermission() else {

            errorMessage =
                "Permite el acceso al micrófono desde la configuración de iOS."

            return
        }

        stopPlayback()

        do {

            let session = AVAudioSession.sharedInstance()

            try session.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker]
            )

            try session.setActive(true)

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension("m4a")

            recordingURL = url

            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey:
                    AVAudioQuality.high.rawValue
            ]

            let newRecorder = try AVAudioRecorder(
                url: url,
                settings: settings
            )

            recorder = newRecorder

            newRecorder.prepareToRecord()

            guard newRecorder.record(
                forDuration: maximumDuration
            ) else {

                errorMessage =
                    "No se pudo iniciar la grabación."

                cleanupRecording()
                return
            }

            recordingDuration = 0
            isRecording = true

            startRecordingTimer()

        } catch {

            cleanupRecording()

            errorMessage =
                "No se pudo iniciar la grabación."
        }
    }

    // MARK: - Recording Timer

    private func startRecordingTimer() {

        recordingTask?.cancel()

        recordingTask = Task { [weak self] in

            while !Task.isCancelled {

                try? await Task.sleep(
                    for: .milliseconds(100)
                )

                guard !Task.isCancelled,
                      let self,
                      let recorder = self.recorder else {
                    return
                }

                if !recorder.isRecording {

                    self.stopRecording()
                    return
                }

                self.recordingDuration =
                    recorder.currentTime

                if self.recordingDuration >=
                    self.maximumDuration {

                    self.stopRecording()
                    return
                }
            }
        }
    }

    // MARK: - Stop Recording

    func stopRecording() {

        guard isRecording,
              let recorder,
              let recordingURL else {
            return
        }

        recordingTask?.cancel()
        recordingTask = nil

        recorder.stop()

        isRecording = false

        defer {
            cleanupRecording()
        }

        do {

            let data = try Data(
                contentsOf: recordingURL
            )

            let recordedAudio = try AVAudioPlayer(
                data: data
            )

            guard recordedAudio.duration >= 0.5 else {

                errorMessage =
                    "La grabación es demasiado corta."

                return
            }

            audioData = data
            audioDuration = recordedAudio.duration
            recordingDuration = recordedAudio.duration

            playbackTime = 0

        } catch {

            errorMessage =
                "No se pudo guardar la grabación."
        }
    }

    // MARK: - Recording Cleanup

    private func cleanupRecording() {

        recordingTask?.cancel()
        recordingTask = nil

        recorder?.stop()
        recorder = nil

        isRecording = false

        if let recordingURL {

            try? FileManager.default.removeItem(
                at: recordingURL
            )
        }

        recordingURL = nil

        try? AVAudioSession.sharedInstance()
            .setActive(
                false,
                options: .notifyOthersOnDeactivation
            )
    }

    // MARK: - Load Audio

    func loadAudio(
        data: Data?,
        duration: Double
    ) {

        stopPlayback()

        audioData = data
        audioDuration = duration
        recordingDuration = duration
        playbackTime = 0
    }

    // MARK: - Playback

    func playAudio() {

        guard !isRecording,
              !isPlaying,
              let audioData else {
            return
        }

        do {

            let session = AVAudioSession.sharedInstance()

            try session.setCategory(
                .playback,
                mode: .default
            )

            try session.setActive(true)

            if player == nil {

                player = try AVAudioPlayer(
                    data: audioData
                )
            }

            guard let player else {
                return
            }

            player.prepareToPlay()

            guard player.play() else {

                stopPlayback()

                errorMessage =
                    "No se pudo reproducir el audio."

                return
            }

            isPlaying = true

            startPlaybackTimer()

        } catch {

            stopPlayback()

            errorMessage =
                "No se pudo reproducir el audio."
        }
    }

    // MARK: - Pause Playback

    func pausePlayback() {

        player?.pause()

        playbackTime = player?.currentTime ?? 0

        isPlaying = false

        playbackTask?.cancel()
        playbackTask = nil

        try? AVAudioSession.sharedInstance()
            .setActive(
                false,
                options: .notifyOthersOnDeactivation
            )
    }

    // MARK: - Playback Timer

    private func startPlaybackTimer() {

        playbackTask?.cancel()

        playbackTask = Task { [weak self] in

            while !Task.isCancelled {

                try? await Task.sleep(
                    for: .milliseconds(100)
                )

                guard !Task.isCancelled,
                      let self,
                      let player = self.player else {
                    return
                }

                if !player.isPlaying {

                    self.stopPlayback()
                    return
                }

                self.playbackTime =
                    player.currentTime
            }
        }
    }

    // MARK: - Stop Playback

    func stopPlayback() {

        playbackTask?.cancel()
        playbackTask = nil

        player?.stop()
        player = nil

        isPlaying = false
        playbackTime = 0

        try? AVAudioSession.sharedInstance()
            .setActive(
                false,
                options: .notifyOthersOnDeactivation
            )
    }

    // MARK: - Delete Audio

    func deleteAudio() {

        cleanupRecording()
        stopPlayback()

        audioData = nil
        audioDuration = 0
        recordingDuration = 0
        playbackTime = 0
    }

    // MARK: - Cancel Recording

    func cancelRecording() {

        cleanupRecording()
        recordingDuration = audioDuration
    }

    // MARK: - Time Formatting

    static func formattedTime(
        _ duration: Double
    ) -> String {

        let totalSeconds = Int(
            max(0, duration)
        )

        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60

        return String(
            format: "%02d:%02d",
            minutes,
            seconds
        )
    }
}
