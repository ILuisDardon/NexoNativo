//
//  ProductEditorView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//



//import SwiftUI
//import FirebaseAuth
//
//struct ProductEditorView: View {
//    let imagen: UIImage
//    let categoria: String
//    @Binding var isScannerPresented: Bool
//    
//    @StateObject private var aiManager = ProductAIManager()
//    let dbManager = DatabaseManager()
//    
//    @State private var mostrarPreview = false
//    @State private var nombreProducto: String = ""
//    @State private var precioIngresado: String = ""
//    @State private var seleccionesDinamicas: [String: String] = [:]
//    @State private var isUploading = false
//    @State private var stockInventario: Int = 1
//    
//    
//    var body: some View {
//        ZStack {
//            Color.black.ignoresSafeArea()
//            
//            ScrollView {
//                VStack(spacing: 25) {
//                    Image(uiImage: imagen)
//                        .resizable().scaledToFill().frame(height: 250)
//                        .clipShape(RoundedRectangle(cornerRadius: 16))
//                        .padding(.horizontal)
//                    
//                    VStack(spacing: 15) {
//                        TextField("Nombre del Producto", text: $nombreProducto)
//                            .padding().background(Color.white.opacity(0.1)).cornerRadius(12).foregroundColor(.white)
//                        
//                        HStack {
//                            Text("$").font(.title2).bold().foregroundColor(.gray)
//                            TextField("Precio: $\(aiManager.precioSugerido)", text: $precioIngresado)
//                                .keyboardType(.decimalPad)
//                                .padding().background(Color.white.opacity(0.1)).cornerRadius(12).foregroundColor(.white)
//                        }
//                        
//                        HStack {
//                            Text("📦 Stock disponible:")
//                                .foregroundColor(.gray)
//                            Spacer()
//                            Text("\(stockInventario) unidades")
//                                .bold()
//                                .foregroundColor(.white)
//                            
//                            Stepper("", value: $stockInventario, in: 1...1000)
//                                .labelsHidden() // Solo muestra los botones + y -
//                        }
//                        .padding()
//                        .background(Color.white.opacity(0.1))
//                        .cornerRadius(12)
//                        .padding(.horizontal)
//                    }
//                    .padding(.horizontal)
//                    
//                    VStack(alignment: .leading, spacing: 20) {
//                        Text("Propiedades (\(categoria))")
//                            .font(.headline).foregroundColor(.cyan)
//                        
//                        ForEach(aiManager.atributosGenerados, id: \.nombre) { atributo in
//                            HStack {
//                                Text(atributo.nombre).foregroundColor(.gray)
//                                Spacer()
//                                Picker(atributo.nombre, selection: Binding(
//                                    get: { seleccionesDinamicas[atributo.nombre] ?? atributo.opciones.first ?? "" },
//                                    set: { seleccionesDinamicas[atributo.nombre] = $0 }
//                                )) {
//                                    ForEach(atributo.opciones, id: \.self) { opcion in
//                                        Text(opcion).tag(opcion)
//                                    }
//                                }
//                                .tint(.white)
//                            }
//                            .padding()
//                            .background(Color.white.opacity(0.05))
//                            .cornerRadius(12)
//                        }
//                    }
//                    .padding()
//                    .background(Color.white.opacity(0.05))
//                    .cornerRadius(16)
//                    .padding(.horizontal)
//                    
//                    Button {
//                        mostrarPreview = true
//                    } label: {
//                        Text("Revisar y Previsualizar")
//                            .bold().frame(maxWidth: .infinity).padding()
//                            .background(Color.white.opacity(0.15)).foregroundColor(.white).cornerRadius(16).padding(.horizontal)
//                    }
//                }
//                .padding(.vertical)
//                .sheet(isPresented: $mostrarPreview) {
//                    PreviewProductoView(
//                        imagen: imagen,
//                        nombre: nombreProducto.isEmpty ? categoria : nombreProducto,
//                        precio: Double(precioIngresado) ?? aiManager.precioSugerido,
//                        accionConfirmar: {
//                            mostrarPreview = false
//                            // Pequeño retraso para que la animación del sheet se cierre suavemente
//                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
//                                guardarProducto()
//                            }
//                        }
//                    )
//                }
//            }
//            .disabled(isUploading || aiManager.isGenerating)
//            .blur(radius: (isUploading || aiManager.isGenerating) ? 5 : 0)
//            
//            if isUploading || aiManager.isGenerating {
//                VStack(spacing: 20) {
//                    ProgressView().scaleEffect(1.8).tint(.cyan)
//                    Text(isUploading ? "Subiendo tu obra maestra..." : "IA analizando estructura...")
//                        .font(.headline)
//                        .foregroundColor(.white)
//                        .padding(.top, 10)
//                }
//                .padding(40)
//                .background(.ultraThinMaterial)
//                .cornerRadius(24)
//            }
//        }
//        .navigationTitle("Detalles")
//        .navigationBarTitleDisplayMode(.inline)
//        .onAppear {
//            Task {
//                await aiManager.generarCampos(para: categoria)
//                precioIngresado = String(format: "%.0f", aiManager.precioSugerido)
//                for atributo in aiManager.atributosGenerados {
//                    seleccionesDinamicas[atributo.nombre] = atributo.opciones.first
//                }
//            }
//        }
//    }
//    
//    private func guardarProducto() {
//        guard let uid = Auth.auth().currentUser?.uid else { return }
//        self.isUploading = true
//        
//        Task {
//            do {
//                let urlImagen = try await dbManager.subirImagen(foto: imagen)
//                let nuevoProducto = Producto(
//                    vendorID: uid,
//                    nombre: nombreProducto.isEmpty ? categoria : nombreProducto,
//                    categoriaEscaneada: categoria,
//                    precio: Double(precioIngresado) ?? aiManager.precioSugerido,
//                    stock: stockInventario,
//                    atributosDinamicos: seleccionesDinamicas,
//                    fechaCreacion: Date(),
//                    imagenURL: urlImagen
//                )
//                try await dbManager.guardarProducto(producto: nuevoProducto)
//                
//                await MainActor.run {
//                    self.isUploading = false
//                    self.isScannerPresented = false
//                }
//            } catch {
//                await MainActor.run { self.isUploading = false }
//            }
//        }
//    }
//}
import SwiftUI
import FirebaseAuth

// 1. Estructura para manejar las especificaciones dinámicamente en la UI
struct EspecificacionItem: Identifiable, Equatable {
    let id = UUID()
    var clave: String
    var valor: String
}

struct ProductEditorView: View {
    let imagen: UIImage
    let categoria: String
    @Binding var isScannerPresented: Bool
    
    @StateObject private var aiManager = ProductAIManager()
    let dbManager = DatabaseManager()
    
    @State private var nombreProducto: String = ""
    @State private var precioIngresado: String = ""
    @State private var stockInventario: Int = 1
    
    // 👇 NUEVO: Sistema dinámico de especificaciones
    @State private var especificaciones: [EspecificacionItem] = []
    @State private var isUploading = false
    @State private var mostrarPreview = false
    
    // El "Menú Maestro" de características B2B opcionales
    let specsDisponibles = [
        "Material", "Técnica", "Dimensiones", "Peso",
        "Tiempo de Producción", "MOQ (Pedido Mínimo)",
        "Acabado", "Color", "Origen", "Certificación"
    ]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 25) {
                    
                    // FOTO DEL PRODUCTO
                    Image(uiImage: imagen)
                        .resizable().scaledToFill().frame(height: 250)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    
                    // DATOS PRINCIPALES
                    VStack(spacing: 15) {
                        CustomTextField(placeholder: "Nombre del Producto (Ej: Jarrón Oaxaca)", text: $nombreProducto)
                        
                        HStack(spacing: 15) {
                            HStack {
                                Text("$").font(.title3).bold().foregroundColor(.gray)
                                TextField("Precio", text: $precioIngresado)
                                    .keyboardType(.decimalPad)
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                            
                            HStack {
                                Text("Stock:")
                                    .foregroundColor(.gray).font(.subheadline)
                                Spacer()
                                Text("\(stockInventario)")
                                    .bold().foregroundColor(.white)
                                Stepper("", value: $stockInventario, in: 1...1000)
                                    .labelsHidden()
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    
                    // 👇 EL NUEVO MOTOR DE ESPECIFICACIONES DINÁMICAS
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Text("Ficha Técnica (\(categoria))")
                                .font(.headline).foregroundColor(.cyan)
                            Spacer()
                            
                            // EL BOTÓN "+" CON EL MENÚ DESPLEGABLE
                            Menu {
                                // Filtramos para no mostrar las que ya están en la lista
                                ForEach(specsDisponibles.filter { spec in !especificaciones.contains(where: { $0.clave == spec }) }, id: \.self) { spec in
                                    Button(spec) {
                                        withAnimation { especificaciones.append(EspecificacionItem(clave: spec, valor: "")) }
                                    }
                                }
                                Divider()
                                Button("Añadir Personalizada...") {
                                    withAnimation { especificaciones.append(EspecificacionItem(clave: "", valor: "")) }
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.blue)
                            }
                        }
                        
                        if especificaciones.isEmpty {
                            Text("No hay especificaciones. Añade detalles para los compradores B2B.")
                                .font(.caption).foregroundColor(.gray)
                                .italic()
                        } else {
                            VStack(spacing: 12) {
                                ForEach($especificaciones) { $spec in
                                    HStack(spacing: 12) {
                                        // Botón Eliminar
                                        Button(action: {
                                            withAnimation { especificaciones.removeAll { $0.id == spec.id } }
                                        }) {
                                            Image(systemName: "minus.circle.fill")
                                                .font(.title3)
                                                .foregroundColor(.red.opacity(0.8))
                                        }
                                        
                                        // Clave (Ej: "Material")
                                        TextField("Propiedad", text: $spec.clave)
                                            .font(.subheadline)
                                            .foregroundColor(.cyan)
                                            .frame(width: 100)
                                        
                                        Divider().background(Color.white.opacity(0.2))
                                        
                                        // Valor (Ej: "Barro Negro")
                                        TextField("Ej: 15 cm, Algodón...", text: $spec.valor)
                                            .font(.subheadline.bold())
                                            .foregroundColor(.white)
                                    }
                                    .padding(12)
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // BOTÓN DE PREVISUALIZAR
                    Button {
                        mostrarPreview = true
                    } label: {
                        Text("Revisar y Previsualizar")
                            .bold().frame(maxWidth: .infinity).padding()
                            .background(Color.white.opacity(0.15)).foregroundColor(.white).cornerRadius(16).padding(.horizontal)
                    }
                    .padding(.bottom, 30)
                }
                .padding(.vertical)
            }
            .disabled(isUploading || aiManager.isGenerating)
            .blur(radius: (isUploading || aiManager.isGenerating) ? 5 : 0)
            
            // CAPA FLOTANTE DE CARGA
            if isUploading || aiManager.isGenerating {
                VStack(spacing: 20) {
                    ProgressView().scaleEffect(1.8).tint(.cyan)
                    Text(isUploading ? "Publicando en el catálogo..." : "IA detectando características...")
                        .font(.headline).foregroundColor(.white).padding(.top, 10)
                }
                .padding(40).background(.ultraThinMaterial).cornerRadius(24)
            }
        }
        .navigationTitle("Detalles")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await aiManager.generarCampos(para: categoria)
                precioIngresado = String(format: "%.2f", aiManager.precioSugerido)
                
                // 👇 Transformamos las sugerencias de la IA a nuestra lista editable
                var specsIA: [EspecificacionItem] = []
                for atributo in aiManager.atributosGenerados {
                    specsIA.append(EspecificacionItem(clave: atributo.nombre, valor: atributo.opciones.first ?? ""))
                }
                self.especificaciones = specsIA
            }
        }
        .sheet(isPresented: $mostrarPreview) {
            PreviewProductoView(
                imagen: imagen,
                nombre: nombreProducto.isEmpty ? categoria : nombreProducto,
                precio: Double(precioIngresado) ?? aiManager.precioSugerido,
                accionConfirmar: {
                    mostrarPreview = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        guardarProducto()
                    }
                }
            )
        }
    }
    
    private func guardarProducto() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        self.isUploading = true
        
        // Empaquetamos la lista dinámica en un Diccionario para Firebase
        var specsLimpias: [String: String] = [:]
        for spec in especificaciones {
            if !spec.clave.trimmingCharacters(in: .whitespaces).isEmpty {
                specsLimpias[spec.clave] = spec.valor.isEmpty ? "No especificado" : spec.valor
            }
        }
        
        Task {
            do {
                let urlImagen = try await dbManager.subirImagen(foto: imagen)
                let nuevoProducto = Producto(
                    vendorID: uid,
                    nombre: nombreProducto.isEmpty ? categoria : nombreProducto,
                    categoriaEscaneada: categoria,
                    precio: Double(precioIngresado) ?? aiManager.precioSugerido,
                    stock: stockInventario,
                    atributosDinamicos: specsLimpias, // 👈 Se guardan las limpias
                    fechaCreacion: Date(),
                    imagenURL: urlImagen
                )
                try await dbManager.guardarProducto(producto: nuevoProducto)
                
                await MainActor.run {
                    self.isUploading = false
                    self.isScannerPresented = false
                }
            } catch {
                await MainActor.run { self.isUploading = false }
            }
        }
    }
}
