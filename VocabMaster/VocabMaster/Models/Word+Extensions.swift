//
//  Word+Extensions.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import Foundation
import CoreData

extension Word {
    var examplesList: [[String: String]] {
        get {
            return (examples as? [[String: String]]) ?? []
        }
        set {
            examples = newValue as NSObject
        }
    }

    var definitionsList: [String] {
        get {
            return (chineseDefinitions as? [String]) ?? []
        }
        set {
            chineseDefinitions = newValue as NSObject
        }
    }

    var tagsList: [String] {
        get {
            return (tags as? [String]) ?? []
        }
        set {
            tags = newValue as NSObject
        }
    }

    func updateReviewSchedule(quality: Int) {
        // SM-2 Algorithm implementation
        let q = min(max(quality, 0), 5)

        if q < 3 {
            // Reset if answered poorly
            repetition = 0
            interval = 1
        } else {
            repetition += 1

            if repetition == 1 {
                interval = 1
            } else if repetition == 2 {
                interval = 6
            } else {
                interval = Int32(Double(interval) * ef)
            }
        }

        // Update EF (easiness factor)
        let newEF = ef + (0.1 - Double(5 - q) * (0.08 + Double(5 - q) * 0.02))
        ef = max(newEF, 1.3)

        // Set next review date
        lastReviewedAt = Date()
        nextReviewAt = Calendar.current.date(byAdding: .day, value: Int(interval), to: Date())
    }

    var isDueForReview: Bool {
        guard let nextReview = nextReviewAt else { return true }
        return Date() >= nextReview
    }

    var daysUntilReview: Int? {
        guard let nextReview = nextReviewAt else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: nextReview).day
    }

    static func create(in context: NSManagedObjectContext, text: String, bookId: UUID? = nil) -> Word {
        let word = Word(context: context)
        word.id = UUID()
        word.text = text
        word.normalized = text.lowercased()
        word.createdAt = Date()
        word.ef = 2.5
        word.repetition = 0
        word.interval = 0
        word.isFavorite = false

        if let bookId = bookId,
           let book = fetchBook(with: bookId, in: context) {
            word.book = book
        }

        return word
    }

    private static func fetchBook(with id: UUID, in context: NSManagedObjectContext) -> Book? {
        let request: NSFetchRequest<Book> = Book.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }
}
