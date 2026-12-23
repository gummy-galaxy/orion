return {
	bump = "patch",
	category = "Agents",
	kind = "fixed",
	summary = "`orion ci snooze --until` now reads dates and times without an offset as local time, matching `orion card snooze`.",
	body = "Previously it treated dates as the start of that day in UTC and rejected times without a `Z`.",
}
