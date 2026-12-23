local OrionCommon = require("@workspace/orion-common/src")

local getStringField = OrionCommon.getStringField

type Item = OrionCommon.Item

local function getLabel(item: Item): string
	return getStringField(item.data.label) or ""
end

return getLabel
