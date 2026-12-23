local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local isNote = require("@root/items/isNote")

test.case("isNote is true only for cards whose kind is note", function(assert)
	assert.eq(isNote(OrionTesting.task("n", "Remember", "todo", nil, { itemKind = "note" })), true)
	assert.eq(isNote(OrionTesting.task("a", "A", "todo")), false)
	assert.eq(isNote(OrionTesting.group("g", "Group")), false)
end)
