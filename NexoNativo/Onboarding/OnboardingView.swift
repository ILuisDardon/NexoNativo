struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            // Fondo oscuro profundo para toda la experiencia
            Color.black.ignoresSafeArea()
            
            // Máquina de estados visual
            switch viewModel.currentStep {
            case .role:
                RoleSelectionView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .name:
                NameInputView(viewModel: viewModel)
                    .transition(transicionFluida)
            case .location:
                Text("Globo 3D en construcción 🌍")
                    .foregroundColor(.white)
                    .transition(transicionFluida)
            default:
                EmptyView()
            }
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