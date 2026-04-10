//
//  AmbientBackground.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI

struct AmbientBackground: View {
    @State private var animar = false
    
    var body: some View {
        ZStack {
            // Fondo base ultra oscuro
            Color(white: 0.02).ignoresSafeArea()
            
            // Luz 1: Cian en la parte superior izquierda
            Circle()
                .fill(Color.cyan.opacity(0.4))
                .frame(width: 300, height: 300)
                .offset(x: animar ? -100 : -50, y: animar ? -150 : -200)
                .blur(radius: 120) // 👈 El secreto del difuminado
            
            // Luz 2: Azul rey profundo en la parte inferior derecha
            Circle()
                .fill(Color.blue.opacity(0.5))
                .frame(width: 400, height: 400)
                .offset(x: animar ? 100 : 150, y: animar ? 200 : 150)
                .blur(radius: 150)
            
            // Luz 3: Un toque sutil en el centro
            Ellipse()
                .fill(Color.indigo.opacity(0.3))
                .frame(width: 250, height: 400)
                .rotationEffect(.degrees(animar ? 45 : 15))
                .offset(x: animar ? 50 : -50, y: animar ? -50 : 50)
                .blur(radius: 100)
        }
        .ignoresSafeArea()
        // La animación hace que respiren las luces
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animar.toggle()
            }
        }
    }
}