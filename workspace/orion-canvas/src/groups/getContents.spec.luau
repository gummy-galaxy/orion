local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getContents = require("@root/groups/getContents")

test.case("getContents lists everything inside a group, parents before their children", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task("deep", "Deep", "todo", "inner"),
		OrionTesting.group("outer", "Outer"),
		OrionTesting.group("inner", "Inner", "outer"),
		OrionTesting.task("a", "A", "todo", "outer"),
		OrionTesting.task("b", "B", "todo"),
	})
	local ids = {}

	for _, item in getContents(doc, "outer") do
		table.insert(ids, item.id)
	end

	assert.eq(ids, { "inner", "a", "deep" })
	assert.eq(getContents(doc, "b"), {})
end)
