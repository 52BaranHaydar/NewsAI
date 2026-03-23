//
//  NewsAIApp.swift
//  NewsAI
//
//  Created by Baran on 23.03.2026.
//

import SwiftUI
import CoreData

@main
struct NewsAIApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
