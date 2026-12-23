local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local findItem = require("@root/items/findItem")
local pruneEmptied = require("@root/groups/pruneEmptied")

test.case("pruneEmptied removes an empty group and each empty group above it", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("top", "Top"),
		OrionTesting.group("outer", "Outer", "top"),
		OrionTesting.group("inner", "Inner", "outer"),
		OrionTesting.task("a", "A", "todo", "top"),
	})
	pruneEmptied(doc, "inner")
	assert.eq(findItem(doc, "inner"), nil)
	assert.eq(findItem(doc, "outer"), nil)
	assert.eq(findItem(doc, "top") ~= nil, true)
end)

test.case("pruneEmptied keeps a group with something inside and ignores cards and nil", function(assert)
	local doc = OrionTesting.createDoc({ OrionTesting.group("g", "Group"), OrionTesting.task("a", "A", "todo", "g") })
	pruneEmptied(doc, "g")
	pruneEmptied(doc, "a")
	pruneEmptied(doc, nil)
	assert.eq(#doc.nodes, 2)
end)
