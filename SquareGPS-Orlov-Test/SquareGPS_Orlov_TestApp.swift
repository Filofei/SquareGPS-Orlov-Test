//
//  SquareGPS_Orlov_TestApp.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import SwiftUI
import CoreData

@main
struct SquareGPS_Orlov_TestApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MainView(context: persistenceController.container.viewContext)
				.environment(
					\.managedObjectContext,
					 persistenceController.container.viewContext
				)
        }
    }
}
