local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")

local resolveId = OrionCanvas.resolveId

type Doc = OrionCommon.Doc

-- Resolves an optional id or selector, such as a --group, --after, or --before
-- value.
local function resolveOptionalId(doc: Doc, input: string?): string?
	return if input then resolveId(doc, input) else nil
end

return resolveOptionalId
