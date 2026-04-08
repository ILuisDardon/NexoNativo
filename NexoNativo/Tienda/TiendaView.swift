import SwiftUI

struct TiendaView: View {
    @StateObject private var viewModel = TiendaViewModel()
    let columnas = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if viewModel.productos.isEmpty {
                    VStack {
                        ProgressView().tint(.cyan)
                        Text("Buscando tesoros...").foregroundColor(.gray).padding()
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columnas, spacing: 15) {
                            ForEach(viewModel.productos) { producto in
                                NavigationLink(destination: ProductoDetalleView(producto: producto)) {
                                    VStack(alignment: .leading) {
                                        
                                        // Carga la imagen desde la URL de Firebase Storage
                                        if let urlStr = producto.imagenURL, let url = URL(string: urlStr) {
                                            AsyncImage(url: url) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: {
                                                Rectangle().fill(Color(white: 0.2)).overlay(ProgressView())
                                            }
                                            .frame(height: 180)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                        } else {
                                            Rectangle().fill(Color(white: 0.15))
                                                .frame(height: 180).cornerRadius(12)
                                                .overlay(Image(systemName: "photo").foregroundColor(.gray))
                                        }
                                        
                                        Text(producto.nombre)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        Text("$\(producto.precio, specifier: "%.2f") MXN")
                                            .font(.subheadline)
                                            .foregroundColor(.cyan)
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Catálogo B2B")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.escucharProductos() // Encendemos el radar
            }
        }
    }
}