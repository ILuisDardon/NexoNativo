//
//  LoginView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI
//
//  LoginView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss // Para volver atrás si se arrepiente
    
    @State private var telefonoLocal = ""
    @State private var otpCode = ""
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 30) {
                
                // Botón de regreso discreto
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.gray)
                            .font(.title3)
                    }
                    Spacer()
                }
                .padding(.horizontal)
                
                Spacer()
                
                Text(authManager.verificationID == nil ? "Bienvenido de vuelta" : "Verifica tu Identidad")
                    .font(.title).bold()
                    .foregroundColor(.white)
                
                Text(authManager.verificationID == nil ? "Ingresa tu número para acceder a tu perfil." : "Enviamos un SMS al +52 \(telefonoLocal)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                
                if authManager.isLoading {
                    // ESTADO DE CARGA ELEGANTE
                    VStack(spacing: 20) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
                            .scaleEffect(1.5)
                        Text("Verificando credenciales...")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                    
                } else if authManager.verificationID == nil {
                    // FASE 1: Ingresar Teléfono
                    HStack(spacing: 15) {
                        Text("+52")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.gray)
                        
                        TextField("1111111111", text: $telefonoLocal)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .keyboardType(.numberPad)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.2), lineWidth: 1))
                    .padding(.horizontal, 40)
                    
                    Button {
                        let numeroCompleto = "+52" + telefonoLocal
                        authManager.enviarSMS(numero: numeroCompleto)
                    } label: {
                        Text("Enviar Código")
                            .font(.headline)
                            .foregroundColor(telefonoLocal.count >= 10 ? .black : .white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(telefonoLocal.count >= 10 ? Color.cyan : Color.white.opacity(0.1))
                            .cornerRadius(16)
                            .padding(.horizontal, 40)
                    }
                    .disabled(telefonoLocal.count < 10)
                    
                } else {
                    // FASE 2: Ingresar OTP
                    TextField("- - - - - -", text: $otpCode)
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(.cyan)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .padding()
                        .onChange(of: otpCode) { _, newValue in
                            // Límite visual a 6 dígitos
                            if newValue.count > 6 {
                                otpCode = String(newValue.prefix(6))
                            }
                            
                            // Autoverificación al llegar a 6
                            if newValue.count == 6 {
                                // Pasamos un OnboardingViewModel vacío porque no crearemos perfil,
                                // solo lo usamos para cumplir con el requisito de la función.
                                authManager.verificarCodigo(codigo: newValue, onboardingDatos: OnboardingViewModel())
                            }
                        }
                    
                    // Botón para corregir el número si se equivocó
                    Button("Reintentar con otro número") {
                        // Limpiamos el ID para volver a la fase 1
                        authManager.verificationID = nil
                        otpCode = ""
                    }
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.top, 20)
                }
                
                Spacer()
                Spacer().frame(height: 40)
            }
        }
    }
}
