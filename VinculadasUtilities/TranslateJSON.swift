//
//  TranslateJSON.swift
//  VinculadasUtilities
//
//  Created by al00p on 8/25/26.
//

import Translation

enum PuzzleTranslationError: Error {
    case missingTranslation(String)
}

func translateToEnglish(
    _ puzzle: PuzzleContent,
    using session: TranslationSession,
    overrides: [String: String]
) async throws -> PuzzleContent {

    // Preserve a stable order so responses can map back to source strings.
    let sortedGroups = puzzle.groups.sorted { $0.key < $1.key }

    var textsToTranslate = [puzzle.puzzleName]

    for (groupName, group) in sortedGroups {
        textsToTranslate.append(groupName)
        textsToTranslate.append(contentsOf: group.members)
    }

    // Translate each distinct value only once.
    let uniqueTexts = Array(Set(textsToTranslate))

    var translated: [String: String] = [:]
    var requests: [TranslationSession.Request] = []

    for original in uniqueTexts {
        if let override = overrides[original.uppercased()] {
            translated[original] = override.uppercased()
        } else {
            requests.append(
                TranslationSession.Request(
                    sourceText: original.lowercased(),
                    clientIdentifier: original
                )
            )
        }
    }

    if !requests.isEmpty {
        let responses = try await session.translations(from: requests)

        for response in responses {
            translated[response.clientIdentifier!] = response.targetText.uppercased()
        }
    }


    func text(_ source: String) throws -> String {
        guard let result = translated[source] else {
            throw PuzzleTranslationError.missingTranslation(source)
        }
        return result
    }

    var translatedGroups: [String: PuzzleGroup] = [:]

    for (groupName, group) in puzzle.groups {
        translatedGroups[try text(groupName)] = PuzzleGroup(
            level: group.level,
            members: try group.members.map(text)
        )
    }

    return PuzzleContent(
        id: puzzle.id,
        puzzleName: try text(puzzle.puzzleName),
        groups: translatedGroups,
        startingGroups: try puzzle.startingGroups.map { row in
            try row.map(text)
        }
    )
}

private func translationSource(_ text: String) -> String {
    let letters = text.filter(\.isLetter)

    guard !letters.isEmpty, letters == letters.uppercased() else {
        return text
    }

    return text.localizedCapitalized
}
