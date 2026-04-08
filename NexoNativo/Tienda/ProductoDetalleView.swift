import SwiftUI

struct ProductoDetalleView: View {
    let producto: Producto // Recibe el producto real
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    if let urlStr = producto.imagenURL, let url = URL(string: urlStr) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView().tint(.cyan)
                        }
                        .frame(height: 350)
                        .clipped()
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text(producto.nombre)
                            .font(.largeTitle).bold()
                            .foregroundColor(.white)
                        Text("$\(producto.precio, specifier: "%.2f") MXN")
                            .font(.title2).foregroundColor(.cyan)
                        
                        Divider().background(Color.white.opacity(0.3)).padding(.vertical)
                        
                        Text("Categoría: \(producto.categoriaEscaneada.capitalized)")
                            .font(.headline).foregroundColor(.white)
                        
                        Divider().background(Color.white.opacity(0.3)).padding(.vertical)
                        
                        // 👇 Muestra los atributos generados por IA mágicamente
                        Text("Características Únicas")
                            .font(.headline).foregroundColor(.cyan)
                            .padding(.bottom, 5)
                        
                        ForEach(producto.atributosDinamicos.sorted(by: >), id: \.key) { clave, valor in
                            HStack(alignment: .top) {
                                Text("• \(clave):")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                Text(valor)
                                    .foregroundColor(.gray)
                            }
                            .padding(.bottom, 2)
                        }
                    }
                    .padding()
                }
            }
        }
        .toolbarBackground(Color.black, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}