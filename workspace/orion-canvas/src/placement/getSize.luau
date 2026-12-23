local estimateTaskHeight = require("@root/placement/estimateTaskHeight")
local orionCommon = require("@workspace/orion-common/src")

local geometry = orionCommon.geometry

type Item = orionCommon.Item

-- The size the app draws an item at. A card takes the height the app last
-- measured for it, or an estimate from its text until the app has measured it.
-- Groups and images use their stored width and height.
local function getSize(item: Item): (number, number)
	if item.type == "task" then
		return geometry.TASK_WIDTH, item.height or estimateTaskHeight(item)
	end

	return item.width or geometry.GROUP_SIZE.width, item.height or geometry.GROUP_SIZE.height
end

return getSize
