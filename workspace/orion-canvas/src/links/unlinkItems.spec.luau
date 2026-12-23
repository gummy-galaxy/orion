local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local unlinkItems = require("@root/links/unlinkItems")

test.case("unlinkItems removes the link between two items and refuses a missing one", function(assert)
	local doc = OrionTesting.createDoc(
		{ OrionTesting.task("a", "A", "todo"), OrionTesting.task("b", "B", "todo") },
		{ { "a", "b" }, { "b", "a", "related" } }
	)
	unlinkItems(doc, "a", "b")
	assert.eq(#doc.links, 1)
	assert.eq(doc.links[1].from, "b")
	assert.throwsWith('no link from "a" to "b"', function()
		unlinkItems(doc, "a", "b")
	end)
end)
