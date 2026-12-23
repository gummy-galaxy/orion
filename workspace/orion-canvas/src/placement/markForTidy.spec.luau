local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local markForTidy = require("@root/placement/markForTidy")

test.case("markForTidy marks custom groups too and keeps a pending marker", function(assert)
	local custom = OrionTesting.group("c", "Custom")
	custom.data.arrange = "custom"
	local pending = OrionTesting.group("p", "Pending")
	pending.data.layout = "pending"
	local doc = OrionTesting.createDoc({ custom, pending, OrionTesting.task("a", "A", "todo") })
	markForTidy(doc, "c")
	markForTidy(doc, "p")
	assert.eq(custom.data.layout, "refit")
	assert.eq(pending.data.layout, "pending")
	assert.throwsWith('"a" is an item, not a group', function()
		markForTidy(doc, "a")
	end)
end)
