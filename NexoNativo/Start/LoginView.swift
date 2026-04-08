import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var phoneNumber = ""
    @State private var otpCode = ""
    @State private var faseVerificacion = false // false = pedir tel, true = pedir OTP
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text(faseVerificacion ? "Verifica tu Identidad" : "Bienvenido de vuelta")
                    .font(.title).bold()
                    .foregroundColor(.white)
                
                if !faseVerificacion {
                    // Paso 1: Ingresar Teléfono
                    TextField("Número de teléfono", text: $phoneNumber)
                        .keyboardType(.phonePad)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                    
                    Button {
                        authManager.enviarSMS(numero: phoneNumber)
                        withAnimation { faseVerificacion = true }
                    } label: {
                        Text("Enviar Código")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                            .foregroundColor(.white)
                    }
                } else {
                    // Paso 2: Ingresar OTP
                    TextField("Código de 6 dígitos", text: $otpCode)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                    
                    Button {
                        // OJO: Aquí pasamos un ViewModel vacío o dummy porque
                        // al ser Login, no necesitamos guardar nuevos datos en Firestore
                        authManager.verificarCodigo(codigo: otpCode, onboardingDatos: OnboardingViewModel())
                    } label: {
                        Text("Entrar")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                            .foregroundColor(.white)
                    }
                    
                    Button("Reintentar número") {
                        withAnimation { faseVerificacion = false }
                    }
                    .font(.caption)
                    .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding(40)
        }
    }
}