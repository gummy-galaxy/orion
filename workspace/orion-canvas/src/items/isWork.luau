local isComponent = require("@root/items/isComponent")
local isNote = require("@root/items/isNote")
local orionCommon = require("@workspace/orion-common/src")

type Item = orionCommon.Item

-- Cards that count as work. Notes and components pass blocking through and
-- never do.
local function isWork(item: Item): boolean
	return item.type == "task" and not isNote(item) and not isComponent(item)
end

return isWork
