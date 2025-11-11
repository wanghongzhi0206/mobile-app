//
//  StatsView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI
import CoreData

struct StatsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Word.createdAt, ascending: false)],
        animation: .default)
    private var words: FetchedResults<Word>

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ReviewRecord.reviewedAt, ascending: false)],
        animation: .default)
    private var reviews: FetchedResults<ReviewRecord>

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Overview Stats
                    overviewSection

                    // Learning Progress
                    progressSection

                    // Recent Activity
                    recentActivitySection
                }
                .padding()
            }
            .navigationTitle("Statistics")
        }
    }

    private var overviewSection: some View {
        VStack(spacing: 16) {
            Text("Overview")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                StatCard(
                    title: "Total Words",
                    value: "\(words.count)",
                    icon: "book.fill",
                    color: .blue
                )

                StatCard(
                    title: "Due Today",
                    value: "\(dueWordsCount)",
                    icon: "clock.fill",
                    color: .orange
                )

                StatCard(
                    title: "Mastered",
                    value: "\(masteredWordsCount)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )

                StatCard(
                    title: "Reviews",
                    value: "\(reviews.count)",
                    icon: "arrow.clockwise",
                    color: .purple
                )
            }
        }
    }

    private var progressSection: some View {
        VStack(spacing: 16) {
            Text("Learning Progress")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 12) {
                ProgressRow(
                    label: "Mastered",
                    count: masteredWordsCount,
                    total: words.count,
                    color: .green
                )

                ProgressRow(
                    label: "Learning",
                    count: learningWordsCount,
                    total: words.count,
                    color: .orange
                )

                ProgressRow(
                    label: "New",
                    count: newWordsCount,
                    total: words.count,
                    color: .blue
                )
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }

    private var recentActivitySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Activity")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }

            if reviews.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("No activity yet")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(40)
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(reviews.prefix(10)), id: \.id) { record in
                        ReviewRecordRow(record: record)
                        if record != reviews.prefix(10).last {
                            Divider()
                        }
                    }
                }
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }

    private var dueWordsCount: Int {
        words.filter { $0.isDueForReview }.count
    }

    private var masteredWordsCount: Int {
        words.filter { $0.repetition >= 3 && $0.ef >= 2.5 }.count
    }

    private var learningWordsCount: Int {
        words.filter { $0.repetition > 0 && $0.repetition < 3 }.count
    }

    private var newWordsCount: Int {
        words.filter { $0.repetition == 0 }.count
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.system(size: 32, weight: .bold))

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ProgressRow: View {
    let label: String
    let count: Int
    let total: Int
    let color: Color

    var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(count) / Double(total)
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(count) / \(total)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * percentage, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

struct ReviewRecordRow: View {
    @ObservedObject var record: ReviewRecord

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.word?.text ?? "Unknown")
                    .font(.headline)

                HStack {
                    Text(record.quizType ?? "Quiz")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("•")
                        .foregroundColor(.secondary)

                    Text(formatDate(record.reviewedAt))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            qualityBadge(Int(record.quality))
        }
        .padding()
    }

    private func qualityBadge(_ quality: Int) -> some View {
        let (color, text) = qualityInfo(quality)
        return Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(8)
    }

    private func qualityInfo(_ quality: Int) -> (Color, String) {
        switch quality {
        case 5: return (.green, "Perfect")
        case 4: return (.green, "Good")
        case 3: return (.orange, "OK")
        default: return (.red, "Again")
        }
    }

    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    StatsView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
