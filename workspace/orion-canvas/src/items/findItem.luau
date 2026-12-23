local OrionCommon = require("@workspace/orion-common/src")

type Doc = OrionCommon.Doc
type Item = OrionCommon.Item

local function findItem(doc: Doc, id: string): Item?
	for _, item in doc.nodes do
		if item.id == id then
			return item
		end
	end

	return nil
end

return findItem
