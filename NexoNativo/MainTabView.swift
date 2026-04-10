//
//  MainTabView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI

struct MainTabView: View {
    @State private var tabSeleccionado = 0
    @State private var mostrarEscaner = false
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        TabView(selection: $tabSeleccionado) {
            
            Tab("Tienda", systemImage: "bag.fill", value: 0) {
                TiendaView()
            }
            
            Tab("Pedidos", systemImage: "shippingbox.fill", value: 1) {
                PedidosView()
            }
            
            if authManager.userRole.lowercased().contains("prod") {
                Tab("Escanear", systemImage: "plus.viewfinder", value: 2) {
                    Color.clear
                }
                
                Tab("Métricas", systemImage: "chart.bar.fill", value: 3) {
                    MetricasView()
                }
            }
            
            Tab("Perfil", systemImage: "person.crop.circle", value: 4) {
                PerfilView()
            }
        }
        .tint(.cyan)
        .toolbarBackground(.black, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .onChange(of: tabSeleccionado) { old, new in
            if new == 2 {
                mostrarEscaner = true
                tabSeleccionado = old
            }
        }
        .fullScreenCover(isPresented: $mostrarEscaner) {
            ScannerView(isPresented: $mostrarEscaner)
        }
    }
}
