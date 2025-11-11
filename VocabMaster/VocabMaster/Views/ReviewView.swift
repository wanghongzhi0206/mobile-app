//
//  ReviewView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import CoreData

struct ReviewView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Word.nextReviewAt, ascending: true)],
        animation: .default)
    private var allWords: FetchedResults<Word>

    @State private var showingQuiz = false
    @State private var selectedQuizType: QuizType = .multipleChoice

    var dueWords: [Word] {
        allWords.filter { $0.isDueForReview }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                if dueWords.isEmpty {
                    emptyStateView
                } else {
                    reviewSummary
                    quizTypeSelector
                    startButton
                }
            }
            .padding()
            .navigationTitle("Review")
            .fullScreenCover(isPresented: $showingQuiz) {
                QuizView(words: dueWords, quizType: selectedQuizType)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 70))
                .foregroundColor(.green)
            Text("All Caught Up!")
                .font(.title2)
                .fontWeight(.semibold)
            Text("No words due for review right now.\nCome back later or add more words.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var reviewSummary: some View {
        VStack(spacing: 16) {
            Text("\(dueWords.count)")
                .font(.system(size: 60, weight: .bold))
                .foregroundColor(.blue)
            Text(dueWords.count == 1 ? "Word Due" : "Words Due")
                .font(.title3)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    private var quizTypeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quiz Type")
                .font(.headline)

            ForEach(QuizType.allCases, id: \.self) { type in
                Button(action: { selectedQuizType = type }) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(type.title)
                                .font(.headline)
                            Text(type.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        if selectedQuizType == type {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                    .padding()
                    .background(selectedQuizType == type ? Color.blue.opacity(0.1) : Color(.systemGray6))
                    .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private var startButton: some View {
        Button(action: { showingQuiz = true }) {
            Text("Start Review")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
        }
    }
}

enum QuizType: CaseIterable {
    case multipleChoice
    case spelling
    case listening

    var title: String {
        switch self {
        case .multipleChoice: return "Multiple Choice"
        case .spelling: return "Spelling"
        case .listening: return "Listening"
        }
    }

    var description: String {
        switch self {
        case .multipleChoice: return "Choose the correct definition"
        case .spelling: return "Type the word from definition"
        case .listening: return "Type the word you hear"
        }
    }
}

#Preview {
    ReviewView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
