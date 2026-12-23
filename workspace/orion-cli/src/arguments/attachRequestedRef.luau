local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")

local attachRef = OrionCanvas.attachRef
local resolveRef = OrionCanvas.resolveRef

type Doc = OrionCommon.Doc

-- Attaches the --ref given to add or set, resolving it against the document's
-- sources.
local function attachRequestedRef(doc: Doc, id: string, input: string?)
	if input then
		attachRef(doc, id, resolveRef(input, doc.settings.sources))
	end
end

return attachRequestedRef
