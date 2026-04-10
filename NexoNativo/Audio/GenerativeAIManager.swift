//
//  NarrativaGenerada.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//


import Foundation
import FoundationModels // El motor oficial de Apple Intelligence
import SwiftUI
internal import Combine

@Generable
struct NarrativaDTO {
    @Guide(description: "El título corto y llamativo de la propuesta, ej: HERENCIA VIVA.")
    var titulo: String
    
    @Guide(description: "La historia en primera persona, mejorada y pulida con base en la transcripción.")
    var texto: String
    
    @Guide(description: "El enfoque principal de la propuesta, ej: Linaje y tradición familiar.")
    var enfoque: String
}

@Generable
struct RespuestaIA {
    @Guide(description: "Lista que contenga exactamente las 3 propuestas generadas.")
    var opciones: [NarrativaDTO]
}

// 2. Modelo de datos final para la Interfaz
struct NarrativaGenerada: Identifiable, Hashable {
    let id = UUID()
    let titulo: String
    let texto: String
    let enfoque: String
}

@MainActor
class GenerativeAIManager: ObservableObject {
    @Published var isGenerating = false
    @Published var propuestas: [NarrativaGenerada] = []
    @Published var errorMessage: String? = nil
    @Published var modoManual = false
    
    func generarPropuestas(transcripcionCruda: String, estado: String) async {
        self.isGenerating = true
        self.errorMessage = nil
        self.modoManual = false
        
        guard SystemLanguageModel.default.availability == .available else {
                    // 👈 SI NO ESTÁ DISPONIBLE, ACTIVAMOS EL MODO MANUAL
                    self.modoManual = true
                    self.isGenerating = false
                    return
                }
        
        
        guard SystemLanguageModel.default.availability == .available else {
            self.errorMessage = "Apple Intelligence no está disponible o activo en este dispositivo."
            self.isGenerating = false
            return
        }
        
        do {
            let instrucciones = """
            Eres un experto en marketing de impacto social y storytelling.
            Tu objetivo es transformar la transcripción de un productor artesanal de \(estado) en propuestas narrativas breves y profesionales.
            
            Genera 3 opciones con estos enfoques:
            1. "Herencia Viva": Enfocado en el linaje familiar.
            2. "Esencia Ancestral": Enfocado en la conexión espiritual.
            3. "Maestría Técnica": Enfocado en las horas de trabajo y perfección.
            """
            
            let session = LanguageModelSession()
            
            let userPrompt = "\(instrucciones)\n\nTranscribe y mejora esta historia cruda: \(transcripcionCruda)"
            
            let respuestaStruct = try await session.respond(to: userPrompt, generating: RespuestaIA.self)
            self.propuestas = respuestaStruct.content.opciones.map { dto in
                NarrativaGenerada(titulo: dto.titulo, texto: dto.texto, enfoque: dto.enfoque)
            }
            
            self.isGenerating = false
            
        } catch {
            self.modoManual = true
            print("❌ Error en FoundationModels: \(error.localizedDescription)")
            self.errorMessage = "Hubo un error procesando tu historia con la IA del dispositivo. Intenta de nuevo."
            self.isGenerating = false
        }
    }
}
