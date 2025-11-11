//
//  ContentView.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            BooksView()
                .tabItem {
                    Label("Books", systemImage: "books.vertical")
                }
                .tag(0)

            ReviewView()
                .tabItem {
                    Label("Review", systemImage: "brain.head.profile")
                }
                .tag(1)

            CameraView()
                .tabItem {
                    Label("Camera", systemImage: "camera")
                }
                .tag(2)

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(4)
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
