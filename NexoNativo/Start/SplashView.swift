//
//  SplashView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI

struct SplashView: View {
    @State private var animar = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.6))
                    .frame(width: 300, height: 300)
                    .blur(radius: 60)
                    .offset(x: animar ? 100 : -100, y: animar ? -150 : 150)
                
                Circle()
                    .fill(Color.cyan.opacity(0.6))
                    .frame(width: 250, height: 250)
                    .blur(radius: 50)
                    .offset(x: animar ? -100 : 100, y: animar ? 150 : -150)
                
                Circle()
                    .fill(Color.green.opacity(0.4))
                    .frame(width: 200, height: 200)
                    .blur(radius: 40)
                    .offset(x: animar ? 50 : -50, y: animar ? -50 : 50)
            }
            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animar)
            
            VStack(spacing: 20) {
//                Image(systemName: "leaf.arrow.triangle.circlepath")
//                    .font(.system(size: 80, weight: .thin))
//                    .foregroundColor(.white)
//                    .shadow(color: .cyan, radius: 10)
                Image("loguito")
                    .resizable() // 👈 Permite que la imagen cambie de tamaño
                    .scaledToFit() // 👈 Evita que se estire feo, mantiene su proporción
                    .frame(width: 250, height: 250) // 👈 Cambia estos números según qué tan grande lo quieras
                    .clipShape(Circle())
                
                Text("NEXONATIVO")
                    .font(.largeTitle).bold()
                    .tracking(8)
                    .foregroundColor(.white)
            }
            .scaleEffect(animar ? 1.05 : 0.95)
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animar)
        }
        .onAppear {
            animar = true
        }
    }
}
