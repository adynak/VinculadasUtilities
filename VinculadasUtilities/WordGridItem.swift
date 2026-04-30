//
//  WordGridItem.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/9/26.
//

import SwiftUI

struct WordGridItem: View {
    let word: String
    let searchText: String
    let onTap: (String) -> Void
    
    private var isMatch: Bool {
        word.localizedCaseInsensitiveContains(searchText)
    }
    
    var body: some View {
        Button {
            if isMatch {
                onTap(word)
            }
        } label: {
            Text(word)
                .font(.caption)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                .background(isMatch ? Color.yellow.opacity(0.4) : Color.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .id(word)
    }
}

#Preview {
    WordGridItem(word: "perro", searchText: "per", onTap: {_ in })
}
