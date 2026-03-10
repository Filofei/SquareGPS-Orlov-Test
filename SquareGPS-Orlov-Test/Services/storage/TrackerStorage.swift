//
//  TrackerStorage.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import CoreData

final class TrackerStorage {
	private let context: NSManagedObjectContext

	init(context: NSManagedObjectContext) {
		self.context = context
	}

	func save(trackers: [TrackerItem]) throws {
		let fetchRequest: NSFetchRequest<NSFetchRequestResult> = TrackerEntity.fetchRequest()
		let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
		deleteRequest.resultType = .resultTypeObjectIDs

		let result = try context.execute(deleteRequest) as? NSBatchDeleteResult

		if let objectIDs = result?.result as? [NSManagedObjectID] {
			let changes = [NSDeletedObjectsKey: objectIDs]
			NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [context])
		}

		for item in trackers {
			let trackerEntity = TrackerEntity(context: context)
			trackerEntity.id = Int64(item.id)
			trackerEntity.label = item.label
			trackerEntity.clone = item.clone ?? false
			trackerEntity.groupId = item.groupId.map(Int64.init) ?? 0
			trackerEntity.avatarFileName = item.avatarFileName

			let sourceEntity = SourceEntity(context: context)
			sourceEntity.id = Int64(item.source.id)
			sourceEntity.deviceId = item.source.deviceId
			sourceEntity.model = item.source.model
			sourceEntity.blocked = item.source.blocked ?? false
			sourceEntity.tariffId = item.source.tariffId.map(Int64.init) ?? 0
			sourceEntity.statusListingId = item.source.statusListingId.map(Int64.init) ?? 0
			sourceEntity.creationDate = item.source.creationDate
			sourceEntity.tariffEndDate = item.source.tariffEndDate
			sourceEntity.phone = item.source.phone

			trackerEntity.source = sourceEntity
		}

		if context.hasChanges {
			try context.save()
		}
	}

	func fetchTrackers() throws -> [TrackerItem] {
		let request: NSFetchRequest<TrackerEntity> = TrackerEntity.fetchRequest()
		request.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]

		let entities = try context.fetch(request)

		return entities.compactMap { tracker in
			guard let label = tracker.label,
				  let sourceEntity = tracker.source
			else {
				return nil
			}

			let source = TrackerSource(
				id: Int(sourceEntity.id),
				deviceId: sourceEntity.deviceId,
				model: sourceEntity.model,
				blocked: sourceEntity.blocked,
				tariffId: sourceEntity.tariffId == 0 ? nil : Int(sourceEntity.tariffId),
				statusListingId: sourceEntity.statusListingId == 0 ? nil : Int(sourceEntity.statusListingId),
				creationDate: sourceEntity.creationDate,
				tariffEndDate: sourceEntity.tariffEndDate,
				phone: sourceEntity.phone
			)

			return TrackerItem(
				id: Int(tracker.id),
				label: label,
				clone: tracker.clone,
				groupId: tracker.groupId == 0 ? nil : Int(tracker.groupId),
				avatarFileName: tracker.avatarFileName,
				source: source,
				tagBindings: nil
			)
		}
	}
}
