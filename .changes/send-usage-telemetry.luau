return {
	bump = "minor",
	category = "Desktop app",
	kind = "new",
	summary = "Orion now sends anonymous usage data periodically when opted in.",
	body = "Events wait in a small queue in Orion's data folder and go out while the app is open, dropping batches that can't be sent. Nothing is sent without opt-in or when `DO_NOT_TRACK=1` or `ORION_TELEMETRY=0` is set.",
}
