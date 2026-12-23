local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local findSameRef = orionCanvas.findSameRef

type Doc = orionCommon.Doc
type Item = orionCommon.Item
type Ref = orionCommon.Ref

-- The card that already tracks this ref, matched the way ingest matches it.
local function findExisting(doc: Doc, ref: Ref): Item?
	for _, item in doc.nodes do
		if item.type == "task" and findSameRef(item, ref) then
			return item
		end
	end

	return nil
end

return findExisting
