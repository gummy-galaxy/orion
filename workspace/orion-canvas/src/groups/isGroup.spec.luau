local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local isGroup = require("@root/groups/isGroup")

test.case("isGroup is true for groups and false for cards", function(assert)
	assert.eq(isGroup(OrionTesting.group("g", "Group")), true)
	assert.eq(isGroup(OrionTesting.task("a", "A", "todo")), false)
end)
