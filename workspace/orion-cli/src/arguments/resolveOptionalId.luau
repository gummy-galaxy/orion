local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local resolveId = orionCanvas.resolveId

type Doc = orionCommon.Doc

-- Resolves an optional id or selector, such as a --group, --after, or --before
-- value.
local function resolveOptionalId(doc: Doc, input: string?): string?
	return if input then resolveId(doc, input) else nil
end

return resolveOptionalId
