local OrionCommon = require("@workspace/orion-common/src")
local isComponent = require("@root/items/isComponent")
local isNote = require("@root/items/isNote")

type Item = OrionCommon.Item

-- Cards that count as work. Notes and components pass blocking through and
-- never do.
local function isWork(item: Item): boolean
	return item.type == "task" and not isNote(item) and not isComponent(item)
end

return isWork
