local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getNeighborGroup = require("@root/groups/getNeighborGroup")

test.case("getNeighborGroup takes the group asked for, then the neighbor's group", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("g", "G"),
		OrionTesting.group("h", "H"),
		OrionTesting.task("a", "A", "todo", "g"),
		OrionTesting.task("b", "B", "todo", "h"),
		OrionTesting.task("c", "C", "todo"),
	})
	assert.eq(getNeighborGroup(doc, "h", "a", nil), "h")
	assert.eq(getNeighborGroup(doc, nil, "a", "b"), "g")
	assert.eq(getNeighborGroup(doc, nil, nil, "b"), "h")
	assert.eq(getNeighborGroup(doc, nil, "c", nil), nil)
	assert.eq(getNeighborGroup(doc, nil, nil, nil), nil)
end)

test.case("getNeighborGroup refuses a group or neighbor that doesn't exist", function(assert)
	local doc = OrionTesting.createDoc({ OrionTesting.task("a", "A", "todo") })
	assert.eq(pcall(getNeighborGroup, doc, "missing", nil, nil), false)
	assert.eq(pcall(getNeighborGroup, doc, nil, "missing", nil), false)
end)
