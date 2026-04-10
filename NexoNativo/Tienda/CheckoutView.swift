//
//  CheckoutView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import SwiftUI
import FirebaseAuth

struct CheckoutView: View {
    let producto: Producto
    @Binding var isPresented: Bool
    @Binding var compraExitosa: Bool
    
    @State private var numeroTarjeta = ""
    @State private var nombreTitular = ""
    @State private var fechaExpiracion = ""
    @State private var cvv = ""
    
    @State private var isProcessing = false
    @State private var mensajeError: String? = nil
    
    let dbManager = DatabaseManager()
    var comision: Double { producto.precio * 0.05 }
    var totalAPagar: Double { producto.precio + comision }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        
                        // 💳 TARJETA VIRTUAL ANIMADA
                        ZStack(alignment: .bottomLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.cyan.opacity(0.8), Color.blue]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .cyan.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            VStack(alignment: .leading, spacing: 20) {
                                HStack {
                                    Image(systemName: "contactless.radiowaves.right")
                                        .font(.title).foregroundColor(.white)
                                    Spacer()
                                    Text("B2B Pay")
                                        .font(.headline).bold().foregroundColor(.white).italic()
                                }
                                
                                Text(numeroTarjeta.isEmpty ? "•••• •••• •••• ••••" : formatCardNumber(numeroTarjeta))
                                    .font(.system(size: 22, weight: .semibold, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("TITULAR")
                                            .font(.caption2).foregroundColor(.white.opacity(0.7))
                                        Text(nombreTitular.isEmpty ? "NOMBRE DEL NEGOCIO" : nombreTitular.uppercased())
                                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    VStack(alignment: .leading) {
                                        Text("VENCE")
                                            .font(.caption2).foregroundColor(.white.opacity(0.7))
                                        Text(fechaExpiracion.isEmpty ? "MM/YY" : fechaExpiracion)
                                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                            .padding(24)
                        }
                        .frame(height: 220)
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        // 📝 FORMULARIO DE DATOS
                        VStack(spacing: 16) {
                            CustomTextField2(placeholder: "Nombre del Titular", text: $nombreTitular)
                            
                            CustomTextField2(placeholder: "Número de Tarjeta (16 dígitos)", text: $numeroTarjeta)
                                .keyboardType(.numberPad)
                                .onChange(of: numeroTarjeta) { _, newValue in
                                    if newValue.count > 16 { numeroTarjeta = String(newValue.prefix(16)) }
                                }
                            
                            HStack(spacing: 16) {
                                CustomTextField2(placeholder: "MM/YY", text: $fechaExpiracion)
                                    .keyboardType(.numbersAndPunctuation)
                                    .onChange(of: fechaExpiracion) { _, newValue in
                                        if newValue.count > 5 { fechaExpiracion = String(newValue.prefix(5)) }
                                    }
                                
                                CustomTextField2(placeholder: "CVV", text: $cvv)
                                    .keyboardType(.numberPad)
                                    .onChange(of: cvv) { _, newValue in
                                        if newValue.count > 4 { cvv = String(newValue.prefix(4)) }
                                    }
                            }
                        }
                        .padding(.horizontal)
                        
                        if let error = mensajeError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Subtotal (B2B)")
                                Spacer()
                                Text("$\(producto.precio, specifier: "%.2f")")
                            }
                            HStack {
                                Text("Comisión NexoNativo (5%)")
                                Spacer()
                                Text("$\(comision, specifier: "%.2f")")
                            }
                            Divider().background(Color.white.opacity(0.2))
                            HStack {
                                Text("Total a Pagar")
                                Spacer()
                                Text("$\(totalAPagar, specifier: "%.2f") MXN")
                                    .bold()
                                    .foregroundColor(.cyan)
                            }
                        }
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
                        .padding(.horizontal)
                        
                        Spacer()
                        Button(action: {
                            procesarPago()
                        }) {
                            HStack {
                                if isProcessing {
                                    ProgressView().tint(.white)
                                    Text(" Procesando al servidor...")
                                } else {
                                    Image(systemName: "lock.fill")
                                    Text("Pagar $\(totalAPagar, specifier: "%.2f") MXN")
                                }
                            }
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(formularioValido() ? Color.blue : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                        .disabled(!formularioValido() || isProcessing)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Checkout B2B")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancelar") { isPresented = false }
                        .foregroundColor(.gray)
                }
            }
        }
    }
    
    // Validaciones y formato
    private func formularioValido() -> Bool {
        return numeroTarjeta.count >= 15 && !nombreTitular.isEmpty && fechaExpiracion.count >= 4 && cvv.count >= 3
    }
    
    private func formatCardNumber(_ number: String) -> String {
        var formatted = ""
        for (index, char) in number.enumerated() {
            if index > 0 && index % 4 == 0 { formatted += " " }
            formatted.append(char)
        }
        return formatted
    }
    
    // El motor que llama a la base de datos
    private func procesarPago() {
        guard let compradorID = Auth.auth().currentUser?.uid else { return }
        isProcessing = true
        mensajeError = nil
        
        Task {
            // Simulamos 2 segundos de conexión bancaria para darle realismo
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            do {
                try await dbManager.procesarCompraSegura(producto: producto, compradorID: compradorID)
                
                await MainActor.run {
                    self.isProcessing = false
                    self.compraExitosa = true
                    self.isPresented = false // Cierra la pasarela
                }
            } catch {
                await MainActor.run {
                    self.isProcessing = false
                    self.mensajeError = "El producto se agotó antes de confirmar el pago."
                }
            }
        }
    }
}

struct CustomTextField2: View {
    var placeholder: String
    @Binding var text: String
    
    var body: some View {
        TextField(placeholder, text: $text)
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            .foregroundColor(.white)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}
