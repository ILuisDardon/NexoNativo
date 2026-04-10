
import AVFoundation
import Speech
import SwiftUI
internal import Combine

@MainActor
class LiveSpeechManager: ObservableObject {
    
    @Published var transcript: String = ""
    @Published var isRecording = false
    @Published var audioLevel: CGFloat = 0.0
    
    private let audioEngine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "es-MX"))
    
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
        
    func requestPermissions() async -> Bool {
            let hasAudioAuth = await AVAudioApplication.requestRecordPermission()
            let hasSpeechAuth: Bool = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { status in
                    continuation.resume(returning: status == .authorized)
                }
            }
            return hasSpeechAuth && hasAudioAuth
        }
        
    func startRecording() {
        
        #if targetEnvironment(simulator)
        self.isRecording = true
        self.transcript = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.transcript = "Simulación de voz en el simulador"
        }
        return
        #endif
        
        stopRecording()
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord,
                                    mode: .default,
                                    options: [.defaultToSpeaker, .allowBluetoothHFP, .allowBluetoothA2DP])
            try session.setActive(true)
            
            request = SFSpeechAudioBufferRecognitionRequest()
            guard let request = request else { return }
            
            request.shouldReportPartialResults = true
            request.requiresOnDeviceRecognition = false
            
            let inputNode = audioEngine.inputNode
            
            task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
                guard let self else { return }
                
                if let result = result {
                    self.transcript = result.bestTranscription.formattedString
                }
                
                if error != nil || result?.isFinal == true {
                    self.stopRecording()
                }
            }
            
            let format = inputNode.outputFormat(forBus: 0)
            
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                guard let self else { return }
                self.request?.append(buffer)
                self.updateAudioLevel(buffer)
            }
            
            audioEngine.prepare()
            try audioEngine.start()
            
            isRecording = true
            transcript = ""
            
        } catch {
            print("❌ Error: \(error.localizedDescription)")
            stopRecording()
        }
    }
        
    func stopRecording() {
        guard isRecording else { return }
        
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        
        request?.endAudio()
        task?.finish()
        
        isRecording = false
        audioLevel = 0
    }
    
    private func updateAudioLevel(_ buffer: AVAudioPCMBuffer) {
        guard let data = buffer.floatChannelData?[0] else { return }
        
        let frames = Int(buffer.frameLength)
        var sum: Float = 0
        
        for i in 0..<frames {
            sum += abs(data[i])
        }
        
        let avg = sum / Float(frames)
        let level = min(max(avg * 8, 0), 1)
        
        withAnimation(.easeOut(duration: 0.1)) {
            audioLevel = CGFloat(level)
        }
    }
}
