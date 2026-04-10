//
//  MetricasView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//

import SwiftUI
import Charts

struct MetricasView: View {
    @StateObject private var viewModel = MetricasViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView("Calculando impacto...").tint(.cyan)
                } else {
                    ScrollView {
                        VStack(spacing: 25) {
                            HStack(spacing: 15) {
                                MetricaMiniCard(
                                    titulo: "Ingresos",
                                    valor: String(format: "$%.0f", viewModel.ingresosTotales),
                                    icono: "dollarsign.circle.fill",
                                    color: .green
                                )
                                MetricaMiniCard(
                                    titulo: "Vistas",
                                    valor: "\(viewModel.vistasTotales)",
                                    icono: "eye.fill",
                                    color: .cyan
                                )
                            }
                            .padding(.horizontal)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Rendimiento de Ventas")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Chart {
                                    ForEach(viewModel.datosGrafica) { dato in
                                        // 1. La línea de tendencia suave
                                        LineMark(
                                            x: .value("Mes", dato.mes),
                                            y: .value("Ventas", dato.vistas)
                                        )
                                        .interpolationMethod(.catmullRom) // Hace la curva elegante
                                        .foregroundStyle(Color.cyan)
                                        .lineStyle(StrokeStyle(lineWidth: 3))

                                        // 2. El sombreado degradado inferior
                                        AreaMark(
                                            x: .value("Mes", dato.mes),
                                            y: .value("Ventas", dato.vistas)
                                        )
                                        .interpolationMethod(.catmullRom)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Color.cyan.opacity(0.3), .clear],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                    }
                                }
                                .frame(height: 200)
                                // Configuración de los ejes para que no ensucien el diseño
                                .chartXAxis {
                                    AxisMarks(values: .automatic) { _ in
                                        AxisValueLabel().foregroundStyle(Color.gray)
                                    }
                                }
                                .chartYAxis {
                                    AxisMarks(position: .leading) { _ in
                                        AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                                        AxisValueLabel().foregroundStyle(Color.gray)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(20)
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("Tu Impacto")
            .task {
                await viewModel.cargarEstadisticasReales()
            }
        }
    }
}
