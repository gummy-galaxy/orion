local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local placeItem = require("@root/placement/placeItem")

test.case("placeItem sets an item's position", function(assert)
	local doc = OrionTesting.createDoc({ OrionTesting.task("a", "A", "todo") })
	local item = placeItem(doc, "a", { x = 40, y = 80 })
	assert.eq(item, doc.nodes[1])
	assert.eq(item.position, { x = 40, y = 80 })
end)
