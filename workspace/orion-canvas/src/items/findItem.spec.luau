local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local findItem = require("@root/items/findItem")

test.case("findItem returns the item with an id, or nil", function(assert)
	local doc = OrionTesting.createDoc({ OrionTesting.group("g", "Group"), OrionTesting.task("a", "A", "todo", "g") })
	assert.eq(findItem(doc, "a"), doc.nodes[2])
	assert.eq(findItem(doc, "g"), doc.nodes[1])
	assert.eq(findItem(doc, "missing"), nil)
end)
