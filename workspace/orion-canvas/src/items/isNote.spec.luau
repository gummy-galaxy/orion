local test = require("@std/test")

local isNote = require("@root/items/isNote")
local testing = require("@workspace/orion-testing/src")

test.case("isNote is true only for cards whose kind is note", function(assert)
	assert.eq(isNote(testing.task("n", "Remember", "todo", nil, { itemKind = "note" })), true)
	assert.eq(isNote(testing.task("a", "A", "todo")), false)
	assert.eq(isNote(testing.group("g", "Group")), false)
end)
