//
//  CameraMLManager.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI
import Vision
import AVFoundation

// El manager ajustado para atrapar fotos
class CameraMLManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var clasificacion: String = "Buscando objeto..."
    @Published var confianza: Float = 0.0
    @Published var fotoCapturada: UIImage? = nil
    
    let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private var lastPixelBuffer: CVPixelBuffer?
    
    override init() {
        super.init()
        configurarCamara()
    }
    
    private func configurarCamara() {
        guard let dispositivo = AVCaptureDevice.default(for: .video),
              let entrada = try? AVCaptureDeviceInput(device: dispositivo) else { return }
        
        session.beginConfiguration()
        if session.canAddInput(entrada) { session.addInput(entrada) }
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
            videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        }
        session.commitConfiguration()
        
        Task { session.startRunning() }
    }
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        self.lastPixelBuffer = pixelBuffer
        
        Task {
            do {
                let request = ClassifyImageRequest()
                let handler = ImageRequestHandler(pixelBuffer)
                let results = try await handler.perform(request)
                
                if let mejor = results.first {
                    await MainActor.run {
                        self.clasificacion = mejor.identifier
                        self.confianza = mejor.confidence
                    }
                }
            } catch { }
        }
    }
    
    // Función para "congelar" la imagen actual
    func capturarFotograma() {
        guard let pixelBuffer = lastPixelBuffer else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
            let image = UIImage(cgImage: cgImage, scale: 1.0, orientation: .right)
            DispatchQueue.main.async { self.fotoCapturada = image }
        }
    }
}

// La Vista del Escáner
struct ScannerView: View {
    @StateObject private var cameraManager = CameraMLManager()
    @State private var navegarAEditor = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                // Vista de Cámara (Usa tu CameraPreview aquí si ya lo tienes, o un fondo temporal)
                CameraPreview(session: cameraManager.session)
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    
                    // Etiqueta de la IA
                    VStack(spacing: 8) {
                        Text(cameraManager.clasificacion.capitalized)
                            .font(.title2).bold()
                            .foregroundColor(.white)
                        
                        Text("Confianza: \(Int(cameraManager.confianza * 100))%")
                            .font(.caption)
                            .foregroundColor(cameraManager.confianza > 0.7 ? .green : .orange)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .padding(.horizontal, 40)
                    
                    // Botón de Captura
                    Button {
                        cameraManager.capturarFotograma()
                        navegarAEditor = true
                    } label: {
                        Text("Detectar y Editar Propiedades")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                    }
                    .padding(30)
                    .disabled(cameraManager.confianza < 0.5) // Solo deja si está seguro
                    .opacity(cameraManager.confianza < 0.5 ? 0.5 : 1)
                }
            }
            .navigationDestination(isPresented: $navegarAEditor) {
                if let foto = cameraManager.fotoCapturada {
                    ProductEditorView(imagen: foto, categoria: cameraManager.clasificacion)
                }
            }
        }
    }
}

// Componente necesario para mostrar la cámara
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    class VideoPreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
    func makeUIView(context: Context) -> VideoPreviewView {
        let view = VideoPreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        return view
    }
    func updateUIView(_ uiView: VideoPreviewView, context: Context) {}
}