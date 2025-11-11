//
//  WordDetailView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import AVFoundation

struct WordDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var word: Word
    @StateObject private var ttsService = TTSService.shared

    @State private var showingExamples = true
    @State private var showingNoteEditor = false
    @State private var editedNote = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Word Header
                wordHeader

                Divider()

                // Pronunciation
                if let ipa = word.ipa {
                    pronunciationSection(ipa: ipa)
                    Divider()
                }

                // Definitions
                if !word.definitionsList.isEmpty {
                    definitionsSection
                    Divider()
                }

                // Examples
                if !word.examplesList.isEmpty {
                    examplesSection
                    Divider()
                }

                // Notes
                notesSection

                Divider()

                // Review Info
                reviewInfoSection
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: toggleFavorite) {
                    Image(systemName: word.isFavorite ? "star.fill" : "star")
                        .foregroundColor(word.isFavorite ? .yellow : .gray)
                }
            }
        }
        .sheet(isPresented: $showingNoteEditor) {
            NoteEditorView(note: $editedNote, isPresented: $showingNoteEditor, onSave: saveNote)
        }
    }

    private var wordHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(word.text ?? "")
                    .font(.system(size: 40, weight: .bold))
                Spacer()
            }

            if let pos = word.partOfSpeech {
                Text(pos)
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
        }
    }

    private func pronunciationSection(ipa: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pronunciation")
                .font(.headline)

            HStack {
                Text(ipa)
                    .font(.title2)
                    .foregroundColor(.blue)

                Spacer()

                Button(action: speakWord) {
                    Image(systemName: ttsService.isSpeaking() ? "speaker.wave.3.fill" : "speaker.wave.2")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
    }

    private var definitionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Definitions")
                .font(.headline)

            ForEach(Array(word.definitionsList.enumerated()), id: \.offset) { index, definition in
                HStack(alignment: .top, spacing: 8) {
                    Text("\(index + 1).")
                        .foregroundColor(.secondary)
                    Text(definition)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var examplesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: { showingExamples.toggle() }) {
                HStack {
                    Text("Examples")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: showingExamples ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                }
            }

            if showingExamples {
                ForEach(Array(word.examplesList.enumerated()), id: \.offset) { index, example in
                    VStack(alignment: .leading, spacing: 4) {
                        if let en = example["en"] {
                            Text(en)
                                .italic()
                        }
                        if let zh = example["zh"], !zh.isEmpty {
                            Text(zh)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)

                    if index < word.examplesList.count - 1 {
                        Divider()
                    }
                }
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes")
                .font(.headline)

            if let notes = word.notes, !notes.isEmpty {
                Text(notes)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .onTapGesture {
                        editedNote = notes
                        showingNoteEditor = true
                    }
            } else {
                Button(action: {
                    editedNote = ""
                    showingNoteEditor = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Add notes")
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }

    private var reviewInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Review Information")
                .font(.headline)

            VStack(spacing: 8) {
                InfoRow(label: "Last Reviewed", value: formatDate(word.lastReviewedAt))
                InfoRow(label: "Interval", value: "\(word.interval) days")
                InfoRow(label: "Easiness Factor", value: String(format: "%.2f", word.ef))
                InfoRow(label: "Repetitions", value: "\(word.repetition)")

                if let nextReview = word.nextReviewAt {
                    InfoRow(label: "Next Review", value: formatDate(nextReview))
                }
            }
        }
    }

    private func speakWord() {
        if let text = word.text {
            ttsService.speak(text)
        }
    }

    private func toggleFavorite() {
        withAnimation {
            word.isFavorite.toggle()
            saveContext()
        }
    }

    private func saveNote() {
        word.notes = editedNote.isEmpty ? nil : editedNote
        saveContext()
    }

    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }

    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "Never" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct NoteEditorView: View {
    @Binding var note: String
    @Binding var isPresented: Bool
    let onSave: () -> Void

    var body: some View {
        NavigationView {
            VStack {
                TextEditor(text: $note)
                    .padding()
            }
            .navigationTitle("Edit Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        isPresented = false
                    }
                }
            }
        }
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let word = Word.create(in: context, text: "example")
    word.ipa = "/ɪɡˈzæmpəl/"
    word.partOfSpeech = "noun"
    word.definitionsList = ["A thing characteristic of its kind or illustrating a general rule."]
    word.examplesList = [["en": "It's a good example of how European action can produce results.", "zh": ""]]
    return WordDetailView(word: word)
        .environment(\.managedObjectContext, context)
}
