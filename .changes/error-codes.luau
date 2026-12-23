return {
	bump = "patch",
	category = "Agents",
	kind = "improved",
	summary = "Failed commands now print errors to stderr and include machine-readable error codes in `--json` and MCP responses.",
	body = "Output redirected to a file holds only output. Under `--json`, errors carry a `code` such as `revision-conflict`, `missing-item`, or `ambiguous-selector`, so scripts can retry a stale `--if-revision` without matching the message.",
}
