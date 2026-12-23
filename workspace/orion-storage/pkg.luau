local root = require("../../pkg")

return {
	package = {
		name = "orion-storage",
		version = root.package.metadata.version,
		files = root.package.metadata.memberFiles,
		dependencies = {
			["orion-canvas"] = { sourceKind = "path", source = "../orion-canvas" },
			["orion-common"] = { sourceKind = "path", source = "../orion-common" },
		},
	},
}
