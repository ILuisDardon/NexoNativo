import Foundation
import FoundationModels
import SwiftUI
internal import Combine

// Estructura limpia (SIN @Generable para evitar el bug de Xcode)
struct AtributoIA: Hashable {
    var nombre: String
    var opciones: [String]
}

// Estructura plana y segura para la IA de Apple
@Generable
struct PlantillaProductoIA {
    @Guide(description: "Lista de 3 a 4 características. Formato exacto por elemento: 'Nombre: Opcion1, Opcion2, Opcion3' (ej: 'Talla: S, M, L, XL').")
    var atributosCrudos: [String]
    
    @Guide(description: "Precio justo sugerido en MXN.")
    var precioSugerido: Double
}

@MainActor
class ProductAIManager: ObservableObject {
    @Published var isGenerating = false
    @Published var atributosGenerados: [AtributoIA] = []
    @Published var precioSugerido: Double = 0.0
    
    func generarCampos(para categoria: String) async {
        self.isGenerating = true
        
        guard SystemLanguageModel.default.availability == .available else {
            // Respaldo de emergencia
            self.atributosGenerados = [
                AtributoIA(nombre: "Material", opciones: ["Barro", "Cerámica", "Madera", "Textil"]),
                AtributoIA(nombre: "Color", opciones: ["Negro", "Blanco", "Rojo", "Natural"])
            ]
            self.precioSugerido = 450.0
            self.isGenerating = false
            return
        }
        
        do {
            let prompt = """
            Eres un tasador experto de productos B2B.
            El usuario va a vender: '\(categoria)'.
            Genera los atributos clave. Devuelve los atributos en el formato exacto solicitado.
            """
            
            let session = LanguageModelSession()
            let respuesta = try await session.respond(to: prompt, generating: PlantillaProductoIA.self)
            
            // 👇 AQUÍ SEPARAMOS EL TEXTO DE LA IA EN OPCIONES REALES PARA TUS PICKERS
            var parsedAtributos: [AtributoIA] = []
            
            for crudo in respuesta.content.atributosCrudos {
                let partes = crudo.components(separatedBy: ":")
                if partes.count == 2 {
                    let nombre = partes[0].trimmingCharacters(in: .whitespaces)
                    let opcionesCrudas = partes[1].components(separatedBy: ",")
                    let opcionesLimpias = opcionesCrudas.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                    
                    if !opcionesLimpias.isEmpty {
                        parsedAtributos.append(AtributoIA(nombre: nombre, opciones: opcionesLimpias))
                    }
                }
            }
            
            self.atributosGenerados = parsedAtributos
            self.precioSugerido = respuesta.content.precioSugerido
            self.isGenerating = false
            
        } catch {
            print("❌ Error IA: \(error.localizedDescription)")
            self.isGenerating = false
        }
    }
}
