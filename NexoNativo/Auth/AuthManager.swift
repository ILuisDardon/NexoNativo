//
//  AuthManager.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
internal import Combine

class AuthManager: ObservableObject {
    @Published var userRole: String = ""
    @Published var verificationID: String?
    @Published var isAuthenticated = false
    @Published var telefonoVerificado = false
    @Published var isLoading = false
    @Published var isFirstTimeProducer = false
    
    private let db = Firestore.firestore()
    
    init() {
        if Auth.auth().currentUser != nil {
            self.isAuthenticated = true
        }
    }
    
    func enviarSMS(numero: String) {
        self.isLoading = true
        Auth.auth().settings?.isAppVerificationDisabledForTesting = true
        let numeroLimpio = numero.replacingOccurrences(of: " ", with: "")
        
        PhoneAuthProvider.provider().verifyPhoneNumber(numeroLimpio, uiDelegate: nil) { [weak self] ID, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let error = error {
                    print("❌ Error al enviar SMS: \(error.localizedDescription)")
                    return
                }
                self?.verificationID = ID
            }
        }
    }
    
    func verificarCodigo(codigo: String, onboardingDatos: OnboardingViewModel) {
            self.isLoading = true
            guard let verificationID = self.verificationID else {
                self.isLoading = false
                print("❌ Error: No hay ID de verificación en memoria")
                return
            }
            
            let credencial = PhoneAuthProvider.provider().credential(withVerificationID: verificationID, verificationCode: codigo)
            
            Auth.auth().signIn(with: credencial) { [weak self] resultado, error in
                
                if let error = error {
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        print("❌ Error en SMS: \(error.localizedDescription)")
                    }
                    return
                }
                
                guard let uid = resultado?.user.uid else {
                    DispatchQueue.main.async { self?.isLoading = false }
                    return
                }
                
                self?.db.collection("users").document(uid).getDocument { snapshot, error in
                    DispatchQueue.main.async {
                        if let error = error {
                            self?.isLoading = false
                            print("❌ Error de conexión: \(error.localizedDescription)")
                            return
                        }
                        
                        if let snapshot = snapshot, snapshot.exists, let data = snapshot.data() {
                            print("✅ Usuario existente. Entrando...")
                            self?.userRole = data["role"] as? String ?? "Comprador"
                            self?.isLoading = false
                            self?.isAuthenticated = true
                        } else {
                            print("🆕 Usuario nuevo. Creando base...")
                            self?.userRole = onboardingDatos.role
                            
                            self?.isLoading = false
                            
                            self?.guardarPerfilEnFirestore(uid: uid, datos: onboardingDatos)
                        }
                    }
                }
            }
        }
    
    private func guardarPerfilEnFirestore(uid: String, datos: OnboardingViewModel) {
            
            let biografia = datos.role == "Comprador" && datos.narrativaFinal.isEmpty
            ? "Comprador B2B registrado."
            : datos.narrativaFinal
            
            let rolLimpio = datos.role.lowercased()
            let esProductor = rolLimpio.contains("prod") || rolLimpio.contains("producer")
            
            let nuevoUsuario: [String: Any] = [
                "uid": uid,
                "role": datos.role,
                "fullName": datos.name,
                "phone": datos.phoneNumber,
                "location": ["state": datos.estado, "country": "México"],
                "biography": biografia,
                "isProfileComplete": esProductor,
                "createdAt": FieldValue.serverTimestamp()
            ]
            
            db.collection("users").document(uid).setData(nuevoUsuario) { error in
                if error == nil {
                    DispatchQueue.main.async {
                        self.telefonoVerificado = true
                        
                        if esProductor {
                            self.isFirstTimeProducer = true
                            self.isAuthenticated = true
                        }
                    }
                }
            }
        }
    
    func completarPerfilB2B(datos: OnboardingViewModel) {
            self.isLoading = true
            guard let uid = Auth.auth().currentUser?.uid else { return }
            
        var perfilB2B: [String: Any] = [
                "business": [
                    "name": datos.companyName,
                    "description": datos.companyDescription,
                    "website": datos.companyWebsite
                ],
                "isProfileComplete": true,
                "updatedAt": FieldValue.serverTimestamp()
            ]
        
        let rolLimpio = datos.role.lowercased()
                
                // 2. Solo si NO es productor, le inyectamos los datos de negocio
                if !rolLimpio.contains("prod") {
                    perfilB2B["business"] = [
                        "name": datos.companyName,
                        "description": datos.companyDescription,
                        "website": datos.companyWebsite
                    ]
                }
            
            db.collection("users").document(uid).setData(perfilB2B, merge: true) { error in
                DispatchQueue.main.async {
                    self.isLoading = false
                    if error == nil {
                        let rolLimpio = datos.role.lowercased()
                        if rolLimpio.contains("prod") {
                            self.isFirstTimeProducer = true
                        }
                        
                        self.userRole = datos.role
                        self.isAuthenticated = true
                    }
                }
            }
        }
    func cerrarSesion() {
            do {
                try Auth.auth().signOut()
                DispatchQueue.main.async {
                    self.isAuthenticated = false
                    self.isFirstTimeProducer = false
                    self.telefonoVerificado = false
                    self.userRole = ""
                    
                    self.verificationID = nil
                    
                }
                print("✅ Sesión y memoria de caché cerradas correctamente")
            } catch {
                print("❌ Error al cerrar sesión: \(error.localizedDescription)")
            }
        }
}
