return {
	categories = { "Canvas", "Cards", "Agents", "Sources", "Desktop app", "Under the hood" },
	collapsed = { "Under the hood" },
	-- Raised temporarily for the .md -> .luau migration of 31 pending entries
	-- plus 1 new entry; lower back to 1 (or 2) after this migration merges.
	maxEntriesPerPullRequest = 32,
	kind = {
		new = { text = "NEW", color = "#1a7f37" },
		improved = { text = "IMPROVED", color = "#0969da" },
		fixed = { text = "FIXED", color = "#8250df" },
		breaking = { text = "BREAKING", color = "#cf222e" },
	},
	version = {
		current = "0.1.0",
		-- Changewrite looks up its default patterns by the path as written, so
		-- these mirrors in subfolders each need their own pattern. Each one
		-- matches the first version field in its file.
		mirror = {
			{
				file = "workspace/orion-app/package.json",
				pattern = "[\"']version[\"']%s*:%s*[\"']([^\"']+)[\"']",
			},
			{ file = "workspace/orion-cli/pkg.luau", pattern = "version%s*=%s*[\"']([^\"']+)[\"']" },
			{ file = "workspace/orion-desktop/Cargo.toml", pattern = "version%s*=%s*[\"']([^\"']+)[\"']" },
			{
				file = "workspace/orion-desktop/package.json",
				pattern = "[\"']version[\"']%s*:%s*[\"']([^\"']+)[\"']",
			},
			{ file = "workspace/orion-desktop/tauri.conf.json", pattern = '"version"%s*:%s*"([^"]+)"' },
		},
	},
}
