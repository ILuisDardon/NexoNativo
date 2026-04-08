import SwiftUI

struct AuthInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var authManager = AuthManager()
    
    @State private var phoneNumber: String = "+52"
    @State private var smsCode: String = ""
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Text(authManager.verificationID == nil ? "Tu número es tu llave" : "Ingresa el código")
                .font(.title).bold()
                .foregroundColor(.white)
            
            Text(authManager.verificationID == nil ? "Te enviaremos un código seguro por SMS.\nSin contraseñas que recordar." : "Enviamos un SMS al \(phoneNumber)")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            if authManager.verificationID == nil {
                // FASE 1: Ingresar Teléfono
                TextField("Número telefónico", text: $phoneNumber)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .keyboardType(.phonePad)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Button(action: {
                    authManager.enviarSMS(numero: phoneNumber)
                }) {
                    Text("Enviar Código")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(16)
                        .padding(.horizontal, 40)
                }
            } else {
                // FASE 2: Ingresar el OTP (Código SMS)
                TextField("- - - - - -", text: $smsCode)
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(.cyan)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .padding()
                    .onChange(of: smsCode) { _, newValue in
                        // Autoverificar cuando llegue a 6 dígitos
                        if newValue.count == 6 {
                            authManager.verificarCodigo(codigo: newValue, onboardingDatos: viewModel)
                        }
                    }
            }
            
            Spacer()
            
            // Animación de carga o éxito
            if authManager.isAuthenticated {
                VStack {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    Text("¡Bienvenido a NexoNativo!")
                        .foregroundColor(.white)
                        .padding(.top, 10)
                }
                .transition(.scale)
            }
            
            Spacer().frame(height: 40)
        }
    }
}