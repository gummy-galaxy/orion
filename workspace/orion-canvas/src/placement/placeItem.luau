local OrionCommon = require("@workspace/orion-common/src")
local getItem = require("@root/items/getItem")

type Doc = OrionCommon.Doc
type Item = OrionCommon.Item
type Position = OrionCommon.Position

-- Sets where an item sits. A child's position is relative to its group, as the
-- app stores it.
local function placeItem(doc: Doc, id: string, position: Position): Item
	local item = getItem(doc, id)
	item.position = position
	return item
end

return placeItem
