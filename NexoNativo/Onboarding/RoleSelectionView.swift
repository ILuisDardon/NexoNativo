struct RoleSelectionView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Text("¿Cómo te unes a NexoNativo?")
                .font(.title).bold()
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 20) {
                // Tarjeta de Productor
                Button(action: {
                    viewModel.role = "producer"
                    viewModel.avanzar(a: .name)
                }) {
                    RoleCard(icon: "leaf.fill", title: "Soy Productor", description: "Quiero vender mis creaciones a un precio justo.")
                }
                
                // Tarjeta de Comprador
                Button(action: {
                    viewModel.role = "buyer"
                    viewModel.avanzar(a: .name)
                }) {
                    RoleCard(icon: "building.2.fill", title: "Soy Comprador", description: "Busco impacto social y volumen corporativo.")
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
    }
}

// Componente visual reutilizable para las tarjetas
struct RoleCard: View {
    var icon: String
    var title: String
    var description: String
    
    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(white: 0.2), lineWidth: 1)
        )
    }
}