//
//  RendimientoMensual.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI
import Charts // 👈 ¡El secreto para gráficas nativas increíbles!
internal import Combine

// MARK: - 1. Modelos de Datos (Preparados para Firestore)
struct RendimientoMensual: Identifiable {
    let id = UUID()
    let mes: String
    let vistas: Int
}

struct ActividadReciente: Identifiable {
    let id = UUID()
    let icono: String
    let color: Color
    let titulo: String
    let tiempo: String
}

// MARK: - 4. Componentes Visuales Reutilizables

struct MetricaMiniCard: View {
    let titulo: String
    let valor: String
    let icono: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icono)
                    .font(.title3)
                    .foregroundColor(color)
                    .padding(8)
                    .background(color.opacity(0.2))
                    .clipShape(Circle())
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(valor)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text(titulo)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.05))
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}

struct ActividadRowView: View {
    let actividad: ActividadReciente
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: actividad.icono)
                .font(.title2)
                .foregroundColor(actividad.color)
                .frame(width: 45, height: 45)
                .background(Color.white.opacity(0.05))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(actividad.titulo)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(actividad.tiempo)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.03))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.05), lineWidth: 1))
    }
}
