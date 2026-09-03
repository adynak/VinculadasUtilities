//
//  TranslationOverrideStore.swift
//  VinculadasUtilities
//
//  Created by al00p on 8/26/26.
//

import CloudKit
import SwiftUI

@MainActor
final class TranslationOverrideStore: ObservableObject {
    @Published private(set) var overrides: [String: String] = [:]
    @Published private(set) var isLoaded = false
    @Published private(set) var loadError: Error?

    private let database: CKDatabase

    init() {
            let container = CKContainer(
                identifier: "iCloud.adynak.flashcards"
            )

            self.database = container.publicCloudDatabase
        }

    func load(targetLanguage: String) async {
        guard !isLoaded else { return }

        do {
            let predicate = NSPredicate(
                format: "sourceLanguage == %@ AND targetLanguage == %@ AND isEnabled == 1",
                "es",
                targetLanguage
            )

            let query = CKQuery(
                recordType: "TranslationOverride",
                predicate: predicate
            )

            let result = try await database.records(
                matching: query
            )

            var loadedOverrides: [String: String] = [:]

            for (_, matchResult) in result.matchResults {
                let record = try matchResult.get()

                guard
                    let sourceText = record["sourceText"] as? String,
                    let translationText = record["translationText"] as? String
                else {
                    continue
                }

                loadedOverrides[sourceText.uppercased()] = translationText
            }

            overrides = loadedOverrides
            loadError = nil
            isLoaded = true

        } catch {
            loadError = error
            isLoaded = true
            print("Unable to load translation overrides: \(error)")
        }
    }

    func translation(
        for sourceText: String
    ) -> String? {
        overrides[sourceText.uppercased()]
    }
}
