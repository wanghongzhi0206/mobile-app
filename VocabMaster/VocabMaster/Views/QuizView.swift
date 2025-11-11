//
//  QuizView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import CoreData

struct QuizView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let words: [Word]
    let quizType: QuizType

    @State private var currentIndex = 0
    @State private var userAnswer = ""
    @State private var showingResult = false
    @State private var isCorrect = false
    @State private var selectedOption: String?
    @State private var options: [String] = []
    @State private var completedCount = 0
    @State private var correctCount = 0
    @State private var showingSummary = false

    @StateObject private var ttsService = TTSService.shared

    var currentWord: Word? {
        guard currentIndex < words.count else { return nil }
        return words[currentIndex]
    }

    var progress: Double {
        guard !words.isEmpty else { return 0 }
        return Double(currentIndex) / Double(words.count)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Bar
                ProgressView(value: progress)
                    .padding()

                if showingSummary {
                    summaryView
                } else if let word = currentWord {
                    quizContent(for: word)
                }
            }
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadQuestion()
        }
    }

    @ViewBuilder
    private func quizContent(for word: Word) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Question Number
                Text("Question \(currentIndex + 1) of \(words.count)")
                    .font(.headline)
                    .foregroundColor(.secondary)

                switch quizType {
                case .multipleChoice:
                    multipleChoiceView(word: word)
                case .spelling:
                    spellingView(word: word)
                case .listening:
                    listeningView(word: word)
                }

                // Result feedback
                if showingResult {
                    resultFeedback(word: word)
                }

                // Action buttons
                if showingResult {
                    nextButton
                } else {
                    submitButton
                }
            }
            .padding()
        }
    }

    private func multipleChoiceView(word: Word) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What does this word mean?")
                .font(.title3)
                .fontWeight(.semibold)

            Text(word.text ?? "")
                .font(.system(size: 40, weight: .bold))

            if let ipa = word.ipa {
                HStack {
                    Text(ipa)
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Button(action: { ttsService.speak(word.text ?? "") }) {
                        Image(systemName: "speaker.wave.2")
                    }
                }
            }

            VStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    Button(action: { selectOption(option) }) {
                        HStack {
                            Text(option)
                                .foregroundColor(.primary)
                            Spacer()
                            if selectedOption == option {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding()
                        .background(
                            showingResult ?
                                (option == word.definitionsList.first ? Color.green.opacity(0.2) :
                                 (selectedOption == option ? Color.red.opacity(0.2) : Color(.systemGray6)))
                                : (selectedOption == option ? Color.blue.opacity(0.1) : Color(.systemGray6))
                        )
                        .cornerRadius(12)
                    }
                    .disabled(showingResult)
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }

    private func spellingView(word: Word) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spell the word")
                .font(.title3)
                .fontWeight(.semibold)

            if let definition = word.definitionsList.first {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Definition:")
                        .font(.headline)
                    Text(definition)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            }

            if let ipa = word.ipa {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pronunciation:")
                        .font(.headline)
                    HStack {
                        Text(ipa)
                            .foregroundColor(.secondary)
                        Button(action: { ttsService.speak(word.text ?? "") }) {
                            Image(systemName: "speaker.wave.2")
                        }
                    }
                }
            }

            TextField("Type the word here", text: $userAnswer)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
                .disabled(showingResult)
                .padding(.top)
        }
    }

    private func listeningView(word: Word) -> some View {
        VStack(spacing: 24) {
            Text("Listen and type the word")
                .font(.title3)
                .fontWeight(.semibold)

            Button(action: { ttsService.speak(word.text ?? "") }) {
                VStack(spacing: 12) {
                    Image(systemName: "speaker.wave.3.fill")
                        .font(.system(size: 60))
                    Text("Tap to listen")
                        .font(.headline)
                }
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding(40)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(16)
            }

            TextField("Type what you hear", text: $userAnswer)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
                .disabled(showingResult)
        }
    }

    private func resultFeedback(word: Word) -> some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.title)
                Text(isCorrect ? "Correct!" : "Incorrect")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            .foregroundColor(isCorrect ? .green : .red)

            if !isCorrect {
                VStack(alignment: .leading, spacing: 8) {
                    Text("The correct answer:")
                        .font(.headline)
                    Text(word.text ?? "")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)

                    if let definition = word.definitionsList.first {
                        Text(definition)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
        }
    }

    private var submitButton: some View {
        Button(action: checkAnswer) {
            Text("Submit")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(canSubmit ? Color.blue : Color.gray)
                .cornerRadius(12)
        }
        .disabled(!canSubmit)
    }

    private var nextButton: some View {
        Button(action: nextQuestion) {
            Text(currentIndex < words.count - 1 ? "Next" : "Finish")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
        }
    }

    private var summaryView: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 70))
                .foregroundColor(.green)

            Text("Quiz Complete!")
                .font(.title)
                .fontWeight(.bold)

            VStack(spacing: 12) {
                Text("\(correctCount) / \(completedCount)")
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.blue)

                Text("Correct Answers")
                    .font(.headline)
                    .foregroundColor(.secondary)

                let percentage = completedCount > 0 ? Int((Double(correctCount) / Double(completedCount)) * 100) : 0
                Text("\(percentage)% Accuracy")
                    .font(.title3)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.systemGray6))
            .cornerRadius(16)

            Button(action: { dismiss() }) {
                Text("Done")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
    }

    private var canSubmit: Bool {
        switch quizType {
        case .multipleChoice:
            return selectedOption != nil
        case .spelling, .listening:
            return !userAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func loadQuestion() {
        guard let word = currentWord else { return }

        userAnswer = ""
        selectedOption = nil
        showingResult = false

        if quizType == .multipleChoice {
            generateOptions(for: word)
        }
    }

    private func generateOptions(for word: Word) {
        guard let correctAnswer = word.definitionsList.first else { return }

        var optionSet: Set<String> = [correctAnswer]

        // Get other random definitions from other words
        let otherWords = words.filter { $0.id != word.id && !$0.definitionsList.isEmpty }
        let shuffled = otherWords.shuffled()

        for otherWord in shuffled {
            if let def = otherWord.definitionsList.first {
                optionSet.insert(def)
                if optionSet.count >= 4 {
                    break
                }
            }
        }

        // If we don't have enough options, add some generic ones
        if optionSet.count < 4 {
            optionSet.insert("A type of animal")
            optionSet.insert("A color or shade")
            optionSet.insert("An action or movement")
        }

        options = Array(optionSet.prefix(4)).shuffled()
    }

    private func selectOption(_ option: String) {
        selectedOption = option
    }

    private func checkAnswer() {
        guard let word = currentWord else { return }

        let quality: Int
        switch quizType {
        case .multipleChoice:
            isCorrect = selectedOption == word.definitionsList.first
            quality = isCorrect ? 5 : 2
        case .spelling, .listening:
            let answer = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let correct = word.text?.lowercased() ?? ""
            isCorrect = answer == correct
            quality = isCorrect ? 5 : 2
        }

        if isCorrect {
            correctCount += 1
        }

        // Update review schedule using SM-2
        word.updateReviewSchedule(quality: quality)

        // Create review record
        let record = ReviewRecord(context: viewContext)
        record.id = UUID()
        record.reviewedAt = Date()
        record.quality = Int32(quality)
        record.quizType = quizType.title
        record.word = word

        try? viewContext.save()

        showingResult = true
    }

    private func nextQuestion() {
        completedCount += 1

        if currentIndex < words.count - 1 {
            currentIndex += 1
            loadQuestion()
        } else {
            showingSummary = true
        }
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let word1 = Word.create(in: context, text: "example")
    word1.definitionsList = ["A thing characteristic of its kind"]
    let word2 = Word.create(in: context, text: "sample")
    word2.definitionsList = ["A small part or quantity"]
    return QuizView(words: [word1, word2], quizType: .multipleChoice)
        .environment(\.managedObjectContext, context)
}
