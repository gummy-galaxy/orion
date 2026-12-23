local orionCommon = require("@workspace/orion-common/src")

type Doc = orionCommon.Doc

local function createEmptyDoc(): Doc
	return {
		version = 2,
		revision = 0,
		settings = { sources = {}, checkSnoozes = {} },
		nodes = {},
		links = {},
	}
end

return createEmptyDoc
