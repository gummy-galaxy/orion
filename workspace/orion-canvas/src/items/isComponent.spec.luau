local test = require("@std/test")

local isComponent = require("@root/items/isComponent")
local testing = require("@workspace/orion-testing/src")

test.case("isComponent is true only for cards whose kind is component", function(assert)
	assert.eq(isComponent(testing.task("api", "API", "todo", nil, { itemKind = "component" })), true)
	assert.eq(isComponent(testing.task("a", "A", "todo")), false)
	assert.eq(isComponent(testing.group("g", "Group")), false)
end)
