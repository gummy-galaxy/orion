local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")

local findSameRef = OrionCanvas.findSameRef

type Doc = OrionCommon.Doc
type Item = OrionCommon.Item
type Ref = OrionCommon.Ref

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
