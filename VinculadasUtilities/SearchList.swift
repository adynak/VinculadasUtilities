//
//  SearchView.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/9/26.
//

import SwiftUI

struct SearchList: View {
    @Environment(\.dismiss) var dismiss
    
    @Binding var wordList: [String]
    let wordInPuzzles: [String: [Int]]
    let listHeading: String
    
    @State private var isFullScreen = false
    @State private var searchText = ""
    @State private var scrollToId: String? = nil
    @State private var popupWord: String? = nil
    
        
    var filteredWords: [String] {
        if searchText.isEmpty {
            return wordList
        } else {
            return wordList.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        
        let palabras = NSLocalizedString("%d Palabras", comment: "Count of words")
        
        let padding = PaddingValues(top: 10, leading: 10, bottom: 10, trailing: 10)
        let title = listHeading
        let subTitle = String(format: palabras, wordList.count)
        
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
                            .textInputAutocapitalization(.never)
                            .keyboardType(.asciiCapable)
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
                                WordGridItem(
                                    word: word,
                                    searchText: searchText,
                                    onTap: { popupWord = $0 }
                                )
                            }
                        }
                        .padding()
                    }
                    .overlay {
                        if let word = popupWord,
                           let puzzles = wordInPuzzles[word] {
                            FoundInPuzzle(
                                word: word,
                                puzzles: puzzles,
                                dismiss: { popupWord = nil }
                            )
                        }
                    }
                }
                .onChange(of: filteredWords) { _, _ in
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
    @Previewable @State var wordList = ["TAMBIÉN", "TEATRO", "TIENDA", "VACA", "VAMOS", "VAS", "VENTA", "VINO", "VOY"]
    SearchList(wordList: $wordList, wordInPuzzles: ["perro" : [1001, 1003]], listHeading: "listHeading")
}
