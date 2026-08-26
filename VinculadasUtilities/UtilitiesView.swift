//
//  UtilitiesView.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/9/26.
//

import SwiftUI

struct UtilitiesView: View {
    
    @EnvironmentObject private var translationOverrides: TranslationOverrideStore

    
    @StateObject private var viewModel = PuzzleViewModel()
    
    let allWords = NSLocalizedString("Todas las palabras", comment: "All the words")
    let repeatedWords = NSLocalizedString("Palabras repetidas", comment: "Repeated Words")

    var body: some View {
        TabView {
            PuzzleList()
                .tabItem { Label("Rompecabezas", systemImage: "key") }
                .tag(0)
            
            SearchList(wordList: $viewModel.allWords,
                       wordInPuzzles: viewModel.wordInPuzzles,
                       listHeading: allWords)
                .tabItem { Label("Buscar", systemImage: "magnifyingglass") }
                .tag(1)
            
            SearchList(wordList: $viewModel.uniqueDuplicates,
                       wordInPuzzles: viewModel.wordInPuzzles,
                       listHeading: repeatedWords)
                .tabItem { Label("Repetida", systemImage: "arrow.trianglehead.2.clockwise.rotate.90.page.on.clipboard") }
                .tag(2)
        }
        .task {
            if viewModel.puzzles.isEmpty {
                await viewModel.fetchAndProcess()
            }
        }
    }
}

#Preview {
    UtilitiesView()
}
