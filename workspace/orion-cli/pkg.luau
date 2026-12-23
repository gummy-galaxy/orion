local root = require("../../pkg")

return {
	package = {
		name = "orion-cli",
		version = root.package.metadata.version,
		files = root.package.metadata.memberFiles,
		dependencies = {
			["orion-canvas"] = { sourceKind = "path", source = "../orion-canvas" },
			["orion-common"] = { sourceKind = "path", source = "../orion-common" },
			["orion-server"] = { sourceKind = "path", source = "../orion-server" },
			["orion-sources"] = { sourceKind = "path", source = "../orion-sources" },
			["orion-storage"] = { sourceKind = "path", source = "../orion-storage" },
			["orion-telemetry"] = { sourceKind = "path", source = "../orion-telemetry" },
		},
	},
}
