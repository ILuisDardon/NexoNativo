//
//  PreviewProductoView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//

import SwiftUI

struct PreviewProductoView: View {
    let imagen: UIImage
    let nombre: String
    let precio: Double
    let accionConfirmar: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Así lo verán los compradores internacionales:")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.top, 20)
                    
                    // ESTO IMITA EXACTAMENTE A 'ProductoCard' DE LA TIENDA
                    ZStack(alignment: .bottomLeading) {
                        Image(uiImage: imagen)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 200, height: 260) // Tamaño de 1 columna
                            .clipped()
                        
                        LinearGradient(
                            gradient: Gradient(colors: [.clear, .black.opacity(0.95)]),
                            startPoint: .center,
                            endPoint: .bottom
                        )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(nombre)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Text("$\(precio, specifier: "%.2f") MXN")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.cyan)
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 16)
                    }
                    .frame(width: 200, height: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.15), lineWidth: 1))
                    .shadow(color: .black.opacity(0.4), radius: 15, y: 10)
                    
                    Spacer()
                    
                    VStack(spacing: 15) {
                        Button(action: accionConfirmar) {
                            HStack {
                                Image(systemName: "icloud.and.arrow.up.fill")
                                Text("Publicar en la Tienda")
                            }
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                        }
                        
                        Button("Volver a editar") {
                            dismiss()
                        }
                        .foregroundColor(.gray)
                    }
                    .padding(30)
                }
            }
            .navigationTitle("Vista Previa")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
