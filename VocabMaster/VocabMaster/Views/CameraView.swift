//
//  CameraView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import PhotosUI

struct CameraView: View {
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var sourceType: UIImagePickerController.SourceType = .camera

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                if let image = selectedImage {
                    OCRResultView(image: image, onReset: { selectedImage = nil })
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Scan Words")
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: sourceType)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 70))
                .foregroundColor(.gray)

            Text("Scan Text to Learn Words")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Take a photo or choose from your library to extract words")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(spacing: 12) {
                Button(action: {
                    sourceType = .camera
                    showingImagePicker = true
                }) {
                    Label("Take Photo", systemImage: "camera.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }

                Button(action: {
                    sourceType = .photoLibrary
                    showingImagePicker = true
                }) {
                    Label("Choose from Library", systemImage: "photo.on.rectangle")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal)
        }
        .padding()
    }
}

struct OCRResultView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Book.createdAt, ascending: false)],
        animation: .default)
    private var books: FetchedResults<Book>

    let image: UIImage
    let onReset: () -> Void

    @State private var recognizedWords: [String] = []
    @State private var isProcessing = false
    @State private var selectedWords: Set<String> = []
    @State private var showingAddSheet = false
    @State private var selectedBook: Book?

    var body: some View {
        VStack(spacing: 0) {
            // Image preview
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 250)
                .cornerRadius(12)
                .padding()

            if isProcessing {
                ProgressView("Recognizing text...")
                    .padding()
            } else if recognizedWords.isEmpty {
                Text("No words recognized")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("\(recognizedWords.count) words found")
                            .font(.headline)
                        Spacer()
                        Button("Select All") {
                            selectedWords = Set(recognizedWords)
                        }
                        .font(.subheadline)
                    }
                    .padding(.horizontal)

                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                            ForEach(recognizedWords, id: \.self) { word in
                                WordChip(
                                    word: word,
                                    isSelected: selectedWords.contains(word),
                                    onTap: { toggleSelection(word) }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }

            Spacer()

            // Bottom buttons
            HStack(spacing: 12) {
                Button(action: onReset) {
                    Text("Scan Again")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                }

                Button(action: { showingAddSheet = true }) {
                    Text("Add \(selectedWords.count) Words")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedWords.isEmpty ? Color.gray : Color.blue)
                        .cornerRadius(12)
                }
                .disabled(selectedWords.isEmpty)
            }
            .padding()
        }
        .sheet(isPresented: $showingAddSheet) {
            SelectBookSheet(
                words: Array(selectedWords),
                books: Array(books),
                onAdd: addWords
            )
        }
        .task {
            await recognizeText()
        }
    }

    private func toggleSelection(_ word: String) {
        if selectedWords.contains(word) {
            selectedWords.remove(word)
        } else {
            selectedWords.insert(word)
        }
    }

    private func recognizeText() async {
        isProcessing = true

        do {
            let results = try await OCRService.shared.recognizeText(in: image)
            let words = OCRService.shared.extractWords(from: results)

            await MainActor.run {
                recognizedWords = words
                isProcessing = false
            }
        } catch {
            await MainActor.run {
                print("OCR failed: \(error)")
                isProcessing = false
            }
        }
    }

    private func addWords(to book: Book) {
        Task {
            for wordText in selectedWords {
                let word = Word.create(in: viewContext, text: wordText, bookId: book.id)
                word.source = "ocr"

                // Try to fetch dictionary info
                do {
                    let entry = try await DictionaryService.shared.fetchWordInfo(for: wordText)
                    let (ipa, audioURL) = DictionaryService.shared.extractPronunciation(from: entry)
                    word.ipa = ipa
                    word.pronunciationAudioURL = audioURL
                    word.partOfSpeech = DictionaryService.shared.extractPartOfSpeech(from: entry)
                    word.definitionsList = DictionaryService.shared.extractChineseDefinitions(from: entry)
                    word.examplesList = DictionaryService.shared.extractExamples(from: entry)
                } catch {
                    print("Failed to fetch dictionary info for \(wordText): \(error)")
                }
            }

            do {
                try viewContext.save()
                await MainActor.run {
                    showingAddSheet = false
                    onReset()
                }
            } catch {
                print("Failed to save words: \(error)")
            }
        }
    }
}

struct WordChip: View {
    let word: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(word)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray6))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct SelectBookSheet: View {
    let words: [String]
    let books: [Book]
    let onAdd: (Book) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedBook: Book?

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Select a book to add \(words.count) word(s)")) {
                    ForEach(books) { book in
                        Button(action: { selectedBook = book }) {
                            HStack {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(book.color)
                                    .frame(width: 4, height: 30)
                                Text(book.name ?? "Untitled")
                                Spacer()
                                if selectedBook?.id == book.id {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }

                if !words.isEmpty {
                    Section(header: Text("Words to add")) {
                        ForEach(words.prefix(10), id: \.self) { word in
                            Text(word)
                        }
                        if words.count > 10 {
                            Text("and \(words.count - 10) more...")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Add to Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if let book = selectedBook {
                            onAdd(book)
                        }
                    }
                    .disabled(selectedBook == nil)
                }
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    CameraView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
