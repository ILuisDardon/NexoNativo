//
//  NarrativeProposalView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI

struct NarrativeProposalView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var aiManager = GenerativeAIManager()
    @State private var biografiaManual: String = ""
    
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
            } else if aiManager.modoManual {
                VStack(spacing: 20) {
                    Text("Apple Intelligence no está disponible en este momento.")
                        .font(.caption)
                        .foregroundColor(.orange)
                    
                    Text("Por favor, redacta tu biografía o mejora la transcripción aquí:")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    TextEditor(text: $biografiaManual)
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(16)
                        .foregroundColor(.white)
                        .frame(height: 200)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    
                    Button {
                        viewModel.narrativaFinal = biografiaManual
                        viewModel.siguientePasoInteligente()
                    } label: {
                        Text("Confirmar Historia")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(biografiaManual.count < 10 ? Color.gray : Color.blue)
                            .cornerRadius(12)
                            .foregroundColor(.white)
                    }
                    .disabled(biografiaManual.count < 10)
                }
                .padding(.horizontal, 30)
                .onAppear {
                    biografiaManual = viewModel.rawTranscription
                }
                
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(aiManager.propuestas) { propuesta in
                            Button(action: {
                                viewModel.narrativaFinal = propuesta.texto
                                viewModel.siguientePasoInteligente()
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
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
        }
        .onAppear {
            Task {
                await aiManager.generarPropuestas(
                    transcripcionCruda: viewModel.rawTranscription,
                    estado: viewModel.estado
                )
            }
        }
    }
}
