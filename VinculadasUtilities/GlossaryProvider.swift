//
//  GlossaryProvider.swift
//  Vinculadas
//
//  Created by al00p on 10/28/25.
//

import Foundation
import CloudKit

@MainActor
class GlossaryProvider: ObservableObject {
    static let shared = GlossaryProvider()
    
    @Published var glossary: [String: (
        key: String,
        value: String,
        language: String
    )] = [:]


    func fetchGlossary() async {
        
        let container = CKContainer(identifier: Config.containerIdentifier)
        let publicDB = container.publicCloudDatabase

        var fetchedGlossary: [String: GlossaryEntry] = [:]

        let query = CKQuery(
            recordType: "glossary",
            predicate: NSPredicate(value: true)
        )

        do {
            let (matchResults, _) = try await publicDB.records(matching: query)

            for (_, result) in matchResults {
                switch result {
                case .success(let record):
                    if let key = record["key"] as? String,
                       let value = record["value"] as? String {

                        let language = (record["language"] as? String) ?? "en"
                        
                        let storageKey = "\(key.lowercased())|\(language.lowercased())"

                        fetchedGlossary[storageKey] = (
                            key: key,
                            value: value,
                            language: language
                        )

                    }

                case .failure(let error):
                    print("Failed to fetch record: \(error.localizedDescription)")
                }
            }

            self.glossary = fetchedGlossary

        } catch {
            print("Error fetching glossary records: \(error.localizedDescription)")
        }

    }
}
