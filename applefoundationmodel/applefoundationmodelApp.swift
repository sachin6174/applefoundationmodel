//
//  applefoundationmodelApp.swift
//  applefoundationmodel
//
//  Created by sachin kumar on 29/05/26.
//

import SwiftUI
import CoreData

@main
struct applefoundationmodelApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
