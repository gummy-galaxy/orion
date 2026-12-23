local OrionCommon = require("@workspace/orion-common/src")

type Item = OrionCommon.Item

local function isGroup(item: Item): boolean
	return item.type == "cluster"
end

return isGroup
