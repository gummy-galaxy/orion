local OrionCommon = require("@workspace/orion-common/src")

type Doc = OrionCommon.Doc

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
