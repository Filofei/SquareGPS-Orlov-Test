//
//  TagBinding.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TagBinding: Decodable {
	let tagId: Int
	let ordinal: Int

	enum CodingKeys: String, CodingKey {
		case tagId = "tag_id"
		case ordinal
	}
}
