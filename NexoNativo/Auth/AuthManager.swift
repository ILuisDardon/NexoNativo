import Foundation
import FirebaseAuth
import FirebaseFirestore

class AuthManager: ObservableObject {
    @Published var verificationID: String?
    @Published var isAuthenticated = false
    
    private let db = Firestore.firestore()
    
    // 1. Pedir el SMS
    func enviarSMS(numero: String) {
        // En producción, el número debe llevar el código de país, ej: "+52" para México
        PhoneAuthProvider.provider().verifyPhoneNumber(numero, uiDelegate: nil) { [weak self] ID, error in
            if let error = error {
                print("❌ Error al enviar SMS: \(error.localizedDescription)")
                return
            }
            // Guardamos este ID, lo necesitamos para verificar el código después
            DispatchQueue.main.async {
                self?.verificationID = ID
            }
        }
    }
    
    // 2. Verificar el código ingresado
    func verificarCodigo(codigo: String, onboardingDatos: OnboardingViewModel) {
        guard let verificationID = verificationID else { return }
        
        let credencial = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: codigo
        )
        
        Auth.auth().signIn(with: credencial) { [weak self] resultado, error in
            if let error = error {
                print("❌ Código incorrecto: \(error.localizedDescription)")
                return
            }
            
            // ¡ÉXITO! El usuario ya está logueado. Ahora guardamos todo en Firestore.
            if let usuarioAutenticado = resultado?.user {
                self?.guardarPerfilEnFirestore(uid: usuarioAutenticado.uid, datos: onboardingDatos)
            }
        }
    }
    
    // 3. El guardado final en la base de datos
    private func guardarPerfilEnFirestore(uid: String, datos: OnboardingViewModel) {
        let nuevoUsuario: [String: Any] = [
            "uid": uid,
            "role": datos.role,
            "fullName": datos.name,
            "location": ["state": datos.estado, "country": "México"],
            "walletBalance": 0.0,
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        db.collection("users").document(uid).setData(nuevoUsuario) { error in
            if let error = error {
                print("❌ Error al crear perfil en Firestore: \(error.localizedDescription)")
            } else {
                print("✅ ¡Perfil creado magistralmente en Firestore!")
                DispatchQueue.main.async {
                    self.isAuthenticated = true
                }
            }
        }
    }
}