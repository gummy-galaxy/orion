local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local selectItems = require("@root/query/selectItems")

test.case("selection keeps document order and excludes done cards unless asked", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task("first", "First", "done", nil, { repo = "orion" }),
		OrionTesting.task("second", "Second", "todo", nil, { repo = "orion" }),
	})
	local expression = [[repo = "orion"]]
	local open = selectItems(doc, expression, false)
	assert.eq(#open, 1)
	assert.eq(open[1].id, "second")
	local all = selectItems(doc, expression, true)
	assert.eq(#all, 2)
	assert.eq(all[1].id, "first")
	assert.eq(all[2].id, "second")
end)
