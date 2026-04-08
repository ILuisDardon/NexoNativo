import AVFoundation
import Speech
import SwiftUI

class LiveSpeechManager: ObservableObject {
    @Published var transcript: String = ""
    @Published var isRecording = false
    @Published var audioLevel: CGFloat = 0.0 // Para que los anillos vibren
    
    private var audioEngine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let recognizer: SFSpeechRecognizer?
    
    init() {
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: "es-MX"))
    }
    
    func requestPermissions() async -> Bool {
        let hasSpeechAuth = await SFSpeechRecognizer.requestAuthorization()
        let hasAudioAuth = await AVAudioApplication.requestRecordPermission()
        return hasSpeechAuth && hasAudioAuth
    }
    
    func startRecording() {
        // Limpiamos la transcripción anterior
        DispatchQueue.main.async { self.transcript = "" }
        
        task?.cancel()
        task = nil
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch { return }
        
        audioEngine = AVAudioEngine()
        guard let audioEngine = audioEngine else { return }
        let inputNode = audioEngine.inputNode
        
        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request = request, let recognizer = recognizer, recognizer.isAvailable else { return }
        
        request.shouldReportPartialResults = true
        
        // Regla de privacidad: En dispositivo físico forzamos que no use internet.
        #if !targetEnvironment(simulator)
        request.requiresOnDeviceRecognition = true
        #endif
        
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            if let result = result {
                DispatchQueue.main.async {
                    self?.transcript = result.bestTranscription.formattedString
                }
            }
            if error != nil {
                self?.stopRecording()
            }
        }
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.request?.append(buffer)
            self?.calcularVolumen(buffer: buffer) // Animación
        }
        
        audioEngine.prepare()
        try? audioEngine.start()
        
        DispatchQueue.main.async { self.isRecording = true }
    }
    
    func stopRecording() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.finish()
        
        DispatchQueue.main.async { 
            self.isRecording = false
            self.audioLevel = 0.0
        }
    }
    
    // Matemática simple para hacer vibrar el UI basado en el buffer en vivo
    private func calcularVolumen(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frames = buffer.frameLength
        var sum: Float = 0
        
        for i in 0..<Int(frames) {
            sum += abs(channelData[i])
        }
        
        let average = sum / Float(frames)
        let level = CGFloat(min(max(average * 5.0, 0.0), 1.0))
        
        DispatchQueue.main.async {
            withAnimation(.interactiveSpring(response: 0.1)) {
                self.audioLevel = level
            }
        }
    }
}