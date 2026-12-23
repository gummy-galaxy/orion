local orionCommon = require("@workspace/orion-common/src")

local getStringField = orionCommon.getStringField

type Item = orionCommon.Item

local function isGate(item: Item): boolean
	return item.type == "task" and getStringField(item.data.itemKind) == "gate"
end

return isGate
