//
//  ContentView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 07/04/26.
//

import SwiftUI

struct ScannerView: View {
    // Variables de estado para hacer la interfaz interactiva
    @State private var estimatedWeight: Double = 2.4
    @State private var productionDays: Int = 12
    
    // Variables calculadas (Mock del algoritmo ético)
    let materialCost: Double = 450.0
    var laborCost: Double {
        // Calculamos un costo base diario por labor
        Double(productionDays) * 83.33
    }
    var suggestedPrice: Double { materialCost + laborCost }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fondo oscuro nativo
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    
                    // 1. Visor de la Cámara (Placeholder)
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(white: 0.1))
                            .frame(height: 320)
                        
                        // Símbolo de escaneo
                        Image(systemName: "viewfinder")
                            .font(.system(size: 80, weight: .ultraLight))
                            .foregroundColor(.blue)
                        
                        // Insignia predictiva de Core ML
                        VStack {
                            Spacer()
                            Text("􀎡 Textil Tejido (98% Confianza)")
                                .font(.caption).bold()
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.blue.opacity(0.8))
                                .clipShape(Capsule())
                                .padding(.bottom, 16)
                        }
                    }
                    .padding(.horizontal)
                    
                    // 2. Controles de Variables Operativas
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // Control de Peso
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("PESO ESTIMADO")
                                    .font(.caption).bold()
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(String(format: "%.1f kg", estimatedWeight))
                                    .bold()
                            }
                            Slider(value: $estimatedWeight, in: 0.5...10.0, step: 0.1)
                                .tint(.blue)
                        }
                        
                        // Control de Tiempo de Producción
                        VStack(alignment: .leading, spacing: 8) {
                            Text("TIEMPO DE PRODUCCIÓN")
                                .font(.caption).bold()
                                .foregroundColor(.gray)
                            
                            HStack {
                                Button(action: { if productionDays > 1 { productionDays -= 1 } }) {
                                    Image(systemName: "minus.rectangle.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(Color(white: 0.2))
                                }
                                Spacer()
                                VStack {
                                    Text("\(productionDays)")
                                        .font(.title2).bold()
                                    Text("DÍAS")
                                        .font(.caption2).foregroundColor(.gray)
                                }
                                Spacer()
                                Button(action: { productionDays += 1 }) {
                                    Image(systemName: "plus.rectangle.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(Color(white: 0.2))
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
                    
                    // 3. Tarjeta Inferior: Calculadora de Precio
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("PRECIO JUSTO SUGERIDO")
                                .font(.caption).bold()
                                .foregroundColor(.gray)
                            Spacer()
                            Text("AI SUGGESTION")
                                .font(.caption2).bold()
                                .foregroundColor(.red)
                        }
                        
                        Text(String(format: "$%.2f MXN", suggestedPrice))
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 40) {
                            VStack(alignment: .leading) {
                                Text("􀐚 MATERIALES")
                                    .font(.caption2).foregroundColor(.gray)
                                Text(String(format: "$%.2f", materialCost))
                                    .font(.subheadline).bold()
                            }
                            VStack(alignment: .leading) {
                                Text("􀀀 MANO DE OBRA")
                                    .font(.caption2).foregroundColor(.gray)
                                Text(String(format: "$%.2f", laborCost))
                                    .font(.subheadline).bold()
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(20)
                    .background(Color(white: 0.08))
                    .cornerRadius(20)
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("Escanear productos")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
