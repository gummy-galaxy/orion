local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local markForRefit = require("@root/placement/markForRefit")

test.case("markForRefit marks a group, keeps a pending marker, and skips custom groups", function(assert)
	local group = OrionTesting.group("g", "Group")
	markForRefit(group)
	assert.eq(group.data.layout, "refit")

	local pending = OrionTesting.group("p", "Pending")
	pending.data.layout = "pending"
	markForRefit(pending)
	assert.eq(pending.data.layout, "pending")

	local custom = OrionTesting.group("c", "Custom")
	custom.data.arrange = "custom"
	markForRefit(custom)
	assert.eq(custom.data.layout, nil)
end)
