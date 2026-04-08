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
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    Text("Conectando raíces con el mundo.")
                        .font(.title2).bold()
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Spacer()
                    
                    // Botón para Nuevos
                    Button {
                        mostrarOnboarding = true
                    } label: {
                        Text("Crear Perfil con IA")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                    }
                    
                    // Botón para los que ya tienen cuenta
                    Button {
                        mostrarLogin = true
                    } label: {
                        Text("Ya tengo una cuenta")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white, lineWidth: 1))
                    }
                }
                .padding(40)
            }
            // Navegación invisible
            .navigationDestination(isPresented: $mostrarOnboarding) {
                OnboardingView()
                    .navigationBarBackButtonHidden()
            }
            .navigationDestination(isPresented: $mostrarLogin) {
                // Aquí iría tu vista sencilla de solo pedir teléfono y SMS sin pedir nombre ni grabar audio
                Text("Pantalla de Login Sencillo (Próximamente)")
                    .foregroundColor(.white)
            }
        }
    }
}