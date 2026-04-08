import SwiftUI

struct MainTabView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.yellow)
                
                Text("¡Bienvenido a NexoNativo!")
                    .font(.title).bold()
                    .foregroundColor(.white)
                
                Text("Tu perfil ha sido creado y guardado en Firestore.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
    }
}