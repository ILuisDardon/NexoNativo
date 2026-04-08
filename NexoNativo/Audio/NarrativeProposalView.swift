import SwiftUI

struct NarrativeProposalView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var aiManager = GenerativeAIManager()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Tu Relato, Tu Valor")
                .font(.title2).bold()
                .foregroundColor(.white)
                .padding(.top, 40)
            
            Text("Convierte tu historia en propuestas de negocio estructuradas para el mercado global.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            if aiManager.isGenerating {
                // Estado de Carga Chingón
                Spacer()
                VStack(spacing: 24) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .scaleEffect(2)
                    
                    Text("IA ON-DEVICE PROCESANDO...")
                        .font(.caption).bold()
                        .foregroundColor(.blue)
                        .tracking(2)
                    
                    Text("Analizando contexto, origen y técnica.")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                Spacer()
            } else {
                // Resultados Generados
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(aiManager.propuestas) { propuesta in
                            Button(action: {
                                // Guardamos la versión mejorada y nos vamos a Firebase Auth
                                viewModel.narrativaFinal = propuesta.texto
                                viewModel.avanzar(a: .auth)
                            }) {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(propuesta.titulo)
                                        .font(.headline).bold()
                                        .foregroundColor(.cyan)
                                    
                                    Text("\"\(propuesta.texto)\"")
                                        .font(.body)
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.leading)
                                        .italic()
                                    
                                    HStack {
                                        Image(systemName: "sparkles")
                                            .foregroundColor(.yellow)
                                        Text("Enfoque: \(propuesta.enfoque)")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding(20)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(white: 0.1))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(white: 0.2), lineWidth: 1)
                                )
                            }
                            .buttonStyle(PlainButtonStyle()) // Evita que todo el texto se ponga azul
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
        }
        .onAppear {
            // Disparamos la IA en cuanto entramos a la pantalla
            Task {
                await aiManager.generarPropuestas(
                    transcripcionCruda: viewModel.rawTranscription,
                    estado: viewModel.estado
                )
            }
        }
    }
}