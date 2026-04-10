import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @StateObject private var authManager = AuthManager()
    @State private var mostrandoSplash = true
    
    var body: some View {
        Group {
            if mostrandoSplash {
                SplashView()
                    .transition(.opacity)
                    .onAppear {                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation(.easeOut(duration: 0.5)) {
                                mostrandoSplash = false
                            }
                        }
                    }
            } else if authManager.isAuthenticated {
                
                if authManager.isFirstTimeProducer {
                    FirstTimeScannerView()
                        .environmentObject(authManager)
                        .transition(.move(edge: .bottom))
                } else {
                    MainTabView()
                        .environmentObject(authManager)
                        .transition(.opacity)
                }
                
            } else {
                // Si no, a la puerta de entrada
                WelcomeView()
                    .environmentObject(authManager) // Inyectamos el manager a toda la rama
                    .transition(.opacity)
            }
        }
        .animation(.default, value: mostrandoSplash)
        .animation(.default, value: authManager.isAuthenticated)
    }
}
