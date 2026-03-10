//
//  CoreDataManager.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import CoreData

final class CoreDataManager {
	static let shared = CoreDataManager()

	let container: NSPersistentContainer

	private init() {
		container = NSPersistentContainer(name: "SquareGPSDataModel")
		container.loadPersistentStores { _, error in
			if let error = error {
				fatalError("Failed to load Core Data: \(error)")
			}
		}
	}

	var context: NSManagedObjectContext {
		container.viewContext
	}

	func saveContext() throws {
		if context.hasChanges {
			try context.save()
		}
	}
}
