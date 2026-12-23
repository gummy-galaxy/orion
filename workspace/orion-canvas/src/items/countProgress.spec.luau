local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local countProgress = require("@root/items/countProgress")
local derive = require("@root/derive")

test.case("countProgress reads a group's totals and counts nothing for an unknown group", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("g", "Group"),
		OrionTesting.task("a", "A", "done", "g"),
		OrionTesting.task("b", "B", "todo", "g"),
		OrionTesting.task("api", "API", "todo", "g", { itemKind = "component" }),
	})
	local derived = derive(doc)
	assert.eq(countProgress(derived, "g"), { total = 2, done = 1, ready = 1, components = 1 })
	assert.eq(countProgress(derived, "missing"), { total = 0, done = 0, ready = 0, components = 0 })
end)
