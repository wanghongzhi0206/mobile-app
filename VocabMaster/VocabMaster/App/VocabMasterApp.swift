//
//  VocabMasterApp.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import SwiftUI

@main
struct VocabMasterApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var notificationManager = NotificationManager()

    init() {
        // Request notification permission on app launch
        Task {
            await notificationManager.requestPermission()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(notificationManager)
        }
    }
}
