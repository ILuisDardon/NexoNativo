//
//  AudioInputView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI

struct AudioInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var speechManager = LiveSpeechManager()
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
            
            if !speechManager.transcript.isEmpty {
                Text(speechManager.transcript)
                    .font(.body)
                    .foregroundColor(.cyan)
                    .italic()
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .frame(height: 80)
            } else {
                Color.clear.frame(height: 80)
            }
            
            ZStack {
                Circle()
                    .stroke(
                        speechManager.isRecording
                        ? Color.blue.opacity(0.6)
                        : Color.gray.opacity(0.3),
                        lineWidth: speechManager.isRecording
                        ? 8 + (speechManager.audioLevel * 50)
                        : 2
                    )
        
                Button(action: {
                    if speechManager.isRecording {
                        speechManager.stopRecording()
                        
                        withAnimation(.spring()) {
                            mostrarBotonSiguiente = true
                        }
                    } else {
                        mostrarBotonSiguiente = false
                        
                        Task {
                            let ok = await speechManager.requestPermissions()
                            if ok {
                                speechManager.startRecording()
                            }
                        }
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(speechManager.isRecording ? Color.red : Color.blue)
                            .frame(width: 100, height: 100)
                            .shadow(color: speechManager.isRecording ? .red.opacity(0.5) : .blue.opacity(0.5), radius: 15)
                        
                        Image(systemName: speechManager.isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                }
            }
            
            Spacer()
            
            if mostrarBotonSiguiente {
                Button(action: {
                    viewModel.rawTranscription = speechManager.transcript
                    viewModel.siguientePasoInteligente()
                }) {
                    Text("Continuar")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white, lineWidth: 1))
                        .padding(.horizontal, 40)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Color.clear.frame(height: 50).padding(.bottom, 0)
            }
            
            Spacer().frame(height: 40)
        }
    }
}
