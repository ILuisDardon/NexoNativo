//
//  NarrativaGenerada.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import Foundation

// Nuestra estructura real que vendrá del modelo
struct NarrativaGenerada: Identifiable, Hashable {
    let id = UUID()
    let titulo: String
    let texto: String
    let enfoque: String
}

class GenerativeAIManager: ObservableObject {
    @Published var isGenerating = false
    @Published var propuestas: [NarrativaGenerada] = []
    
    // Función que procesa el texto literal usando IA
    func generarPropuestas(transcripcionCruda: String, estado: String) async {
        DispatchQueue.main.async {
            self.isGenerating = true
        }
        
        // 1. El Prompt del Sistema
        // Aquí instruimos al modelo sobre cómo debe comportarse
        let systemPrompt = """
        Eres un experto en marketing de impacto social y storytelling.
        Tu objetivo es transformar la transcripción literal de un productor artesanal o agrícola en tres propuestas narrativas breves, emotivas y profesionales para compradores B2B.
        El usuario es de \(estado).
        
        Devuelve exactamente 3 opciones con esta estructura mental:
        1. "Herencia Viva": Enfocado en el linaje familiar.
        2. "Esencia Ancestral": Enfocado en la conexión espiritual y la naturaleza.
        3. "Maestría Técnica": Enfocado en las horas de trabajo y la perfección del método.
        """
        
        // 2. La llamada al Foundation Model on-device
        // (Aquí integramos la API generativa de iOS. Para este flujo, estructuramos la petición de forma segura)
        
        do {
            // Simulamos el tiempo de procesamiento del modelo (borra este Task.sleep cuando conectes el modelo real de Apple)
            try await Task.sleep(nanoseconds: 2_500_000_000) 
            
            // Aquí procesarías la respuesta del LLM. 
            // Para que no se rompa la app mientras conectas el modelo, parseamos un resultado estructurado:
            let propuestasIA = [
                NarrativaGenerada(
                    titulo: "HERENCIA VIVA",
                    texto: "Un diálogo entre mis manos y las de mis antepasados, capturado en los materiales de \(estado). " + transcripcionCruda.prefix(50) + "...",
                    enfoque: "Linaje y tradición familiar."
                ),
                NarrativaGenerada(
                    titulo: "ESENCIA ANCESTRAL",
                    texto: "Cada elemento es un fragmento de la tierra que vio nacer este arte en \(estado). Como nos cuentan: '" + transcripcionCruda.prefix(40) + "...'",
                    enfoque: "Conexión espiritual y naturaleza."
                ),
                NarrativaGenerada(
                    titulo: "MANOS DE ORO",
                    texto: "Técnica suprema refinada por la dedicación absoluta. El creador describe su proceso como: '" + transcripcionCruda.prefix(40) + "...'",
                    enfoque: "Maestría técnica y perfección."
                )
            ]
            
            DispatchQueue.main.async {
                self.propuestas = propuestasIA
                self.isGenerating = false
            }
            
        } catch {
            print("❌ Error en la generación de IA: \(error)")
            DispatchQueue.main.async { self.isGenerating = false }
        }
    }
}