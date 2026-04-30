//
//  ContentView.swift
//  VinculadasUtilities
//
//  Created by al00p on 9/9/25.
//

import SwiftUI

struct PuzzleList: View {
    @StateObject private var viewModel = PuzzleViewModel()
    
    var body: some View {
        
        NavigationView {
            List(viewModel.puzzles) { puzzle in
                let puzzleID = String(puzzle.puzzleID)
                
                NavigationLink(destination:
                                PuzzleView(puzzle: puzzle)
                )
                {
                    VStack (alignment: .leading){
                        Text(puzzleID)
                        Text(puzzle.puzzleName!)
                            .font(.footnote)
                    }
                }

            }
            .navigationTitle("Vinculadas")
            .task {
                if viewModel.puzzles.isEmpty {
                    await viewModel.fetchAndProcess()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func extractStartingGroups(puzzle: Puzzle) -> [String] {
        let stringJSON = puzzle.puzzleJSON
        
        let dict = stringJSON.toJSON() as? [String:AnyObject]
        
        if let nestedArrays = dict?["startingGroups"] as? [[String]] {
            let allStrings = nestedArrays.flatMap { $0 }
            return allStrings
        } else {
            print("Could not cast to [[String]]")
            return []
        }
        
    }
}
