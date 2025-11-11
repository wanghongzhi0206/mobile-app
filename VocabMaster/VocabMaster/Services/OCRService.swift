//
//  OCRService.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import Vision
import UIKit

struct RecognizedText {
    let text: String
    let boundingBox: CGRect
    let confidence: Float
}

class OCRService {
    static let shared = OCRService()

    private init() {}

    func recognizeText(in image: UIImage) async throws -> [RecognizedText] {
        guard let cgImage = image.cgImage else {
            throw OCRError.invalidImage
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: [])
                    return
                }

                let results = observations.compactMap { observation -> RecognizedText? in
                    guard let topCandidate = observation.topCandidates(1).first else {
                        return nil
                    }

                    return RecognizedText(
                        text: topCandidate.string,
                        boundingBox: observation.boundingBox,
                        confidence: topCandidate.confidence
                    )
                }

                continuation.resume(returning: results)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["en-US"]

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    func extractWords(from recognizedTexts: [RecognizedText]) -> [String] {
        var words: Set<String> = []

        for recognized in recognizedTexts {
            let textWords = recognized.text
                .components(separatedBy: .whitespacesAndNewlines)
                .map { $0.trimmingCharacters(in: .punctuationCharacters) }
                .filter { !$0.isEmpty && $0.count > 1 }

            words.formUnion(textWords)
        }

        return Array(words).sorted()
    }
}

enum OCRError: LocalizedError {
    case invalidImage
    case recognitionFailed

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image"
        case .recognitionFailed:
            return "Text recognition failed"
        }
    }
}
