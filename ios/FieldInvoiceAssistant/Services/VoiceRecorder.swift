import AVFoundation
import Foundation

struct VoiceRecording {
    let data: Data
    let filename: String
}

@MainActor
final class VoiceRecorder {
    private var audioRecorder: AVAudioRecorder?
    private var recordingURL: URL?
    private var filename: String?

    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func start() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
        try audioSession.setPreferredSampleRate(44_100)
        try audioSession.setPreferredIOBufferDuration(0.01)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let filename = "field-invoice-\(UUID().uuidString).m4a"
        let url = FileManager.default.temporaryDirectory.appending(path: filename)
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.prepareToRecord()
        guard recorder.record() else {
            throw VoiceCaptureError.recordingFailed
        }

        self.filename = filename
        recordingURL = url
        audioRecorder = recorder
    }

    func stop() -> VoiceRecording? {
        audioRecorder?.stop()
        audioRecorder = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        guard let recordingURL, let filename else {
            clearRecording()
            return nil
        }

        defer { clearRecording() }
        guard let data = try? Data(contentsOf: recordingURL) else {
            return nil
        }
        return VoiceRecording(data: data, filename: filename)
    }

    private func clearRecording() {
        recordingURL = nil
        filename = nil
    }
}

enum VoiceCaptureError: LocalizedError {
    case recordingFailed

    var errorDescription: String? {
        "The iPhone microphone was not ready. Try Start again."
    }
}
