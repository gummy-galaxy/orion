local getItem = require("@root/items/getItem")
local orionCommon = require("@workspace/orion-common/src")

type Doc = orionCommon.Doc
type Item = orionCommon.Item
type Position = orionCommon.Position

-- Sets where an item sits. A child's position is relative to its group, as the
-- app stores it.
local function placeItem(doc: Doc, id: string, position: Position): Item
	local item = getItem(doc, id)
	item.position = position
	return item
end

return placeItem
