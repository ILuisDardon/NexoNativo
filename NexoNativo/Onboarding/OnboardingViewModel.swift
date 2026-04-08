//
//  OnboardingStep.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI

// Definimos los pasos exactos de tu flujo
enum OnboardingStep {
    case role
    case name
    case location // Aquí irá el globo 3D
    case audio
    case auth
}

// El cerebro que guarda los datos sin subirlos aún a Firebase
class OnboardingViewModel: ObservableObject {
    @Published var currentStep: OnboardingStep = .role
    
    @Published var role: String = "" // "producer" o "buyer"
    @Published var name: String = ""
    @Published var country: String = ""
    
    // Función para avanzar con una animación impecable
    func avanzar(a paso: OnboardingStep) {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0)) {
            self.currentStep = paso
        }
    }
}