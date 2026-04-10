//
//  RoleSelectionView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import SwiftUI

struct RoleSelectionView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        ZStack {
            
            AmbientBackground()
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                VStack(spacing: 12) {
                    Text("¿Cómo te unes a")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Text("NexoNativo?")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                }
                .multilineTextAlignment(.center)
                
                VStack(spacing: 20) {
                    
                    RoleCard(
                        icon: "leaf.fill",
                        title: "Soy Productor",
                        description: "Quiero vender mis creaciones a un precio justo."
                    ) {
                        viewModel.role = "producer"
                        viewModel.siguientePasoInteligente()
                    }
                    
                    // Comprador
                    RoleCard(
                        icon: "building.2.fill",
                        title: "Soy Comprador",
                        description: "Busco impacto social y volumen corporativo."
                    ) {
                        viewModel.role = "buyer"
                        viewModel.siguientePasoInteligente()
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
}

struct RoleCard: View {
    var icon: String
    var title: String
    var description: String
    var action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray.opacity(0.6))
            }
            .padding()
            .background(
                ZStack {
                    Color(white: 0.08)
                    
                    // efecto glass ligero
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white.opacity(0.03))
                }
            )
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 6)
            .scaleEffect(isPressed ? 0.97 : 1)
            .opacity(isPressed ? 0.85 : 1)
            .animation(.easeInOut(duration: 0.15), value: isPressed)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
