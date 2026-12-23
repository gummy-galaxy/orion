local getItem = require("@root/items/getItem")
local isGroup = require("@root/groups/isGroup")
local orionCommon = require("@workspace/orion-common/src")

type Doc = orionCommon.Doc
type Item = orionCommon.Item

local function getGroup(doc: Doc, id: string): Item
	local item = getItem(doc, id)
	assert(isGroup(item), `"{id}" is an item, not a group`)
	return item
end

return getGroup
