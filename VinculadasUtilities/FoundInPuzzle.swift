//
//  FoundInPuzzle.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/9/26.
//

import SwiftUI

struct FoundInPuzzle: View {
    let word: String
    let puzzles: [Int]
    let dismiss: () -> Void
    
    var body: some View {
        
        let separator = NSLocalizedString(" y ", comment: "space and space")

        VStack(spacing: 16) {
            Text("\"\(word)\"")
                .font(.headline)
            Text("Se encuentra en \(puzzles.map { "\($0)" }.joined(separator: separator))")
                .foregroundStyle(.secondary)
            Button("Hecho") { dismiss() }
                .buttonStyle(.borderedProminent)
        }
        .padding(32)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    FoundInPuzzle(word: "perro", puzzles: [1001, 1003], dismiss: {})
}
