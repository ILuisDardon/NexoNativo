//
//  OnboardingView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            AmbientBackground()
                .opacity(0.5)
                .ignoresSafeArea()
            
            switch viewModel.currentStep {
            case .role:
                RoleSelectionView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .name:
                NameInputView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .location:
                LocationInputView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .audio:
                AudioInputView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .narrative:
                NarrativeProposalView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .auth:
                AuthInputView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .businessDetails:
                BusinessProfileView(viewModel: viewModel)
                    .transition(transicionFluida)
            default:
                EmptyView()
            }
        }.onAppear {
            viewModel.limpiarDatos()
        }
    }
    
    
    // Una transición personalizada: entra por la derecha, sale por la izquierda
    private var transicionFluida: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }
}
