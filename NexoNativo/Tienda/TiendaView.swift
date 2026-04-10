//
//  TiendaView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI

struct TiendaView: View {
    @StateObject private var viewModel = TiendaViewModel()
    let columnas = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // FONDO TOTAL: Esto elimina la barra blanca al ignorar el fondo del TabView
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    // 1. SELECTOR DE CATEGORÍAS (Horizontal)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(viewModel.categorias, id: \.self) { cat in
                                CategoryChip(titulo: cat, isSelected: viewModel.categoriaSeleccionada == cat) {
                                    withAnimation(.spring()) {
                                        viewModel.categoriaSeleccionada = cat
                                        viewModel.filtrar()
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 15)
                    }
                    .background(Color.black)
                    
                    if viewModel.productosFiltrados.isEmpty {
                        VStack {
                            Spacer()
                            Image(systemName: "bag.badge.questionmark")
                                .font(.system(size: 50)).foregroundColor(.gray)
                            Text("No hay productos en esta categoría")
                                .foregroundColor(.gray).padding()
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columnas, spacing: 20) {
                                ForEach(viewModel.productosFiltrados) { producto in
                                    NavigationLink(destination: ProductoDetalleView(producto: producto)) {
                                        ProductoCard(producto: producto)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 100)
                        }
                    }
                }
            }
            .navigationTitle("NexoNativo")
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            viewModel.escucharProductos()
        }
    }
}

struct CategoryChip: View {
    let titulo: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(titulo)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(isSelected ? Color.cyan : Color.white.opacity(0.1))
                .clipShape(Capsule())
        }
    }
}
struct ProductoCard: View {
    let producto: Producto
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            
            GeometryReader { geo in
                if let urlStr = producto.imagenURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { image in
                        image.resizable()
                             .aspectRatio(contentMode: .fill)
                             .frame(width: geo.size.width, height: geo.size.height)
                             .clipped()
                    } placeholder: {
                        Rectangle().fill(Color(white: 0.15))
                    }
                } else {
                    Rectangle().fill(Color(white: 0.15))
                }
            }
            
            LinearGradient(
                gradient: Gradient(colors: [.clear, .black.opacity(0.95)]),
                startPoint: .center,
                endPoint: .bottom
            )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(producto.nombre)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text("$\(producto.precio, specifier: "%.2f") MXN")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.cyan)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 16)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}
