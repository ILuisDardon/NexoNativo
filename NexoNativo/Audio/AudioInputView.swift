import SwiftUI

struct AudioInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var audioManager = AudioRecorderManager()
    @State private var mostrarBotonSiguiente = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Text("Tu voz es tu sello")
                .font(.title).bold()
                .foregroundColor(.white)
            
            Text("Cuéntanos brevemente el origen de tu trabajo.\nQueremos escucharte.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
            
            // El Anillo Reactivo
            ZStack {
                // Ondas de expansión (reaccionan al audio)
                Circle()
                    .stroke(Color.blue.opacity(0.3), lineWidth: audioManager.isRecording ? 10 + (audioManager.audioLevel * 40) : 2)
                    .frame(width: 150, height: 150)
                    // Efecto de latido basado en los decibelios
                    .scaleEffect(audioManager.isRecording ? 1.0 + (audioManager.audioLevel * 0.4) : 1.0)
                
                // Botón central del micrófono
                Button(action: {
                    if audioManager.isRecording {
                        audioManager.detenerGrabacion()
                        withAnimation(.spring()) { mostrarBotonSiguiente = true }
                    } else {
                        audioManager.verificarPermisosYGrabar()
                        withAnimation { mostrarBotonSiguiente = false }
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(audioManager.isRecording ? Color.red : Color.blue)
                            .frame(width: 100, height: 100)
                            .shadow(color: audioManager.isRecording ? .red.opacity(0.5) : .blue.opacity(0.5), radius: 15)
                        
                        Image(systemName: audioManager.isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                }
            }
            
            Spacer()
            
            // Botón para avanzar a la pantalla final de Auth
            if mostrarBotonSiguiente {
                Button(action: {
                    viewModel.avanzar(a: .auth)
                }) {
                    Text("Continuar")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .padding(.horizontal, 40)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                // Espaciador invisible para que no brinque la UI
                Color.clear.frame(height: 50).padding(.bottom, 0)
            }
            
            Spacer().frame(height: 40)
        }
    }
}