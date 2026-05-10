//
//  SelectableTextView.swift
//  VinculadasUtilities
//
//  Created by al00p on 5/10/26.
//

import SwiftUI

struct SelectableTextView: UIViewRepresentable {
    let text: String

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.text = text
        view.isEditable = false
        view.isSelectable = true
        view.font = .preferredFont(forTextStyle: .body)
        view.backgroundColor = .clear
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.font = UIFont.preferredFont(forTextStyle: .subheadline)
        return view
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
    }
}

//struct SelectableTextView: UIViewRepresentable {
//    let text: String
//
//    func makeUIView(context: Context) -> UITextView {
//        let view = UITextView()
//        view.text = text
//        view.isEditable = false
//        view.isSelectable = true
//        view.font = .preferredFont(forTextStyle: .body)
//        view.backgroundColor = .clear
//        return view
//    }
//
//    func updateUIView(_ uiView: UITextView, context: Context) {
//        uiView.text = text
//    }
//}
