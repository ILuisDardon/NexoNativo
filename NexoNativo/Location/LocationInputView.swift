//
//  LocationInputView.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 08/04/26.
//

import SwiftUI
import MapKit

struct LocationInputView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    @State private var selectedEstado: Estado? = nil
    
    @State private var cameraPosition: MapCameraPosition = .camera(
        MapCamera(
            centerCoordinate: CLLocationCoordinate2D(latitude: 23.5, longitude: -102.0),
            distance: 5_000_000,
            heading: 0,
            pitch: 0
        )
    )
    
    var body: some View {
        ZStack {
            
            Map(position: $cameraPosition) {
                
                if let estado = selectedEstado {
                    let coord = CLLocationCoordinate2D(latitude: estado.lat, longitude: estado.lon)
                    
                    Annotation(estado.nombre, coordinate: coord) {
                        Circle()
                            .fill(Color.cyan)
                            .frame(width: 20, height: 20)
                            .shadow(color: .cyan, radius: 10)
                    }
                    
                    MapCircle(center: coord, radius: 50000) // 50 km aprox
                        .foregroundStyle(.cyan.opacity(0.3))
                }
            }
            .mapStyle(.imagery(elevation: .realistic))
            .overlay(
                Color.black.opacity(0.3)
            )
            .ignoresSafeArea()
            
            VStack {
                Text("\(viewModel.name), ¿en qué estado estás?")
                    .font(.title2).bold()
                    .foregroundColor(.white)
                    .padding(.top, 60)
                
                Spacer()
                
                Picker("Estado", selection: $selectedEstado) {
                    Text("Selecciona un estado").tag(Estado?.none)
                    
                    ForEach(estadosMexico) { estado in
                        Text(estado.nombre).tag(Optional(estado))
                    }
                }
                .pickerStyle(.wheel)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .padding()
                .onChange(of: selectedEstado) { _ , estado in
                    if let estado {
                        moverCamara(a: estado)
                    }
                }
                
                if let selectedEstado {
                    Button {
                        viewModel.estado = selectedEstado.nombre
                        viewModel.siguientePasoInteligente()
                    } label: {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.cyan)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    private func moverCamara(a estado: Estado) {
        withAnimation(.easeInOut(duration: 2.0)) {
            cameraPosition = .camera(
                MapCamera(
                    centerCoordinate: CLLocationCoordinate2D(latitude: estado.lat, longitude: estado.lon),
                    distance: 2_750_000,
                    heading: 0,
                    pitch: 45
                )
            )
        }
    }
}

struct Estado: Identifiable, Hashable {
    let id = UUID()
    let nombre: String
    let lat: Double
    let lon: Double
}

let estadosMexico: [Estado] = [
    Estado(nombre: "Aguascalientes", lat: 21.8853, lon: -102.2916),
    Estado(nombre: "Baja California", lat: 32.5149, lon: -117.0382),
    Estado(nombre: "Baja California Sur", lat: 24.1426, lon: -110.3128),
    Estado(nombre: "Campeche", lat: 19.8301, lon: -90.5349),
    Estado(nombre: "Chiapas", lat: 14.9018, lon: -92.2648),
    Estado(nombre: "Chihuahua", lat: 28.6320, lon: -106.0691),
    Estado(nombre: "Ciudad de México", lat: 19.4326, lon: -99.1332),
    Estado(nombre: "Coahuila", lat: 25.4267, lon: -101.0053),
    Estado(nombre: "Colima", lat: 19.2452, lon: -103.7241),
    Estado(nombre: "Durango", lat: 24.0277, lon: -104.6532),
    Estado(nombre: "Estado de México", lat: 19.2826, lon: -99.6557),
    Estado(nombre: "Guanajuato", lat: 21.0190, lon: -101.2574),
    Estado(nombre: "Guerrero", lat: 17.4392, lon: -99.5451),
    Estado(nombre: "Hidalgo", lat: 20.0911, lon: -98.7624),
    Estado(nombre: "Jalisco", lat: 20.6597, lon: -103.3496),
    Estado(nombre: "Michoacán", lat: 19.7008, lon: -101.1844),
    Estado(nombre: "Morelos", lat: 18.6813, lon: -99.1013),
    Estado(nombre: "Nayarit", lat: 21.7514, lon: -104.8455),
    Estado(nombre: "Nuevo León", lat: 25.6866, lon: -100.3161),
    Estado(nombre: "Oaxaca", lat: 17.0732, lon: -96.7266),
    Estado(nombre: "Puebla", lat: 19.0414, lon: -98.2063),
    Estado(nombre: "Querétaro", lat: 20.5888, lon: -100.3899),
    Estado(nombre: "Quintana Roo", lat: 21.1619, lon: -86.8515),
    Estado(nombre: "San Luis Potosí", lat: 22.1565, lon: -100.9855),
    Estado(nombre: "Sinaloa", lat: 24.8091, lon: -107.3940),
    Estado(nombre: "Sonora", lat: 29.0729, lon: -110.9559),
    Estado(nombre: "Tabasco", lat: 17.9892, lon: -92.9475),
    Estado(nombre: "Tamaulipas", lat: 23.7369, lon: -99.1411),
    Estado(nombre: "Tlaxcala", lat: 19.3139, lon: -98.2404),
    Estado(nombre: "Veracruz", lat: 19.1738, lon: -96.1342),
    Estado(nombre: "Yucatán", lat: 20.9674, lon: -89.5926),
    Estado(nombre: "Zacatecas", lat: 22.7709, lon: -102.5832)
]
