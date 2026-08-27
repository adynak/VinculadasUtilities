//
//  Extensions.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/8/26.
//

import SwiftUI

extension String: @retroactive Identifiable {
    public typealias ID = Int
    public var id: Int {
        return hash
    }
    
    var digits: String {
        return components(separatedBy: CharacterSet.decimalDigits.inverted)
            .joined()
    }
    
    var onlyAlpha: String {
        return self.filter { $0.isLetter }
    }
    
    func toJSON() -> Any? {
        guard let data = self.data(using: .utf8, allowLossyConversion: false) else { return nil }
        return try? JSONSerialization.jsonObject(with: data, options: .mutableContainers)
    }
}

extension Puzzle {
    private var parsedJSON: [String: Any]? {
        guard let data = puzzleJSON.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return dict
    }
    
    var gameID: String? {
        guard let id = parsedJSON?["id"] as? Int else { return nil }
        return String(id)
    }
    
    var puzzleName: String? {
        return parsedJSON?["puzzleName"] as? String
    }
    
    var groupsDict: [String: [String: Any]]? {
        return parsedJSON?["groups"] as? [String: [String: Any]]
    }
    
    var groupsSortedByLevel: [(name: String, level: Int, members: [String])] {
        guard let groups = groupsDict else { return [] }
        
        return groups.compactMap { name, group in
            guard let level = group["level"] as? Int,
                  let members = group["members"] as? [String]
            else { return nil }
            return (name: name, level: level, members: members)
        }
        .sorted { $0.level < $1.level }
    }
}

extension String {
    var capitalizingFirstLetter: String {
        let lowercaseWords: Set<String> = ["y", "and"]

        return split(separator: ",", omittingEmptySubsequences: false)
            .map { item in
                item
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .split(separator: " ")
                    .map { word in
                        let lowercased = word.lowercased()

                        if lowercaseWords.contains(lowercased) {
                            return lowercased
                        } else {
                            return word.prefix(1).uppercased()
                                + word.dropFirst().lowercased()
                        }
                    }
                    .joined(separator: " ")
            }
            .joined(separator: ", ")
    }
}
