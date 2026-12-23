local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getLabel = require("@root/items/getLabel")

test.case("getLabel reads an item's label, or an empty string without one", function(assert)
	assert.eq(getLabel(OrionTesting.task("a", "Ship it", "todo")), "Ship it")
	assert.eq(getLabel(OrionTesting.task("b", "B", "todo", nil, { label = 12 })), "")
end)
