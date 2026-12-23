local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local isWork = require("@root/items/isWork")

test.case("isWork counts steps and gates, but not notes, components, or groups", function(assert)
	assert.eq(isWork(OrionTesting.task("a", "A", "todo")), true)
	assert.eq(isWork(OrionTesting.task("g", "Ship", "todo", nil, { itemKind = "gate" })), true)
	assert.eq(isWork(OrionTesting.task("n", "Remember", "todo", nil, { itemKind = "note" })), false)
	assert.eq(isWork(OrionTesting.task("api", "API", "todo", nil, { itemKind = "component" })), false)
	assert.eq(isWork(OrionTesting.group("g", "Group")), false)
end)
