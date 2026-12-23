local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local isGate = require("@root/items/isGate")

test.case("isGate is true only for cards whose kind is gate", function(assert)
	assert.eq(isGate(OrionTesting.task("g", "Ship", "todo", nil, { itemKind = "gate" })), true)
	assert.eq(isGate(OrionTesting.task("a", "A", "todo")), false)
	assert.eq(isGate(OrionTesting.group("g", "Group")), false)
end)
