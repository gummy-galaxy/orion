local root = require("../../pkg")

return {
	package = {
		name = "orion-common",
		version = root.package.metadata.version,
		files = root.package.metadata.memberFiles,
		dependencies = {},
	},
}
