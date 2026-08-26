//
//  Models.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/8/26.
//

import SwiftUI
import CloudKit
import OrderedCollections

struct Puzzle: Identifiable {
    let id: CKRecord.ID
    let puzzleID: Int
    let puzzleJSON: String
}

enum Config {
    static let containerIdentifier = "iCloud.adynak.flashcards"
}

struct PuzzleContent: Codable, Identifiable {
    let id: Int
    let puzzleName: String
    let groups: [String: PuzzleGroup]
    let startingGroups: [[String]]
}

struct PuzzleGroup: Codable {
    let level: Int
    let members: [String]
}

