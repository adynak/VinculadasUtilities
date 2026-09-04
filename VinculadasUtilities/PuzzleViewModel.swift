//
//  PuzzleViewModel.swift
//  VinculadasUtilities
//
//  Created by al00p on 4/8/26.
//

import SwiftUI
import CloudKit
import OrderedCollections


@MainActor
final class PuzzleViewModel: ObservableObject {
    @Published var puzzles: [Puzzle] = []
    @Published var allWords: [String] = []
    @Published var uniqueDuplicates: [String] = []
    @Published var wordInPuzzles: [String: [Int]] = [:]
    
    var puzzleWords: [String] = []
    
    func fetchPuzzles() async {
        
        let container = CKContainer(identifier: Config.containerIdentifier)
        let publicDB = container.publicCloudDatabase
        
        let sortDescriptors: [NSSortDescriptor] = [NSSortDescriptor(key: "PuzzleID", ascending: true)]
        
        
        let query = CKQuery(recordType: "Puzzle", predicate: NSPredicate(value: true))
        query.sortDescriptors = sortDescriptors
        
        
        do {
            let records = try await publicDB.records(matching: query)
            self.puzzles = records.matchResults.compactMap { (recordID, result) in
                switch result {
                case .success(let record):
                    if let puzzleID = record["PuzzleID"] as? Int {
                        return Puzzle(id: record.recordID, puzzleID: puzzleID, puzzleJSON: record["PuzzleJSON"] as! String )
                    } else {
                        return nil
                    }
                case .failure:
                    return nil
                }
            }
        } catch {
            print("Failed to fetch puzzles: \(error)")
        }
    }
    
    func fetchOnePuzzle(puzzleID: Int) async -> Puzzle? {
        
        let container = CKContainer(identifier: Config.containerIdentifier)
        let publicDB = container.publicCloudDatabase
        
        let predicate = NSPredicate(
            format: "PuzzleID == %@",
            NSNumber(value: puzzleID)
        )
        
        let query = CKQuery(
            recordType: "Puzzle",
            predicate: predicate
        )
        
        do {
            let records = try await publicDB.records(matching: query)
            
            for (_, result) in records.matchResults {
                switch result {
                case .success(let record):
                    guard
                        let fetchedPuzzleID = record["PuzzleID"] as? Int,
                        let puzzleJSON = record["PuzzleJSON"] as? String
                    else {
                        print("Puzzle \(puzzleID) had missing or invalid fields.")
                        return nil
                    }
                    
                    return Puzzle(
                        id: record.recordID,
                        puzzleID: fetchedPuzzleID,
                        puzzleJSON: puzzleJSON
                    )
                    
                case .failure(let error):
                    print("Failed to fetch PuzzleID \(puzzleID): \(error)")
                }
            }
            
            print("No puzzle found with PuzzleID: \(puzzleID)")
            return nil
            
        } catch {
            print("Failed to fetch PuzzleID \(puzzleID): \(error)")
            return nil
        }
    }

    
    func saveToFile(jsonString: String, gameNumber: Int) {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Could not find documents directory.")
            return
        }
        
//        print("Saving to: \(documentsDirectory.path)")
        
        let filename = "\(gameNumber).json"
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        
        do {
            try jsonString.write(to: fileURL, atomically: true, encoding: .utf8)
//            print("Successfully saved to: \(fileURL.lastPathComponent)")
        } catch {
//            print("Failed to write file: \(error.localizedDescription)")
        }
    }
    
    func fetchAndProcess() async {
          await fetchPuzzles()
          
          var allArrays: [[String]] = []
          var tempWordInPuzzle: [String: [Int]] = [:]
          
          for puzzle in puzzles {
              saveToFile(jsonString: puzzle.puzzleJSON, gameNumber: puzzle.puzzleID)
              
              let words = extractStartingGroups(puzzle: puzzle)
              allArrays.append(words)
              puzzleWords.append(contentsOf: words)
              
              // Track puzzle IDs for each word
              for word in words {
                  var puzzleIDs = tempWordInPuzzle[word] ?? []
                  puzzleIDs.append(puzzle.puzzleID)
                  tempWordInPuzzle[word] = puzzleIDs
              }
          }
          
          let combinedArray = allArrays.flatMap { $0 }
          let uniqueWordsSet = Set(combinedArray)
          
          // Publish sorted allWords (diacritic-insensitive)
          allWords = uniqueWordsSet.sorted {
              normalized($0) < normalized($1)
          }
          
          // Find duplicates (appear in >1 puzzle)
          uniqueDuplicates = allWords.filter { word in
              (tempWordInPuzzle[word]?.count ?? 0) > 1
          }.sorted {
              normalized($0) < normalized($1)
          }
          
          // Publish word -> puzzle mapping
          wordInPuzzles = tempWordInPuzzle
          
//          print("all words:", allWords)
//          print("repeated words:", uniqueDuplicates)
      }
        
    func normalized(_ word: String) -> String {
        return word.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()
    }
    
    func extractStartingGroups(puzzle: Puzzle) -> [String] {
        let stringJSON = puzzle.puzzleJSON
        
        let dict = stringJSON.toJSON() as? [String:AnyObject]
        
//        if let groupsDict = dict?["groups"] as? [String: AnyObject] {
//            for (_, groupValue) in groupsDict {
//                if let nestedDict = groupValue as? [String: AnyObject],
//                   let members = nestedDict["members"] as? [String] {
////                    print(members)  // This prints members like ["CABALLERO", "MAESTRA", ...]
//                }
//            }
//        }
        
        if let nestedArrays = dict?["startingGroups"] as? [[String]] {
            //            print("group 1: \(nestedArrays[0])")
            //            print("group 2: \(nestedArrays[1])")
            //            print("group 3: \(nestedArrays[2])")
            //            print("group 4: \(nestedArrays[3])")
            //            print("****")
            
            let allStrings = nestedArrays.flatMap { $0 }
            return allStrings
        } else {
            print("Could not cast to [[String]]")
            return []
        }
        
    }
}

