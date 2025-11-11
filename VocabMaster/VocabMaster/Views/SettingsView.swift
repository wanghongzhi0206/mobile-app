//
//  SettingsView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @AppStorage("dailyReminderEnabled") private var dailyReminderEnabled = false
    @AppStorage("reminderHour") private var reminderHour = 9
    @AppStorage("reminderMinute") private var reminderMinute = 0

    @State private var showingExportSheet = false
    @State private var showingImportSheet = false

    var body: some View {
        NavigationView {
            Form {
                // Notifications
                notificationSection

                // Import/Export
                dataSection

                // About
                aboutSection
            }
            .navigationTitle("Settings")
        }
    }

    private var notificationSection: some View {
        Section(header: Text("Notifications")) {
            Toggle("Daily Reminder", isOn: $dailyReminderEnabled)
                .onChange(of: dailyReminderEnabled) { _, newValue in
                    updateDailyReminder(enabled: newValue)
                }

            if dailyReminderEnabled {
                DatePicker(
                    "Reminder Time",
                    selection: Binding(
                        get: {
                            var components = DateComponents()
                            components.hour = reminderHour
                            components.minute = reminderMinute
                            return Calendar.current.date(from: components) ?? Date()
                        },
                        set: { newDate in
                            let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                            reminderHour = components.hour ?? 9
                            reminderMinute = components.minute ?? 0
                            updateDailyReminder(enabled: true)
                        }
                    ),
                    displayedComponents: .hourAndMinute
                )
            }

            if !notificationManager.hasPermission {
                Button("Enable Notifications") {
                    Task {
                        await notificationManager.requestPermission()
                    }
                }
                .foregroundColor(.blue)
            }
        }
    }

    private var dataSection: some View {
        Section(header: Text("Data Management")) {
            Button(action: { showingExportSheet = true }) {
                Label("Export Words (CSV)", systemImage: "square.and.arrow.up")
            }

            Button(action: { showingImportSheet = true }) {
                Label("Import Words (CSV)", systemImage: "square.and.arrow.down")
            }
        }
        .sheet(isPresented: $showingExportSheet) {
            ExportView()
        }
        .sheet(isPresented: $showingImportSheet) {
            ImportView()
        }
    }

    private var aboutSection: some View {
        Section(header: Text("About")) {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }

            HStack {
                Text("Dictionary API")
                Spacer()
                Text("Free Dictionary API")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }

            Link(destination: URL(string: "https://dictionaryapi.dev")!) {
                Text("API Documentation")
                    .foregroundColor(.blue)
            }
        }
    }

    private func updateDailyReminder(enabled: Bool) {
        Task {
            if enabled {
                await notificationManager.scheduleDailyReminder(
                    at: reminderHour,
                    minute: reminderMinute
                )
            } else {
                notificationManager.cancelDailyReminder()
            }
        }
    }
}

struct ExportView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Book.createdAt, ascending: false)],
        animation: .default)
    private var books: FetchedResults<Book>

    @State private var selectedBook: Book?
    @State private var exportText = ""
    @State private var showingShareSheet = false

    var body: some View {
        NavigationView {
            VStack {
                List {
                    Section(header: Text("Select a book to export")) {
                        ForEach(books) { book in
                            Button(action: { selectedBook = book; generateCSV() }) {
                                HStack {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(book.color)
                                        .frame(width: 4, height: 30)
                                    Text(book.name ?? "Untitled")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text("\(book.wordCount) words")
                                        .foregroundColor(.secondary)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }

                if !exportText.isEmpty {
                    VStack(spacing: 12) {
                        Text("Export Ready")
                            .font(.headline)
                        Text("\(selectedBook?.wordCount ?? 0) words from \(selectedBook?.name ?? "")")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Button(action: { showingShareSheet = true }) {
                            Label("Share CSV", systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(12)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Export Words")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let data = exportText.data(using: .utf8) {
                    ShareSheet(items: [data])
                }
            }
        }
    }

    private func generateCSV() {
        guard let book = selectedBook else { return }

        var csv = "Word,Part of Speech,IPA,Definitions,Examples,Tags,Created At\n"

        for word in book.wordsArray {
            let text = word.text ?? ""
            let pos = word.partOfSpeech ?? ""
            let ipa = word.ipa ?? ""
            let definitions = word.definitionsList.joined(separator: "; ")
            let examples = word.examplesList.compactMap { $0["en"] }.joined(separator: "; ")
            let tags = word.tagsList.joined(separator: "; ")
            let createdAt = formatDate(word.createdAt)

            csv += "\"\(text)\",\"\(pos)\",\"\(ipa)\",\"\(definitions)\",\"\(examples)\",\"\(tags)\",\"\(createdAt)\"\n"
        }

        exportText = csv
    }

    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

struct ImportView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)

                Text("Import CSV")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Coming soon: Import words from CSV files")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Text("Expected CSV format:\nWord,Part of Speech,IPA,Definitions,Examples,Tags,Created At")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
            .padding()
            .navigationTitle("Import Words")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
        .environmentObject(NotificationManager())
}
