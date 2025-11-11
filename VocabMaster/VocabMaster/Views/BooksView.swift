//
//  BooksView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import CoreData

struct BooksView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Book.createdAt, ascending: false)],
        animation: .default)
    private var books: FetchedResults<Book>

    @State private var showingAddBook = false
    @State private var newBookName = ""

    var body: some View {
        NavigationView {
            ZStack {
                if books.isEmpty {
                    emptyStateView
                } else {
                    booksList
                }
            }
            .navigationTitle("My Books")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddBook = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddBook) {
                AddBookView(isPresented: $showingAddBook)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "books.vertical")
                .font(.system(size: 70))
                .foregroundColor(.gray)
            Text("No Word Books Yet")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Create your first word book to start learning!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button(action: { showingAddBook = true }) {
                Label("Create Book", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
    }

    private var booksList: some View {
        List {
            ForEach(books) { book in
                NavigationLink(destination: WordListView(book: book)) {
                    BookRow(book: book)
                }
            }
            .onDelete(perform: deleteBooks)
        }
    }

    private func deleteBooks(offsets: IndexSet) {
        withAnimation {
            offsets.map { books[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }

    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}

struct BookRow: View {
    @ObservedObject var book: Book

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(book.color)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text(book.name ?? "Untitled")
                    .font(.headline)

                HStack {
                    Text("\(book.wordCount) words")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    if book.dueWordsCount > 0 {
                        Text("• \(book.dueWordsCount) due")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct AddBookView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var isPresented: Bool
    @State private var bookName = ""
    @State private var selectedColor = Color.blue

    let colors: [Color] = [.blue, .purple, .green, .orange, .red, .pink, .indigo, .teal]

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Book Name")) {
                    TextField("Enter book name", text: $bookName)
                }

                Section(header: Text("Choose Color")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 15) {
                        ForEach(colors, id: \.self) { color in
                            Circle()
                                .fill(color)
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                                )
                                .onTapGesture {
                                    selectedColor = color
                                }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("New Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createBook()
                    }
                    .disabled(bookName.isEmpty)
                }
            }
        }
    }

    private func createBook() {
        withAnimation {
            _ = Book.create(in: viewContext, name: bookName, colorHex: selectedColor.toHex() ?? "#007AFF")

            do {
                try viewContext.save()
                isPresented = false
            } catch {
                let nsError = error as NSError
                print("Error creating book: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

#Preview {
    BooksView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
