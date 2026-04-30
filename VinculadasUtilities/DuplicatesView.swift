//
//  DuplicatesView.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/9/26.
//

import SwiftUI

struct DuplicatesView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var isFullScreen = false
    @State private var searchText = ""
    @State private var scrollToId: String? = nil
    
    let dupeWords = ["ABUELA", "ADULTO", "ALDEA", "AMIGO", "ARROZ", "ASTURIAS", "AUTOBÚS", "AVENA", "BACALAO", "BAILANDO", "BALONCESTO", "BARCO", "BODEGA", "BOLETO", "BRAVA", "CABREADO", "CALLE", "CAMISETA", "CANTABRIA", "CANTANDO", "CEBOLLA", "CERVESA", "CIELO", "CINTAS", "CODO", "COLEGA", "COMIENDO", "CONCEBIR", "CUIDAD", "CÉSPED", "DESEAR", "DIBUJANDO", "ENTREGAR", "ERES", "ES", "ESCRIBIENDO", "ESPERAR", "FALDA", "FLOR", "FRESCO", "GAFAS DE SOL", "GRANDE", "GRITANDO", "GUANTES", "GUIRNALDAS", "HERMANA", "HOY", "HUEVOS", "JABÓN", "JARDÍN", "LEYENDO", "LLEVAR", "MADRE", "MAESTRO", "MAR", "MEDIANOCHE", "MEDIODÍA", "MOCHILA", "MOLESTO", "MUSEO", "MÚSICA", "NARANJA", "OJOS", "PAN", "PARAGUAS", "PEQUEÑO", "PERRO", "POLLO", "QUERER", "QUESO", "RESTAURANTE", "SALIDA", "SOL", "SOLOMILLO", "SOMBRERO", "SOMOS", "SOY", "TAMBIÉN", "TEATRO", "TIENDA", "VACA", "VAMOS", "VAS", "VENTA", "VINO", "VOY", "ÁRBOL"]
    
    
    var filteredWords: [String] {
        if searchText.isEmpty {
            return dupeWords.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        } else {
            return dupeWords
                .filter { $0.localizedCaseInsensitiveContains(searchText) }
                .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        }
    }
    
    
    var body: some View {
        
        let padding = PaddingValues(top: 10, leading: 10, bottom: 10, trailing: 10)
        let title = "Duplicate Words"
        let subTitle = ""
        GeometryReader { geo in
            
            VStack {
                LLCenterRRNavBar(
                    isFullScreen: isFullScreen,
                    title: title,
                    subTitle: subTitle,
                    navBarPadding: padding,
                    leadingActionLeft: {
                        dismiss()
                    },
                    leadingActionRight: {
                        
                    },
                    trailingActionLeft: {
                        
                    },
                    trailingActionRight: {
                        
                    },
                    
                    leadingIconLeft: IconConfig.placeholder,
                    
                    leadingIconRight: IconConfig.placeholder,
                    
                    trailingIconLeft: IconConfig.placeholder,
                    
                    trailingIconRight: IconConfig.placeholder,
                    
                    leadingColorsLeft: [.textLight, .textLight],
                    leadingColorsRight: [.textLight, .textLight],
                    trailingColorsLeft: [.textLight, .textLight],
                    trailingColorsRight: [.textLight, .textLight]
                )
                
                VStack {
                    ZStack(alignment: .trailing) {
                        TextField("Buscar palabras...", text: $searchText)
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled(true)
                            .textInputAutocapitalization(.never)  // No auto-caps
                            .keyboardType(.asciiCapable)          // Optional: plain keyboard
                            .padding()
                        
                            .onChange(of: searchText) { _, newValue in
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    scrollToId = filteredWords.first
                                }
                            }
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                                    .imageScale(.large)
                            }
                            .padding(.trailing, 24)
                            .buttonStyle(.plain)
                        }
                    }
                    
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                            ForEach(filteredWords, id: \.self) { word in
                                Text(word)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                                    .background(
                                        word.localizedCaseInsensitiveContains(searchText) ?
                                        Color.yellow.opacity(0.4) :
                                            Color.blue.opacity(0.1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .id(word)
                            }
                        }
                        .padding()
                    }
                }
                .onChange(of: filteredWords) { _, _ in
                    // Auto-scroll when results change
                    scrollToId = filteredWords.first
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .onChange(of: geo.size) { oldSize, newSize in
                isFullScreen = Utility.determineIsFullScreen(geo: geo)
            }
            .onAppear {
                isFullScreen = Utility.determineIsFullScreen(geo: geo)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.blue.opacity(0.1))
        }
    }
}

#Preview {
    DuplicatesView()
}
