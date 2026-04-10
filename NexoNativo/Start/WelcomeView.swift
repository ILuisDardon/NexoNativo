//
//  WelcomeView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI

struct WelcomeView: View {
    @State private var mostrarOnboarding = false
    @State private var mostrarLogin = false
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                GifPlayerView(gifName: "welcome_bg")
                    .ignoresSafeArea()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                LinearGradient(
                    colors: [
                        .black.opacity(0.7),
                        .clear,
                        .black.opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 25) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.1))
                            .frame(width: 80, height: 80)
                            .blur(radius: 10)
                        
//                        Image(systemName: "leaf.arrow.triangle.circlepath")
//                            .font(.system(size: 50, weight: .thin))
//                            .foregroundColor(.white)
                        Image("loguito")
                            .resizable() // 👈 Permite que la imagen cambie de tamaño
                            .scaledToFit() // 👈 Evita que se estire feo, mantiene su proporción
                            .frame(width: 200, height: 200) // 👈 Cambia estos números según qué tan grande lo quieras
                            .clipShape(Circle())
                    }
                    
                    VStack(spacing: 8) {
                        Text("NEXONATIVO")
                            .font(.system(size: 28, weight: .black))
                            .tracking(12)
                            .foregroundColor(.white)
                        
                        Text("Tradiciones unidas, valores justos.")
                            .font(.headline)
                            .italic()
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 15) {
                        Button {
                            authManager.verificationID = nil
                            mostrarOnboarding = true
                        } label: {
                            Text("CREAR PERFIL CON IA")
                                .font(.subheadline).bold()
                                .tracking(2)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .background(Color.white)
                                .cornerRadius(12)
                        }
                        
                        Button {
                            authManager.verificationID = nil
                            mostrarLogin = true
                        } label: {
                            Text("YA TENGO UNA CUENTA")
                                .font(.subheadline).bold()
                                .tracking(1)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.bottom, 30)
                }
                .padding(40)
            }
            .navigationDestination(isPresented: $mostrarOnboarding) {
                
                OnboardingView()
                    .navigationBarBackButtonHidden()
            }
            .navigationDestination(isPresented: $mostrarLogin) {
                LoginView()
                    .navigationBarBackButtonHidden()
            }
        }
    }
}



