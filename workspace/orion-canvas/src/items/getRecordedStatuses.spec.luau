local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getRecordedStatuses = require("@root/items/getRecordedStatuses")

test.case("getRecordedStatuses reads each card's stored status, defaulting to todo", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("g", "Group"),
		OrionTesting.task("a", "A", "done"),
		OrionTesting.task("b", "B", "todo", nil, { status = false }),
	})
	assert.eq(getRecordedStatuses(doc), { a = "done", b = "todo" })
end)
