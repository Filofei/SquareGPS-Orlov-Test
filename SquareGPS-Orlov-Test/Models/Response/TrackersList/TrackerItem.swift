//
//  TrackerItem.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackerItem: Decodable, Identifiable {
	let id: Int
	let label: String
	let clone: Bool?
	let groupId: Int?
	let avatarFileName: String?
	let source: TrackerSource
	let tagBindings: [TagBinding]?

	enum CodingKeys: String, CodingKey {
		case id
		case label
		case clone
		case groupId = "group_id"
		case avatarFileName = "avatar_file_name"
		case source
		case tagBindings = "tag_bindings"
	}
}
