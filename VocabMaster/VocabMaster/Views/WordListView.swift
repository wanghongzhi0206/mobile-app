//
//  WordListView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import CoreData

struct WordListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var book: Book

    @State private var searchText = ""
    @State private var showingAddWord = false
    @State private var sortOrder: SortOrder = .dateAdded

    enum SortOrder: String, CaseIterable {
        case dateAdded = "Date Added"
        case alphabetical = "A-Z"
        case difficulty = "Difficulty"
    }

    var filteredWords: [Word] {
        var words = book.wordsArray

        if !searchText.isEmpty {
            words = words.filter { $0.text?.localizedCaseInsensitiveContains(searchText) ?? false }
        }

        switch sortOrder {
        case .dateAdded:
            words.sort { ($0.createdAt ?? Date()) > ($1.createdAt ?? Date()) }
        case .alphabetical:
            words.sort { ($0.text ?? "") < ($1.text ?? "") }
        case .difficulty:
            words.sort { $0.ef < $1.ef }
        }

        return words
    }

    var body: some View {
        List {
            ForEach(filteredWords, id: \.id) { word in
                NavigationLink(destination: WordDetailView(word: word)) {
                    WordRowView(word: word)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        deleteWord(word)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        toggleFavorite(word)
                    } label: {
                        Label(word.isFavorite ? "Unfavorite" : "Favorite",
                              systemImage: word.isFavorite ? "star.slash" : "star.fill")
                    }
                    .tint(.yellow)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search words")
        .navigationTitle(book.name ?? "Words")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Picker("Sort by", selection: $sortOrder) {
                        ForEach(SortOrder.allCases, id: \.self) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddWord = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddWord) {
            AddWordView(book: book, isPresented: $showingAddWord)
        }
        .overlay {
            if filteredWords.isEmpty {
                emptyStateView
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.book.closed")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text(searchText.isEmpty ? "No Words Yet" : "No Results")
                .font(.title3)
                .fontWeight(.semibold)
            if searchText.isEmpty {
                Text("Add your first word to start learning!")
                    .foregroundColor(.secondary)
                Button(action: { showingAddWord = true }) {
                    Label("Add Word", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
        }
    }

    private func deleteWord(_ word: Word) {
        withAnimation {
            viewContext.delete(word)
            saveContext()
        }
    }

    private func toggleFavorite(_ word: Word) {
        withAnimation {
            word.isFavorite.toggle()
            saveContext()
        }
    }

    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Error saving context: \(nsError), \(nsError.userInfo)")
        }
    }
}

struct WordRowView: View {
    @ObservedObject var word: Word

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(word.text ?? "")
                        .font(.headline)
                    if word.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }

                if let ipa = word.ipa {
                    Text(ipa)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                if !word.definitionsList.isEmpty {
                    Text(word.definitionsList.first ?? "")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if word.isDueForReview {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddWordView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var book: Book
    @Binding var isPresented: Bool

    @State private var wordText = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Word")) {
                    TextField("Enter a word", text: $wordText)
                        .autocapitalization(.none)
                }

                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Add Word")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .disabled(isLoading)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addWord()
                    }
                    .disabled(wordText.isEmpty || isLoading)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView("Loading word info...")
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
            }
        }
    }

    private func addWord() {
        errorMessage = nil
        isLoading = true

        Task {
            do {
                let word = Word.create(in: viewContext, text: wordText, bookId: book.id)
                word.book = book

                // Fetch dictionary info
                let entry = try await DictionaryService.shared.fetchWordInfo(for: wordText)

                // Update word with dictionary data
                let (ipa, audioURL) = DictionaryService.shared.extractPronunciation(from: entry)
                word.ipa = ipa
                word.pronunciationAudioURL = audioURL
                word.partOfSpeech = DictionaryService.shared.extractPartOfSpeech(from: entry)
                word.definitionsList = DictionaryService.shared.extractChineseDefinitions(from: entry)
                word.examplesList = DictionaryService.shared.extractExamples(from: entry)

                try viewContext.save()

                await MainActor.run {
                    isLoading = false
                    isPresented = false
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let book = Book.create(in: context, name: "Sample Book")
    return WordListView(book: book)
        .environment(\.managedObjectContext, context)
}
