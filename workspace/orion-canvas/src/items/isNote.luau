local OrionCommon = require("@workspace/orion-common/src")

local getStringField = OrionCommon.getStringField

type Item = OrionCommon.Item

local function isNote(item: Item): boolean
	return item.type == "task" and getStringField(item.data.itemKind) == "note"
end

return isNote
