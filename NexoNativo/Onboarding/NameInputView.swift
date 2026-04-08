struct NameInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("¿Cómo te llamamos?")
                .font(.title2)
                .foregroundColor(.gray)
            
            // TextField minimalista sin bordes
            TextField("Tu nombre", text: $viewModel.name)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .focused($isTextFieldFocused)
                .submitLabel(.continue)
                .onSubmit {
                    if !viewModel.name.isEmpty {
                        viewModel.avanzar(a: .location)
                    }
                }
            
            Spacer()
            
            // Botón de continuar que solo aparece si ya escribió algo
            if !viewModel.name.isEmpty {
                Button(action: {
                    viewModel.avanzar(a: .location)
                }) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                }
                .transition(.scale.combined(with: .opacity))
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            // Activa el teclado automáticamente al entrar a esta pantalla
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextFieldFocused = true
            }
        }
    }
}