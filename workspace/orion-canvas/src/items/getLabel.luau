local orionCommon = require("@workspace/orion-common/src")

local getStringField = orionCommon.getStringField

type Item = orionCommon.Item

local function getLabel(item: Item): string
	return getStringField(item.data.label) or ""
end

return getLabel
