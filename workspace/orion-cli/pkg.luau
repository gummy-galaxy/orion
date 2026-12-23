return {
	package = {
		name = "orion",
		version = "0.1.0",
		dependencies = {
			["batteries"] = {
				rev = "v1.0.1-nightly.20261219",
				sourceKind = "github",
				source = "https://github.com/luau-lang/lute",
				target = "batteries",
			},
			["Archivist"] = {
				rev = "v0.3.1",
				sourceKind = "github",
				source = "https://github.com/flipbook-labs/archivist",
			},
		},
		dev_dependencies = {},
	},
}
