import SwiftUI
import FirebaseAuth

struct ContentView: View {
    // AQUÍ NACE EL AUTH MANAGER PARA TODA LA APP
    @StateObject private var authManager = AuthManager()
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                // Si ya inició sesión, lo mandamos a su casa
                MainTabView()
                    .transition(.opacity)
            } else {
                // Si no, le mostramos el Onboarding
                OnboardingView()
                    // Le inyectamos el authManager para que las pantallas de adentro puedan usarlo
                    .environmentObject(authManager)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: authManager.isAuthenticated)
        .onOpenURL { url in
            // Movimos el atrapador de URLs de Firebase aquí
            if Auth.auth().canHandle(url) {
                print("✅ Redireccionamiento de Firebase atrapado con éxito")
            }
        }
    }
}