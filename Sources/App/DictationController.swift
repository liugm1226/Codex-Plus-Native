import AVFoundation
import Foundation
import Speech

final class DictationController {
    struct Update {
        let text: String
        let isFinal: Bool
        let error: String?
        let isActive: Bool
    }

    var onUpdate: ((Update) -> Void)?

    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?
    private var active = false

    var isActive: Bool { active }

    func start(completion: @escaping (Error?) -> Void) {
        guard !active else {
            completion(nil)
            return
        }
        SFSpeechRecognizer.requestAuthorization { [weak self] speechStatus in
            guard speechStatus == .authorized else {
                DispatchQueue.main.async {
                    completion(SIWCError("未获得语音识别权限，请在系统设置中允许 ChatGPT Plus 使用语音识别"))
                }
                return
            }
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                guard granted else {
                    DispatchQueue.main.async {
                        completion(SIWCError("未获得麦克风权限，请在系统设置中允许 ChatGPT Plus 使用麦克风"))
                    }
                    return
                }
                DispatchQueue.main.async {
                    guard let self else { return }
                    do {
                        try self.beginRecognition()
                        completion(nil)
                    } catch {
                        completion(error)
                    }
                }
            }
        }
    }

    private func beginRecognition() throws {
        stopRecognition()
        let locale = Locale(identifier: "zh-CN")
        guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else {
            throw SIWCError("当前系统语音识别不可用")
        }
        self.recognizer = recognizer

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.taskHint = .dictation
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak request] buffer, _ in
            request?.append(buffer)
        }
        audioEngine.prepare()
        try audioEngine.start()
        active = true
        onUpdate?(Update(text: "", isFinal: false, error: nil, isActive: true))

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            DispatchQueue.main.async {
                guard let self else { return }
                if let result {
                    let text = result.bestTranscription.formattedString
                    if result.isFinal {
                        self.stopRecognition()
                        self.onUpdate?(Update(text: text, isFinal: true, error: nil, isActive: false))
                    } else {
                        self.onUpdate?(Update(text: text, isFinal: false, error: nil, isActive: true))
                    }
                }
                if let error, self.active {
                    self.stopRecognition()
                    self.onUpdate?(Update(
                        text: "",
                        isFinal: true,
                        error: "语音识别失败：\(error.localizedDescription)",
                        isActive: false
                    ))
                }
            }
        }
    }

    func stop() {
        guard active else { return }
        stopRecognition()
        onUpdate?(Update(text: "", isFinal: true, error: nil, isActive: false))
    }

    private func stopRecognition() {
        active = false
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
    }
}
