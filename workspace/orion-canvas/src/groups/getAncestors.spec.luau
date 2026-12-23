local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getAncestors = require("@root/groups/getAncestors")

test.case("getAncestors lists the groups above an item, nearest first", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("outer", "Outer"),
		OrionTesting.group("inner", "Inner", "outer"),
		OrionTesting.task("a", "A", "todo", "inner"),
	})
	assert.eq(getAncestors(doc, "a"), { "inner", "outer" })
	assert.eq(getAncestors(doc, "outer"), {})
	assert.eq(getAncestors(doc, "missing"), {})
end)
