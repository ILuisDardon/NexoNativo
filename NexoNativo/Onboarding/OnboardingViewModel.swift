//
//  OnboardingStep.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import SwiftUI
internal import Combine

enum OnboardingStep {
    case role
    case name
    case location
    case audio
    case narrative
    case businessDetails
    case auth
}

class OnboardingViewModel: ObservableObject {
    @Published var currentStep: OnboardingStep = .role
    @Published var rawTranscription: String = ""
    
    @Published var role: String = ""
    @Published var name: String = ""
    @Published var estado: String = ""
    @Published var phoneNumber: String = "+52"
    @Published var narrativaFinal: String = ""
    
    @Published var companyName: String = ""
    @Published var companyTaxID: String = ""
    @Published var companyDescription: String = ""
    @Published var companyWebsite: String = ""
    
    func avanzar(a paso: OnboardingStep) {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            self.currentStep = paso
        }
    }
    
    func siguientePasoInteligente() {
            switch currentStep {
            case .role:
                avanzar(a: .name)
            case .name:
                avanzar(a: .location)
            case .location:
                let rolLimpio = role.lowercased()
                if rolLimpio == "productor" || rolLimpio == "producer" {
                    avanzar(a: .audio)
                } else {
                    avanzar(a: .auth)
                }
            case .audio:
                avanzar(a: .narrative)
            case .narrative:
                avanzar(a: .auth)
            case .auth:
                let rolLimpio = role.lowercased()
                if rolLimpio == "productor" || rolLimpio == "producer" {
                    break
                } else {
                    avanzar(a: .businessDetails)
                }
            case .businessDetails:
                break
            }
        }
    
    func limpiarDatos() {
            self.currentStep = .role
            self.role = ""
            self.estado = ""
            self.phoneNumber = ""
            self.rawTranscription = ""
            self.narrativaFinal = ""
            self.companyName = ""
            self.companyDescription = ""
            self.companyWebsite = ""
        }
}
