//
//  CardioGuideApp.swift
//  CardioGuide
//
//  Created by Marvin Polscheit on 10.08.25.
//

import SwiftUI
import SwiftData

@main
struct CardioGuideApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            PathologyEntity.self,
            CategoryEntity.self,
            UserPathologyData.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ThemeManager.shared)
                .preferredColorScheme(ThemeManager.shared.currentTheme.colorScheme)
                .onAppear {
                    // Initialize DataSyncManager with ModelContext
                    let context = sharedModelContainer.mainContext
                    DataSyncManager.shared.setModelContext(context)
                    
                    // Perform initial data sync
                    Task {
                        await DataSyncManager.shared.loadAndSyncData()
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
