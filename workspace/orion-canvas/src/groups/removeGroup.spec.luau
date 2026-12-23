local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local findItem = require("@root/items/findItem")
local removeGroup = require("@root/groups/removeGroup")

test.case("removeGroup removes a group with everything inside, reconnecting around notes", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("g", "Group"),
		OrionTesting.group("inner", "Inner", "g"),
		OrionTesting.task("a", "A", "todo"),
		OrionTesting.task("n", "Note", "todo", "inner", { itemKind = "note" }),
		OrionTesting.task("b", "B", "todo"),
	}, { { "a", "n" }, { "n", "b" } })
	removeGroup(doc, "g")
	assert.eq(#doc.nodes, 2)
	assert.eq(findItem(doc, "inner"), nil)
	assert.eq(#doc.links, 1)
	assert.eq({ doc.links[1].from, doc.links[1].to }, { "a", "b" })
end)

test.case("removeGroup drops a parent it leaves empty", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("outer", "Outer"),
		OrionTesting.group("inner", "Inner", "outer"),
		OrionTesting.task("a", "A", "todo", "inner"),
	})
	removeGroup(doc, "inner")
	assert.eq(#doc.nodes, 0)
end)
