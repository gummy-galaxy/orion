local root = require("../../pkg")

return {
	package = {
		name = "orion-sources",
		version = root.package.metadata.version,
		files = root.package.metadata.memberFiles,
		dependencies = {
			["orion-canvas"] = { sourceKind = "path", source = "../orion-canvas" },
			["orion-common"] = { sourceKind = "path", source = "../orion-common" },
			["orion-storage"] = { sourceKind = "path", source = "../orion-storage" },
		},
	},
}
