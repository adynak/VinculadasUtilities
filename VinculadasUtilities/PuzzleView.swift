//
//  PuzzleVIew.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/8/26.
//

import SwiftUI

struct PuzzleView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var isFullScreen = false
    
    var puzzle: Puzzle
    
    var body: some View {
        
        let titleLocalized = NSLocalizedString("Rompecabezas: %@", comment: "Puzzle ID")

        
        let padding = PaddingValues(top: 10, leading: 10, bottom: 10, trailing: 10)
        
        let title = String(format: titleLocalized, puzzle.gameID!)

//        let title = "Rompecabezas: \(puzzle.gameID!)"
        let subTitle = puzzle.puzzleName!  
        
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
                    ForEach(puzzle.groupsSortedByLevel, id: \.name) { group in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(group.name) (nivel \(group.level))")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            ForEach(group.members, id: \.self) { word in
                                SelectableTextView(text: "• \(word)")
                                    .frame(height: 18)
                                    .padding(EdgeInsets(top: 0, leading: 40, bottom: 0, trailing: 0))
                            }

                            
//                            ForEach(group.members, id: \.self) { word in
//                                
//                                SelectableTextView(text: "Hello, World! Long‑press and drag to see the selection handles.")
//                                    .padding()
//                                    .background(Color.blue.opacity(0.1))
//                                    .cornerRadius(8)
//                                    .frame(maxWidth: .infinity)
//                                    .padding(.horizontal)
//                                
////                                Text("• \(word)")
////                                    .frame(maxWidth: .infinity, alignment: .leading)
//                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 10, bottom: 10, trailing: 0))
                    }
                    
                    
                }
                .padding()
               
            }
            .onChange(of: geo.size) { oldSize, newSize in
                isFullScreen = Utility.determineIsFullScreen(geo: geo)
            }
            .onAppear {
                isFullScreen = Utility.determineIsFullScreen(geo: geo)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
//            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)


        }

        
    }
}
