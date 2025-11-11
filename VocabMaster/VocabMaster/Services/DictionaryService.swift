//
//  DictionaryService.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//  Free Dictionary API from https://dictionaryapi.dev

import Foundation

struct DictionaryEntry: Codable {
    let word: String
    let phonetic: String?
    let phonetics: [Phonetic]
    let meanings: [Meaning]
}

struct Phonetic: Codable {
    let text: String?
    let audio: String?
}

struct Meaning: Codable {
    let partOfSpeech: String
    let definitions: [Definition]
}

struct Definition: Codable {
    let definition: String
    let example: String?
    let synonyms: [String]?
    let antonyms: [String]?
}

class DictionaryService {
    static let shared = DictionaryService()
    private let baseURL = "https://api.dictionaryapi.dev/api/v2/entries/en/"

    private init() {}

    func fetchWordInfo(for word: String) async throws -> DictionaryEntry {
        let urlString = baseURL + word.lowercased()
        guard let url = URL(string: urlString) else {
            throw DictionaryError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw DictionaryError.wordNotFound
        }

        let entries = try JSONDecoder().decode([DictionaryEntry].self, from: data)
        guard let entry = entries.first else {
            throw DictionaryError.wordNotFound
        }

        return entry
    }

    func extractChineseDefinitions(from entry: DictionaryEntry) -> [String] {
        var definitions: [String] = []
        for meaning in entry.meanings {
            for definition in meaning.definitions.prefix(2) {
                definitions.append(definition.definition)
            }
        }
        return Array(definitions.prefix(5))
    }

    func extractExamples(from entry: DictionaryEntry) -> [[String: String]] {
        var examples: [[String: String]] = []
        for meaning in entry.meanings {
            for definition in meaning.definitions {
                if let example = definition.example {
                    examples.append(["en": example, "zh": ""])
                }
                if examples.count >= 3 {
                    return examples
                }
            }
        }
        return examples
    }

    func extractPronunciation(from entry: DictionaryEntry) -> (ipa: String?, audioURL: String?) {
        // Try to find US pronunciation first
        let usPhonetic = entry.phonetics.first { $0.text != nil }
        let ipa = usPhonetic?.text ?? entry.phonetic

        // Try to find audio URL (prefer US audio)
        let audioURL = entry.phonetics.first { $0.audio?.contains("-us.mp3") == true }?.audio
            ?? entry.phonetics.first { !($0.audio?.isEmpty ?? true) }?.audio

        return (ipa, audioURL)
    }

    func extractPartOfSpeech(from entry: DictionaryEntry) -> String? {
        return entry.meanings.first?.partOfSpeech
    }
}

enum DictionaryError: LocalizedError {
    case invalidURL
    case wordNotFound
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .wordNotFound:
            return "Word not found in dictionary"
        case .networkError:
            return "Network error occurred"
        }
    }
}
