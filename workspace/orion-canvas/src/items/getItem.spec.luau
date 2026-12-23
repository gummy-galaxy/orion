local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getItem = require("@root/items/getItem")

test.case("getItem returns the item with an id and refuses a missing one", function(assert)
	local doc = OrionTesting.createDoc({ OrionTesting.task("a", "A", "todo") })
	assert.eq(getItem(doc, "a"), doc.nodes[1])
	assert.throwsWith('no item or group with id "missing"', function()
		getItem(doc, "missing")
	end)
end)
