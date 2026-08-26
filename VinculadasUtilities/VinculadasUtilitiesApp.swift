//
//  VinculadasUtilitiesApp.swift
//  VinculadasUtilities
//
//  Created by al00p on 9/9/25.
//

import SwiftUI

@main
struct VinculadasUtilitiesApp: App {
    @StateObject private var translationOverrides =
        TranslationOverrideStore()

    var body: some Scene {
        WindowGroup {
            UtilitiesView()
                .environmentObject(translationOverrides)
                .task {
                    await translationOverrides.load()
                }
        }
    }
}
