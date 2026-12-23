local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local overlapsSibling = require("@root/placement/overlapsSibling")

local geometry = OrionCommon.geometry

local width = geometry.TASK_WIDTH
local height = geometry.TASK_HEIGHT
local gap = geometry.GAP.inner

local function setup()
	local card = OrionTesting.task("a", "A", "todo", "g")
	card.position = { x = 100, y = 100 }
	local stranger = OrionTesting.task("b", "B", "todo")
	stranger.position = { x = 400, y = 100 }
	return OrionTesting.createDoc({ OrionTesting.group("g", "G"), card, stranger })
end

test.case("overlapsSibling counts a box closer than a row gap to a sibling", function(assert)
	local doc = setup()
	assert.eq(overlapsSibling(doc, "g", { x = 100, y = 100 + height + gap.y - 1 }, width, height), true)
	assert.eq(overlapsSibling(doc, "g", { x = 100, y = 100 + height + gap.y }, width, height), false)
	assert.eq(overlapsSibling(doc, "g", { x = 100 + width + gap.y, y = 100 }, width, height), false)
end)

test.case("overlapsSibling only checks the parent's children and leaves out skipped ids", function(assert)
	local doc = setup()
	assert.eq(overlapsSibling(doc, "g", { x = 400, y = 100 }, width, height), false)
	assert.eq(overlapsSibling(doc, "g", { x = 100, y = 100 }, width, height, { a = true }), false)
end)
