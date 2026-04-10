//
//  ProductoDetalleView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct ProductoDetalleView: View {
    let producto: Producto
    
    @EnvironmentObject var authManager: AuthManager
    @State private var isBuying = false
    @State private var compraExitosa = false
    
    let dbManager = DatabaseManager()
    
    @State private var vendedorNombre: String = "Cargando vendedor..."
    @State private var vendedorImagenURL: String? = nil
    @State private var mostrarCheckout = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    
                    // 📸 FOTO PRINCIPAL
                    if let urlStr = producto.imagenURL, let url = URL(string: urlStr) {
                        AsyncImage(url: url) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle().fill(Color(white: 0.15)).overlay(ProgressView().tint(.cyan))
                        }
                        .frame(height: 380)
                        .clipped()
                    }
                    
                    // 📋 DATOS DEL PRODUCTO
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // Encabezado
                        VStack(alignment: .leading, spacing: 8) {
                            Text(producto.categoriaEscaneada.uppercased())
                                .font(.caption).bold()
                                .foregroundColor(.gray)
                                .tracking(1.5)
                            
                            HStack(alignment: .top) {
                                Text(producto.nombre)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("$\(producto.precio, specifier: "%.0f")")
                                    .font(.title2).bold()
                                    .foregroundColor(.cyan)
                            }
                        }
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        // 🤝 TARJETA DEL VENDEDOR (Clicable)
                        NavigationLink(destination: PerfilPublicoVendedorView(vendorID: producto.vendorID)) {
                            HStack(spacing: 15) {
                                // Mini foto del vendedor
                                if let urlStr = vendedorImagenURL, let url = URL(string: urlStr) {
                                    AsyncImage(url: url) { image in
                                        image.resizable().aspectRatio(contentMode: .fill)
                                    } placeholder: { Color.gray }
                                        .frame(width: 50, height: 50)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .resizable().foregroundColor(.gray)
                                        .frame(width: 50, height: 50)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Vendido por")
                                        .font(.caption).foregroundColor(.gray)
                                    Text(vendedorNombre)
                                        .font(.headline).foregroundColor(.white)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(16)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // ✨ ATRIBUTOS IA
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Especificaciones")
                                .font(.title3).bold()
                                .foregroundColor(.white)
                            
                            VStack(spacing: 12) {
                                ForEach(producto.atributosDinamicos.sorted(by: >), id: \.key) { clave, valor in
                                    HStack {
                                        Text(clave)
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text(valor)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                    }
                                    Divider().background(Color.white.opacity(0.1))
                                }
                            }
                            .padding()
                            .background(Color(white: 0.1))
                            .cornerRadius(16)
                        }
                    }
                    .padding(24)
                }
                if !authManager.userRole.lowercased().contains("prod") {
                    VStack(spacing: 15) {
                        
                        HStack {
                            Circle().fill(producto.stock > 0 ? Color.green : Color.red).frame(width: 8, height: 8)
                            Text(producto.stock > 0 ? "\(producto.stock) unidades en stock" : "Agotado")
                                .font(.caption).bold()
                                .foregroundColor(producto.stock > 0 ? .green : .red)
                        }
                        
                        // BOTÓN QUE ABRE EL CHECKOUT
                        Button(action: {
                            mostrarCheckout = true // 👈 Abrimos la pasarela
                        }) {
                            HStack {
                                if compraExitosa {
                                    Image(systemName: "checkmark.seal.fill")
                                    Text("¡Compra Confirmada!")
                                } else {
                                    Image(systemName: "creditcard.fill")
                                    Text(producto.stock > 0 ? "Comprar B2B (Demo)" : "Sin Inventario")
                                }
                            }
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(compraExitosa ? Color.green : (producto.stock > 0 ? Color.cyan : Color.gray))
                            .foregroundColor(compraExitosa ? .white : (producto.stock > 0 ? .black : .white))
                            .cornerRadius(16)
                        }
                        .disabled(producto.stock == 0 || compraExitosa)
                    }
                    .padding(.top, 20)
                    
                    .sheet(isPresented: $mostrarCheckout) {
                        CheckoutView(producto: producto, isPresented: $mostrarCheckout, compraExitosa: $compraExitosa)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .task {
            if let uid = Auth.auth().currentUser?.uid, producto.vendorID != uid {
                    dbManager.registrarVista(productoID: producto.id ?? "")
                }
            do {
                let snapshot = try await Firestore.firestore().collection("users").document(producto.vendorID).getDocument()
                if let data = snapshot.data() {
                    self.vendedorNombre = data["fullName"] as? String ?? "Artesano"
                    self.vendedorImagenURL = data["profileImageURL"] as? String
                }
            } catch {
                print("Error descargando vendedor: \(error)")
            }
        }
    }
}

struct PerfilPublicoVendedorView: View {
    let vendorID: String
    
    @State private var nombre: String = "Cargando..."
    @State private var rol: String = ""
    @State private var biografia: String = ""
    @State private var profileImageURL: String? = nil
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 24) {
                if let urlStr = profileImageURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: { ProgressView() }
                        .frame(width: 140, height: 140)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.cyan, lineWidth: 3))
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable().foregroundColor(.gray)
                        .frame(width: 140, height: 140)
                }
                
                VStack(spacing: 8) {
                    Text(nombre)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(rol.capitalized)
                        .font(.headline)
                        .foregroundColor(.cyan)
                }
                
                if !biografia.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Su Historia")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("\"\(biografia)\"")
                            .font(.body)
                            .italic()
                            .foregroundColor(.gray)
                            .lineSpacing(6)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
                
                Spacer()
                
                Button(action: {
                }) {
                    HStack {
                        Image(systemName: "envelope.fill")
                        Text("Contactar Artesano")
                    }
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
                .padding(.bottom, 20)
            }
            .padding(.top, 40)
        }
        .navigationTitle("Perfil del Productor")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let snapshot = try? await Firestore.firestore().collection("users").document(vendorID).getDocument(),
               let data = snapshot.data() {
                self.nombre = data["fullName"] as? String ?? "Artesano"
                self.rol = data["role"] as? String ?? "Productor"
                self.biografia = data["biography"] as? String ?? ""
                self.profileImageURL = data["profileImageURL"] as? String
            }
        }
    }
}
