import AVFoundation
import Foundation
import Speech

@Observable
@MainActor
final class SpeechDictationManager {
    private static let freeUsageKey = "madar.voice.dictation.free_count.v1"
    static let freeLimit = 3

    var isRecording: Bool = false
    var transcribedText: String = ""
    var errorMessage: String?

    var freeUsedCount: Int {
        UserDefaults.standard.integer(forKey: Self.freeUsageKey)
    }

    func remainingFreeUses(isPro: Bool) -> Int {
        isPro ? Int.max : max(0, Self.freeLimit - freeUsedCount)
    }

    func canRecord(isPro: Bool) -> Bool {
        isPro || freeUsedCount < Self.freeLimit
    }

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "ar-SA"))
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    func toggleRecording(isPro: Bool, onTextUpdate: @escaping (String) -> Void) {
        if isRecording {
            stopRecording()
        } else {
            Task {
                await startRecording(isPro: isPro, onTextUpdate: onTextUpdate)
            }
        }
    }

    func startRecording(isPro: Bool, onTextUpdate: @escaping (String) -> Void) async {
        errorMessage = nil
        guard canRecord(isPro: isPro) else {
            errorMessage = "وصلت للحد المجاني للإملاء الصوتي (3 مرات). قم بالترقية إلى مدار برو للإملاء غير المحدود."
            return
        }

        let speechAuth = await requestSpeechAuthorization()
        guard speechAuth == .authorized else {
            errorMessage = "يرجى السماح بصلاحية التعرف على الكلام من الإعدادات."
            return
        }

        let micGranted = await AVAudioApplication.requestRecordPermission()
        guard micGranted else {
            errorMessage = "يرجى السماح بصلاحية الميكروفون من الإعدادات."
            return
        }

        guard let speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "خدمة التعرف الصوتي باللغة العربية غير متاحة حالياً."
            return
        }

        stopRecording()

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            self.recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                request.append(buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()
            isRecording = true

            if !isPro {
                UserDefaults.standard.set(freeUsedCount + 1, forKey: Self.freeUsageKey)
            }

            recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor in
                    guard let self else { return }
                    if let result {
                        let text = result.bestTranscription.formattedString
                        self.transcribedText = text
                        onTextUpdate(text)
                    }
                    if error != nil || (result?.isFinal ?? false) {
                        self.stopRecording()
                    }
                }
            }
        } catch {
            errorMessage = "تعذر بدء التسجيل الصوتي: \(error.localizedDescription)"
            stopRecording()
        }
    }

    func stopRecording() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
        isRecording = false
    }

    private func requestSpeechAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }
}
