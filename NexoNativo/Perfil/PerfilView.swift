//
//  PerfilViewModel.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore
internal import Combine

@MainActor
class PerfilViewModel: ObservableObject {
    @Published var nombre: String = "Cargando..."
    @Published var rol: String = "..."
    @Published var profileImageURL: String? = nil
    @Published var isUploading = false
    @Published var biografia: String = ""
    
    func cargarDatos() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        Task {
            do {
                let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
                
                if let data = snapshot.data() {
                    self.nombre = data["fullName"] as? String ?? "Usuario"
                    self.rol = data["role"] as? String ?? "Productor"
                    self.profileImageURL = data["profileImageURL"] as? String
                    self.biografia = data["biography"] as? String ?? "Sin biografía aún."
                }
            } catch {
                print("❌ Error al descargar perfil: \(error.localizedDescription)")
            }
        }
    }
    
    func cambiarFoto(nuevaFoto: UIImage) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        self.isUploading = true
        
        do {
            let dbManager = DatabaseManager()
            let nuevaURL = try await dbManager.subirFotoPerfil(uid: uid, foto: nuevaFoto)
            self.profileImageURL = nuevaURL
        } catch {
            print("Error subiendo foto de perfil: \(error)")
        }
        
        self.isUploading = false
    }
}

struct PerfilView: View {
    @EnvironmentObject var authManager: AuthManager
    @StateObject private var viewModel = PerfilViewModel()
    
    // Variables para la galería
    @State private var seleccionGaleria: PhotosPickerItem? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    
                    // 📸 FOTO DE PERFIL CON BOTÓN DE EDITAR
                    PhotosPicker(selection: $seleccionGaleria, matching: .images, photoLibrary: .shared()) {
                        ZStack(alignment: .bottomTrailing) {
                            
                            if viewModel.isUploading {
                                ProgressView()
                                    .scaleEffect(1.5)
                                    .tint(.cyan)
                                    .frame(width: 120, height: 120)
                                    .background(Color.white.opacity(0.1))
                                    .clipShape(Circle())
                            } else if let urlStr = viewModel.profileImageURL, let url = URL(string: urlStr) {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.cyan, lineWidth: 2))
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .foregroundColor(.gray)
                                    .frame(width: 120, height: 120)
                            }
                            
                            Image(systemName: "camera.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.black)
                                .padding(8)
                                .background(Color.cyan)
                                .clipShape(Circle())
                                .offset(x: -5, y: -5)
                        }
                    }
                    .onChange(of: seleccionGaleria) { _, nuevoItem in
                        Task {
                            if let data = try? await nuevoItem?.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                await viewModel.cambiarFoto(nuevaFoto: uiImage)
                            }
                        }
                    }
                    
                    // DATOS DEL USUARIO
                    VStack(spacing: 5) {
                        Text(viewModel.nombre)
                            .font(.title).bold()
                            .foregroundColor(.white)
                        
                        Text(viewModel.rol.lowercased() == "buyer" ? "Comprador" : "Vendedor" )
                            .font(.headline)
                            .foregroundColor(.cyan)
                        
                        if !viewModel.biografia.isEmpty {
                            Text("\"\(viewModel.biografia)\"")
                                .font(.body)
                                .italic()
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 30)
                                .padding(.top, 10)
                        }
                    }
                    
                    Spacer()
                    
                    // BOTÓN DE CERRAR SESIÓN
                    Button(action: {
                        authManager.cerrarSesion() // Llama a tu nueva función
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Cerrar Sesión")
                        }
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.2))
                        .foregroundColor(.red)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.red, lineWidth: 1))
                        .padding(.horizontal, 40)
                    }
                    .padding(.bottom, 40)
                }
                .padding(.top, 40)
            }
            .navigationTitle("Mi Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.cargarDatos()
            }
        }
    }
}
