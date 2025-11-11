//
//  Book+Extensions.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import Foundation
import CoreData
import SwiftUI

extension Book {
    var wordsArray: [Word] {
        let set = words as? Set<Word> ?? []
        return set.sorted { ($0.createdAt ?? Date()) > ($1.createdAt ?? Date()) }
    }

    var wordCount: Int {
        return wordsArray.count
    }

    var dueWordsCount: Int {
        return wordsArray.filter { $0.isDueForReview }.count
    }

    var color: Color {
        Color(hex: colorHex ?? "#007AFF") ?? .blue
    }

    static func create(in context: NSManagedObjectContext, name: String, colorHex: String = "#007AFF") -> Book {
        let book = Book(context: context)
        book.id = UUID()
        book.name = name
        book.createdAt = Date()
        book.colorHex = colorHex
        return book
    }

    static func fetchAll(in context: NSManagedObjectContext) -> [Book] {
        let request: NSFetchRequest<Book> = Book.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Book.createdAt, ascending: false)]
        return (try? context.fetch(request)) ?? []
    }

    static func fetchDefault(in context: NSManagedObjectContext) -> Book {
        let request: NSFetchRequest<Book> = Book.fetchRequest()
        request.predicate = NSPredicate(format: "name == %@", "Default")
        request.fetchLimit = 1

        if let existingBook = try? context.fetch(request).first {
            return existingBook
        }

        // Create default book if it doesn't exist
        let defaultBook = create(in: context, name: "Default", colorHex: "#007AFF")
        try? context.save()
        return defaultBook
    }
}

// Helper for Color from hex
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        let red = Double((rgb & 0xFF0000) >> 16) / 255.0
        let green = Double((rgb & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgb & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue)
    }

    func toHex() -> String? {
        guard let components = UIColor(self).cgColor.components,
              components.count >= 3 else { return nil }

        let r = Int(components[0] * 255.0)
        let g = Int(components[1] * 255.0)
        let b = Int(components[2] * 255.0)

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
