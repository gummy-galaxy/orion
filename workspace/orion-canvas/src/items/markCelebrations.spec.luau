local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local getRecordedStatuses = require("@root/items/getRecordedStatuses")
local markCelebrations = require("@root/items/markCelebrations")

local task = OrionTesting.task

test.case("markCelebrations flags a card that turns done and clears the flag when it reopens", function(assert)
	local doc = OrionTesting.createDoc({ task("a", "A", "active"), task("b", "B", "done") })
	local previous = getRecordedStatuses(doc)
	doc.nodes[1].data.status = "done"
	markCelebrations(doc, previous)
	assert.eq(doc.nodes[1].data.celebrate, true)
	assert.eq(doc.nodes[2].data.celebrate, nil)

	previous = getRecordedStatuses(doc)
	doc.nodes[1].data.status = "todo"
	markCelebrations(doc, previous)
	assert.eq(doc.nodes[1].data.celebrate, nil)
end)

test.case("markCelebrations keeps a flag until the card is reopened, and skips new cards and notes", function(assert)
	local doc = OrionTesting.createDoc({
		task("a", "A", "done", nil, { celebrate = true }),
		task("created", "Created done", "done"),
		task("n", "Note", "todo", nil, { itemKind = "note" }),
	})
	local previous = getRecordedStatuses(doc)
	doc.nodes[1].data.label = "Renamed"
	doc.nodes[3].data.status = "done"
	markCelebrations(doc, previous)
	assert.eq(doc.nodes[1].data.celebrate, true)
	assert.eq(doc.nodes[2].data.celebrate, nil)
	assert.eq(doc.nodes[3].data.celebrate, nil)
end)
