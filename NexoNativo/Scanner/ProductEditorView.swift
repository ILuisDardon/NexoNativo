import SwiftUI
import FirebaseAuth

struct ProductEditorView: View {
    @Environment(\.dismiss) var dismiss
    let imagen: UIImage
    let categoria: String
    
    @StateObject private var aiManager = ProductAIManager()
    let dbManager = DatabaseManager()
    
    @State private var nombreProducto: String = ""
    @State private var precioIngresado: String = ""
    @State private var valoresDinamicos: [String: String] = [:]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if aiManager.isGenerating {
                VStack(spacing: 20) {
                    ProgressView().scaleEffect(1.5).tint(.cyan)
                    Text("IA analizando estructura de: \(categoria)...")
                        .foregroundColor(.gray)
                }
            } else {
                ScrollView {
                    VStack(spacing: 25) {
                        
                        // Foto Capturada
                        Image(uiImage: imagen)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 250)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.2), lineWidth: 1))
                            .padding(.horizontal)
                        
                        // Campos Base
                        VStack(spacing: 15) {
                            CustomTextField(placeholder: "Nombre del Producto (Ej. Blusa Monarca)", text: $nombreProducto)
                            
                            HStack {
                                Text("$")
                                    .font(.title2).bold().foregroundColor(.gray)
                                CustomTextField(placeholder: "Precio Sugerido: $\(aiManager.precioSugerido)", text: $precioIngresado)
                                    .keyboardType(.decimalPad)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Atributos Generados por IA
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Propiedades Específicas (\(categoria.capitalized))")
                                .font(.headline)
                                .foregroundColor(.cyan)
                            
                            ForEach(aiManager.camposGenerados, id: \.self) { campo in
                                CustomTextField(
                                    placeholder: campo, 
                                    text: Binding(
                                        get: { valoresDinamicos[campo] ?? "" },
                                        set: { valoresDinamicos[campo] = $0 }
                                    )
                                )
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(16)
                        .padding(.horizontal)
                        
                        // Botón Guardar
                        Button {
                            guardarProducto()
                        } label: {
                            Text("Confirmar y Subir")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .padding(.horizontal)
                        }
                        .padding(.top, 20)
                    }
                    .padding(.vertical)
                }
            }
        }
        .navigationTitle("Detalle Único")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                // Inicia la generación de campos apenas entra a la vista
                await aiManager.generarCampos(para: categoria)
                // Inicializamos el precio
                precioIngresado = String(format: "%.2f", aiManager.precioSugerido)
            }
        }
    }
    
    private func guardarProducto() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let nuevoProducto = Producto(
            vendorID: uid,
            nombre: nombreProducto.isEmpty ? categoria : nombreProducto,
            categoriaEscaneada: categoria,
            precio: Double(precioIngresado) ?? aiManager.precioSugerido,
            atributosDinamicos: valoresDinamicos,
            fechaCreacion: Date()
        )
        
        Task {
            try? await dbManager.guardarProducto(producto: nuevoProducto)
            // Aquí en un futuro cambiarías a la pestaña temporal "MisProductos"
            dismiss() // Por ahora cerramos el modal
        }
    }
}