local test = require("@std/test")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionTesting = require("@workspace/orion-testing/src")
local sortTasks = require("@root/output/sortTasks")

local derive = OrionCanvas.derive

test.case("sortTasks keeps cards that pass, the ones that unblock the most first", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task("b", "B", "todo"),
		OrionTesting.task("a", "A", "todo"),
		OrionTesting.task("root", "Root", "todo"),
		OrionTesting.task("skip", "Skip", "todo"),
		OrionTesting.group("group", "Group"),
	}, { { "root", "a" }, { "root", "b" } })

	local items = sortTasks(doc, derive(doc), function(item)
		return item.id ~= "skip"
	end)
	local ids = {}

	for _, item in items do
		table.insert(ids, item.id)
	end

	assert.eq(table.concat(ids, ","), "root,a,b")
end)
