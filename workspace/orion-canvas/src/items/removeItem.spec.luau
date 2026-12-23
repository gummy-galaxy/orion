local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local findItem = require("@root/items/findItem")
local removeItem = require("@root/items/removeItem")

local task = OrionTesting.task

test.case("removing the last item of a nested group also drops the group above it when it empties", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("outer", "Outer"),
		OrionTesting.group("inner", "Inner", "outer"),
		task("a", "A", "todo", "inner"),
		OrionTesting.group("spare", "Spare"),
	})
	removeItem(doc, "a")
	assert.eq(findItem(doc, "inner"), nil)
	assert.eq(findItem(doc, "outer"), nil)
	assert.eq(findItem(doc, "spare") ~= nil, true)
end)
