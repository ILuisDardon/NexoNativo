//
//  PedidosView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI

struct PedidosView: View {
    @StateObject private var viewModel = PedidosViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView().tint(.cyan).scaleEffect(1.5)
                } else if viewModel.misPedidos.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "shippingbox")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("Aún no tienes pedidos B2B.")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            ForEach(viewModel.misPedidos) { pedido in
                                NavigationLink(destination: RastreoPedidoView(pedido: pedido)) {
                                    PedidoCard(pedido: pedido)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                        .padding(.bottom, 100) // Espacio para el TabBar
                    }
                }
            }
            .navigationTitle("Mis Pedidos")
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                viewModel.escucharMisPedidos()
            }
        }
    }
}

// 📦 COMPONENTE: Tarjeta del Pedido
struct PedidoCard: View {
    let pedido: Pedido
    
    var body: some View {
        HStack(spacing: 15) {
            // Foto miniatura
            if let url = URL(string: pedido.imagenURL) {
                AsyncImage(url: url) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle().fill(Color.gray.opacity(0.3))
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(pedido.nombreProducto)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text("$\(pedido.precio, specifier: "%.2f") MXN")
                    .font(.subheadline).bold()
                    .foregroundColor(.cyan)
                
                // Etiqueta de Estado
                HStack {
                    Circle()
                        .fill(pedido.estado == "Entregado" ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                    Text(pedido.estado)
                        .font(.caption)
                        .foregroundColor(pedido.estado == "Entregado" ? .green : .orange)
                }
                .padding(.top, 4)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(12)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}


// 🚚 VISTA DE DETALLE: Logística y Rastreo
struct RastreoPedidoView: View {
    let pedido: Pedido
    
    var body: some View {
        ZStack {
            Color(white: 0.05).ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    
                    // HEADER DEL PRODUCTO
                    HStack(spacing: 16) {
                        if let url = URL(string: pedido.imagenURL) {
                            AsyncImage(url: url) { image in
                                image.resizable().aspectRatio(contentMode: .fill)
                            } placeholder: { Color.gray.opacity(0.3) }
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("ID: \(pedido.id?.prefix(8).uppercased() ?? "NX-001")")
                                .font(.caption).foregroundColor(.gray)
                            Text(pedido.nombreProducto)
                                .font(.headline).foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // LÍNEA DE TIEMPO (TIMELINE)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Logística B2B NexoNativo")
                            .font(.headline).foregroundColor(.cyan)
                            .padding(.bottom, 20)
                        
                        // Pasos del Tracking
                        TrackingStep(titulo: "Pago Confirmado", subtitulo: pedido.fechaCompra.formatted(date: .abbreviated, time: .shortened), isCompleted: true, isLast: false)
                        
                        TrackingStep(titulo: "Preparando Empaque", subtitulo: "El artesano está alistando tu envío", isCompleted: true, isLast: false)
                        
                        TrackingStep(titulo: "En Camino (Aduana)", subtitulo: "Pendiente de recolección", isCompleted: false, isLast: false)
                        
                        TrackingStep(titulo: "Entregado", subtitulo: "Firma requerida", isCompleted: false, isLast: true)
                    }
                    .padding(24)
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("Rastreo")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 🔵 COMPONENTE: Puntito y línea del tracking
struct TrackingStep: View {
    let titulo: String
    let subtitulo: String
    let isCompleted: Bool
    let isLast: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            // Columna Gráfica (Punto y Línea)
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? Color.cyan : Color.gray.opacity(0.3))
                        .frame(width: 16, height: 16)
                    if isCompleted {
                        Circle()
                            .stroke(Color(white: 0.05), lineWidth: 3)
                            .frame(width: 16, height: 16)
                    }
                }
                
                if !isLast {
                    Rectangle()
                        .fill(isCompleted ? Color.cyan.opacity(0.5) : Color.gray.opacity(0.2))
                        .frame(width: 2, height: 50)
                }
            }
            
            // Textos
            VStack(alignment: .leading, spacing: 4) {
                Text(titulo)
                    .font(.subheadline).bold()
                    .foregroundColor(isCompleted ? .white : .gray)
                Text(subtitulo)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.bottom, isLast ? 0 : 30)
            
            Spacer()
        }
    }
}
