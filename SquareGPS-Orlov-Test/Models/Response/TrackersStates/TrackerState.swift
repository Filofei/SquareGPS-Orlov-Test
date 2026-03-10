//
//  TrackerState.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackerState: Decodable {
	let sourceId: Int
	let gps: TrackerGPS?
	let connectionStatus: String?
	let movementStatus: String?
	let movementStatusUpdate: String?
	let ignition: Bool?
	let ignitionUpdate: String?
	let lastUpdate: String?
	let gsm: TrackerGSM?
	let batteryLevel: Int?
	let batteryUpdate: String?
	let inputs: [Bool]?
	let inputsUpdate: String?
	let outputs: [Bool]?
	let outputsUpdate: String?
	let additional: [String: TrackerAdditionalValue]?
	let actualTrackUpdate: String?

	enum CodingKeys: String, CodingKey {
		case sourceId = "source_id"
		case gps
		case connectionStatus = "connection_status"
		case movementStatus = "movement_status"
		case movementStatusUpdate = "movement_status_update"
		case ignition
		case ignitionUpdate = "ignition_update"
		case lastUpdate = "last_update"
		case gsm
		case batteryLevel = "battery_level"
		case batteryUpdate = "battery_update"
		case inputs
		case inputsUpdate = "inputs_update"
		case outputs
		case outputsUpdate = "outputs_update"
		case additional
		case actualTrackUpdate = "actual_track_update"
	}
}
