return {
	bump = "patch",
	category = "Agents",
	kind = "fixed",
	summary = "Canvas writes now queue in order without spurious timeouts, and the Windows CLI reads its index and detects live locks.",
	body = 'Writers wait as long as the queue keeps moving instead of failing with "timed out waiting". On Windows, the CLI also reads its canvas index correctly and avoids taking over locks held by running Orion processes.',
}
