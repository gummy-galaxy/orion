local test = require("@std/test")

local isGroup = require("@root/groups/isGroup")
local testing = require("@workspace/orion-testing/src")

test.case("isGroup is true for groups and false for cards", function(assert)
	assert.eq(isGroup(testing.group("g", "Group")), true)
	assert.eq(isGroup(testing.task("a", "A", "todo")), false)
end)
