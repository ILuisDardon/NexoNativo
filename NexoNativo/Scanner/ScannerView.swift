//
//  CameraMLManager.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI
import Vision
import AVFoundation
internal import Combine

class CameraMLManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    @Published var clasificacion: String = "Buscando objeto..."
    @Published var confianza: Float = 0.0
    @Published var fotoCapturada: UIImage? = nil
    @Published var isPaused = false
    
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
        guard !isPaused else { return }
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        self.lastPixelBuffer = pixelBuffer
        
        Task {
            do {
                let request = ClassifyImageRequest()
                let handler = ImageRequestHandler(pixelBuffer)
                let results = try await handler.perform(request)
                
                if let mejor = results.first {
                    await MainActor.run {
                        self.clasificacion = self.traducirCategoria(mejor.identifier)
                        self.confianza = mejor.confidence
                    }
                }
            } catch { }
        }
    }
    
    func capturarFotograma() {
        self.isPaused = true
        
        guard let pixelBuffer = lastPixelBuffer else { return }
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
            let image = UIImage(cgImage: cgImage, scale: 1.0, orientation: .right)
            DispatchQueue.main.async { self.fotoCapturada = image }
        }
    }
    
    func reanudarCamara() {
        self.isPaused = false
        self.fotoCapturada = nil
        self.clasificacion = "Buscando objeto..."
        self.confianza = 0.0
    }
    
    private func traducirCategoria(_ raw: String) -> String {
        let diccionario: [String: String] = [
            "consumer_electronics": "Electrónicos",
            "structure": "Estructura / Decoración",
            "furniture": "Mueble de Diseño",
            "clothing": "Prenda Textil",
            "food": "Alimento Artesanal",
            "tool": "Herramienta",
            "pottery": "Cerámica / Barro",
            "bag": "Bolso / Accesorio",
            "footwear": "Calzado"
        ]
        let key = raw.lowercased().replacingOccurrences(of: " ", with: "_")
        return diccionario[key] ?? raw.capitalized
    }
}
struct ScannerView: View {
    @StateObject private var cameraManager = CameraMLManager()
    @State private var navegarAEditor = false
    
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                CameraPreview(session: cameraManager.session)
                    .ignoresSafeArea()
                
                VStack {
                    HStack {
                        Button {
                            isPresented = false 
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white.opacity(0.8))
                                .padding()
                        }
                        Spacer()
                    }
                    Spacer()
                }
                
                VStack {
                    Spacer()
                    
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
                    .disabled(cameraManager.confianza < 0.5)
                    .opacity(cameraManager.confianza < 0.5 ? 0.5 : 1)
                }
            }
            .navigationDestination(isPresented: $navegarAEditor) {
                if let foto = cameraManager.fotoCapturada {
                    // Le pasamos el binding al editor para que pueda cerrar todo
                    ProductEditorView(imagen: foto, categoria: cameraManager.clasificacion, isScannerPresented: $isPresented)
                }
            }
        }
    }
}

struct FirstTimeScannerView: View {
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        let scannerBinding = Binding(
            get: { authManager.isFirstTimeProducer },
            set: { newValue in authManager.isFirstTimeProducer = newValue }
        )
        
        VStack(spacing: 0) {
            VStack {
                Text("Sube tu primer producto")
                    .font(.title2).bold()
                    .foregroundColor(.white)
                Text("Usa la IA para detectar y tasar tu obra.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(white: 0.1))
            
            ScannerView(isPresented: scannerBinding)
            
            Button("Saltar por ahora") {
                withAnimation { authManager.isFirstTimeProducer = false }
            }
            .foregroundColor(.gray)
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
    }
}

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
