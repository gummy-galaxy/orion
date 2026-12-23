local OrionCommon = require("@workspace/orion-common/src")
local getItem = require("@root/items/getItem")
local isGroup = require("@root/groups/isGroup")

type Doc = OrionCommon.Doc
type Item = OrionCommon.Item

local function getGroup(doc: Doc, id: string): Item
	local item = getItem(doc, id)
	assert(isGroup(item), `"{id}" is an item, not a group`)
	return item
end

return getGroup
