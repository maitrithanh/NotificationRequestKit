//
//  NotificationPermissionApp.swift
//  NotificationPermission
//
//  Created by Mai Tri Thanh on 4/12/25.
//

import SwiftUI
import CoreData

@main
struct NotificationPermissionApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
