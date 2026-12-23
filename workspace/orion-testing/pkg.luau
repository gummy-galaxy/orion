local root = require("../../pkg")

return {
	package = {
		name = "orion-testing",
		version = root.package.metadata.version,
		files = root.package.metadata.memberFiles,
		dependencies = {
			["orion-cli"] = { sourceKind = "path", source = "../orion-cli" },
			["orion-common"] = { sourceKind = "path", source = "../orion-common" },
			["orion-sources"] = { sourceKind = "path", source = "../orion-sources" },
			["orion-storage"] = { sourceKind = "path", source = "../orion-storage" },
		},
	},
}
