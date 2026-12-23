local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local freeSpotBelow = require("@root/placement/freeSpotBelow")

local geometry = OrionCommon.geometry

local width = geometry.TASK_WIDTH
local height = geometry.TASK_HEIGHT
local step = height + geometry.GAP.inner.y

test.case("freeSpotBelow keeps a free spot and steps down a row past taken ones", function(assert)
	local first = OrionTesting.task("a", "A", "todo", "g")
	first.position = { x = 32, y = 78 }
	local second = OrionTesting.task("b", "B", "todo", "g")
	second.position = { x = 32, y = 78 + step }
	local doc = OrionTesting.createDoc({ OrionTesting.group("g", "G"), first, second })
	assert.eq(freeSpotBelow(doc, "g", { x = 400, y = 78 }, width, height), { x = 400, y = 78 })
	assert.eq(freeSpotBelow(doc, "g", { x = 32, y = 78 }, width, height), { x = 32, y = 78 + step * 2 })
	assert.eq(freeSpotBelow(doc, "g", { x = 32, y = 78 }, width, height, { b = true }), { x = 32, y = 78 + step })
end)
