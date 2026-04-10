//
//  MetricasViewModel.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import Foundation
import FirebaseFirestore
import FirebaseAuth
internal import Combine

@MainActor
class MetricasViewModel: ObservableObject {
    @Published var ingresosTotales: Double = 0
    @Published var vistasTotales: Int = 0
    @Published var totalVentas: Int = 0
    @Published var datosGrafica: [RendimientoMensual] = []
    @Published var isLoading = true
    
    private let db = Firestore.firestore()
    
    func cargarEstadisticasReales() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        self.isLoading = true
        
        do {
            // 1. Obtener Vistas de todos sus productos
            let productosSnapshot = try await db.collection("productos")
                .whereField("vendorID", isEqualTo: uid)
                .getDocuments()
            
            let vistas = productosSnapshot.documents.compactMap { $0.data()["vistas"] as? Int }.reduce(0, +)
            
            // 2. Obtener Pedidos (Ventas)
            let pedidosSnapshot = try await db.collection("pedidos")
                .whereField("vendedorID", isEqualTo: uid)
                .getDocuments()
            
            let pedidos = pedidosSnapshot.documents.compactMap { try? $0.data(as: Pedido.self) }
            
            // 3. Procesar datos para la UI
            self.vistasTotales = vistas
            self.totalVentas = pedidos.count
            self.ingresosTotales = pedidos.reduce(0) { $0 + $1.precio }
            
            // 4. Agrupar pedidos por mes para la gráfica
            procesarDatosGrafica(pedidos: pedidos)
            
            self.isLoading = false
        } catch {
            print("Error cargando métricas: \(error)")
            self.isLoading = false
        }
    }
    
    private func procesarDatosGrafica(pedidos: [Pedido]) {
        let calendar = Calendar.current
        let meses = ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]
        
        var conteoMensual: [Int: Int] = [:]
        
        for pedido in pedidos {
            let mes = calendar.component(.month, from: pedido.fechaCompra)
            conteoMensual[mes, default: 0] += 1
        }
        
        // Convertimos a nuestro modelo de gráfica
        self.datosGrafica = meses.enumerated().map { index, nombre in
            RendimientoMensual(mes: nombre, vistas: conteoMensual[index + 1] ?? 0)
        }
    }
}
