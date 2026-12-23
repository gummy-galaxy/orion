local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local attachRef = orionCanvas.attachRef
local resolveRef = orionCanvas.resolveRef

type Doc = orionCommon.Doc

-- Attaches the --ref given to add or set, resolving it against the document's
-- sources.
local function attachRequestedRef(doc: Doc, id: string, input: string?)
	if input then
		attachRef(doc, id, resolveRef(input, doc.settings.sources))
	end
end

return attachRequestedRef
