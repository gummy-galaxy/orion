local orionCommon = require("@workspace/orion-common/src")

type Item = orionCommon.Item

local function isGroup(item: Item): boolean
	return item.type == "cluster"
end

return isGroup
