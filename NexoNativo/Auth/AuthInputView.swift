//
//  AuthInputView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import SwiftUI

struct AuthInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @EnvironmentObject var authManager: AuthManager
    
    @State private var telefonoLocal: String = ""
    @State private var smsCode: String = ""
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text(authManager.verificationID == nil ? "Tu número es tu llave" : "Ingresa el código")
                .font(.title).bold()
                .foregroundColor(.white)
            
            Text(authManager.verificationID == nil ? "Te enviaremos un código seguro por SMS.\nSin contraseñas que recordar." : "Enviamos un SMS al +52 \(telefonoLocal)")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            if authManager.isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
                        .scaleEffect(1.5)
                    Text("Conectando de forma segura...")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)
                
            } else if authManager.verificationID == nil {
                HStack(spacing: 15) {
                    Text("+52")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.gray)
                    
                    TextField("_ _ _ _ _ _ _ _ _ _", text: $telefonoLocal)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .keyboardType(.numberPad)
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.2), lineWidth: 1))
                .padding(.horizontal, 40)
                
                Button(action: {
                    let numeroCompleto = "+52" + telefonoLocal
                    viewModel.phoneNumber = numeroCompleto
                    authManager.enviarSMS(numero: numeroCompleto)
                }) {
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
                TextField("- - - - - -", text: $smsCode)
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(.cyan)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .padding()
                    .onChange(of: smsCode) { _, newValue in
                        if newValue.count > 6 {
                            smsCode = String(newValue.prefix(6))
                        }
                        if newValue.count == 6 {
                            authManager.verificarCodigo(codigo: newValue, onboardingDatos: viewModel)
                        }
                    }
            }
            
            Spacer()
        }
        .onChange(of: authManager.telefonoVerificado) { _, verificado in
            if verificado {
                viewModel.siguientePasoInteligente()
            }
        }
    }
}
