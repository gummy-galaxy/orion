local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local isComponent = require("@root/items/isComponent")

test.case("isComponent is true only for cards whose kind is component", function(assert)
	assert.eq(isComponent(OrionTesting.task("api", "API", "todo", nil, { itemKind = "component" })), true)
	assert.eq(isComponent(OrionTesting.task("a", "A", "todo")), false)
	assert.eq(isComponent(OrionTesting.group("g", "Group")), false)
end)
