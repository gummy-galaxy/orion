local OrionCommon = require("@workspace/orion-common/src")

local getStringField = OrionCommon.getStringField

type Item = OrionCommon.Item

local function isGate(item: Item): boolean
	return item.type == "task" and getStringField(item.data.itemKind) == "gate"
end

return isGate
