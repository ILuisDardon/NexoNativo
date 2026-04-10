//
//  BusinessProfileView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//
import SwiftUI

struct BusinessProfileView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        ZStack {
            AmbientBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text(viewModel.role == "Productor" ? "Datos de tu Taller" : "Datos de tu Empresa")
                    .font(.title2).bold()
                    .foregroundColor(.white)
                
                Text("Completa tu perfil B2B para generar confianza en la comunidad.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 15) {
                    CustomTextField(placeholder: viewModel.role == "Productor" ? "Nombre del Taller" : "Nombre de la Empresa", text: $viewModel.companyName)
                    
                    CustomTextField(placeholder: "Descripción (¿Qué haces/buscas?)", text: $viewModel.companyDescription)
                    
                    CustomTextField(placeholder: "Sitio Web o Instagram (Opcional)", text: $viewModel.companyWebsite)
                }
                .padding(.vertical)
                
                Button {
                    authManager.completarPerfilB2B(datos: viewModel)
                } label: {
                    Text("Finalizar Registro")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cyan)
                        .cornerRadius(12)
                        .foregroundColor(.black)
                }
                .disabled(viewModel.companyName.isEmpty)
                .opacity(viewModel.companyName.isEmpty ? 0.5 : 1.0)
                
                Spacer()
            }
            .padding(30)
        }
    }
}

struct CustomTextField: View {
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false // Por si luego lo usas para contraseñas
    
    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(.gray.opacity(0.5))
                    .padding(.leading, 15)
            }
            
            if isSecure {
                SecureField("", text: $text)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    .foregroundColor(.white)
            } else {
                TextField("", text: $text)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    .foregroundColor(.white)
                    .autocorrectionDisabled()
            }
        }
        .frame(height: 55)
    }
}
