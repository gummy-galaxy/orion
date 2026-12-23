local orionCommon = require("@workspace/orion-common/src")

local getStringField = orionCommon.getStringField

type Item = orionCommon.Item

local function isNote(item: Item): boolean
	return item.type == "task" and getStringField(item.data.itemKind) == "note"
end

return isNote
