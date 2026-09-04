//
//  PuzzleVIew.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/8/26.
//

import SwiftUI
import Translation

struct PuzzleView: View {
    @Environment(\.dismiss) var dismiss
    
    @EnvironmentObject private var translationOverrides: TranslationOverrideStore
    @StateObject private var glossaryProvider = GlossaryProvider.shared
    
    @State private var isFullScreen = false
    
    @State private var configuration: TranslationSession.Configuration?
    @State private var translatedPuzzle: PuzzleContent?
    @State private var errorMessage: String?
    
    @State private var displayLanguage = "es"
    
    @State var subTitle: String = ""
        
    let puzzle: Puzzle
        
        @State private var currentPuzzle: Puzzle
        @StateObject private var viewModel = PuzzleViewModel()
        
        init(puzzle: Puzzle) {
            self.puzzle = puzzle
            _currentPuzzle = State(initialValue: puzzle)
        }
    
    private var spanishPuzzle: PuzzleContent? {
        guard let data = currentPuzzle.puzzleJSON.data(using: .utf8) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(PuzzleContent.self, from: data)
        } catch {
            return nil
        }
    }
    
    var body: some View {
        
        let titleLocalized = NSLocalizedString("Rompecabezas: %@", comment: "Puzzle ID")
        
        let padding = PaddingValues(top: 10, leading: 10, bottom: 10, trailing: 10)
        
        let title = String(format: titleLocalized, puzzle.gameID!)
        
        GeometryReader { geo in
            VStack {
                LLCenterRRNavBar(
                    isFullScreen: isFullScreen,
                    title: title,
                    subTitle: subTitle.capitalizingFirstLetter,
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
                    
                    leadingIconLeft: IconConfig.chevronLeft,
                    leadingIconRight: IconConfig.placeholder,
                    trailingIconLeft: IconConfig.placeholder,
                    trailingIconRight: IconConfig.placeholder,
                    
                    leadingColorsLeft: [.textLight, .textLight],
                    leadingColorsRight: [.textLight, .textLight],
                    trailingColorsLeft: [.textLight, .textLight],
                    trailingColorsRight: [.textLight, .textLight]
                )
                
                VStack(alignment: .leading, spacing: 8) {
                    
                    Picker("Language", selection: $displayLanguage) {
                        Text("Español").tag("es")
                        Text("English").tag("en")
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: displayLanguage) { _, newValue in
                        guard newValue == "en" else {
                            subTitle = spanishPuzzle?.puzzleName ?? ""
                            return // Spanish is already decoded and available.
                        }

                        // We already translated this puzzle during this presentation.
                        guard translatedPuzzle == nil else {
                            subTitle = translatedPuzzle?.puzzleName ?? ""
                            return
                        }

                        // Start only the first English translation.
                        configuration = .init(
                            source: .init(identifier: "es"),
                            target: .init(identifier: "en")
                        )
                    }
                    
                    if displayLanguage == "en" {
                        if let translatedPuzzle {
                            PuzzleContentView(
                                puzzle: translatedPuzzle,
                                languageCode: "en"
                            )
                        } else {
                            ProgressView("Translating…")
                                .frame(
                                    maxWidth: .infinity,
                                    maxHeight: .infinity,
                                    alignment: .center
                                )
                        }
                    } else if let spanishPuzzle {
                        PuzzleContentView(
                            puzzle: spanishPuzzle,
                            languageCode: "es"
                        )
                    } else {
                        Text("Unable to read this puzzle.")
                            .foregroundStyle(.red)
                    }
                                        
                }
                .padding()
                
            }
            .onChange(of: geo.size) { oldSize, newSize in
                isFullScreen = Utility.determineIsFullScreen(geo: geo)
            }
            .onAppear {
                isFullScreen = Utility.determineIsFullScreen(geo: geo)
                subTitle = currentPuzzle.puzzleName!
            }
            .translationTask(configuration) { session in

                guard translatedPuzzle == nil else { return }
                await performTranslation(using: session)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
            
        }
        .task {
                    if let refreshedPuzzle = await viewModel.fetchOnePuzzle(
                        puzzleID: currentPuzzle.puzzleID
                    ) {
                        currentPuzzle = refreshedPuzzle
                    }
                }
        
    }
    
    private func englishOverrides(
        from glossary: [String: (key: String, value: String, language: String)]
    ) -> [String: String] {
        Dictionary(
            uniqueKeysWithValues: glossary.values
                .filter { $0.language == "en" }
                .map { ($0.key, $0.value) }
        )
    }

    
    private func performTranslation(using session: TranslationSession) async {
        let sourcePuzzle = PuzzleContent(
            id: currentPuzzle.puzzleID,
            puzzleName: currentPuzzle.puzzleName!,
            groups: Dictionary(
                uniqueKeysWithValues: currentPuzzle.groupsSortedByLevel.map {
                    ($0.name, PuzzleGroup(level: $0.level, members: $0.members))
                }
            ),
            startingGroups: [] // fill in if your Puzzle model has this
        )

        do {
            let result = try await translateToEnglish(
                sourcePuzzle,
                using: session,
//                overrides: translationOverrides.overrides
                overrides: englishOverrides(from: glossaryProvider.glossary)
            )

            translatedPuzzle = result
            subTitle = translatedPuzzle?.puzzleName ?? ""
            errorMessage = nil
        } catch {
            errorMessage = "Translation failed: \(error.localizedDescription)"
            translatedPuzzle = nil
        }

    }

}


struct PuzzleContentView: View {
    let puzzle: PuzzleContent
    let languageCode: String

    private var sortedGroups: [(name: String, group: PuzzleGroup)] {
        puzzle.groups
            .map { (name: $0.key, group: $0.value) }
            .sorted { $0.group.level < $1.group.level }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            ForEach(sortedGroups, id: \.name) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(
                        languageCode == "es"
                        ? "\(item.name) (nivel \(item.group.level))"
                        : "\(item.name) (level \(item.group.level))"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textCase(.uppercase)

                    ForEach(
                        Array(item.group.members.enumerated()),
                        id: \.offset
                    ) { _, word in
                        SelectableTextView(text: "• \(word.uppercased())")
                            .frame(height: 18)
                            .padding(.leading, 40)
                    }
                }
                .padding(.leading, 10)
                .padding(.bottom, 10)
            }
        }
    }
}
