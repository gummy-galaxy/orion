local root = require("../../pkg")

return {
	package = {
		name = "orion-telemetry",
		version = root.package.metadata.version,
		files = root.package.metadata.memberFiles,
		dependencies = {
			["orion-common"] = { sourceKind = "path", source = "../orion-common" },
		},
	},
}
