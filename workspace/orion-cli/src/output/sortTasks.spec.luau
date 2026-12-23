local test = require("@std/test")

local orionCanvas = require("@workspace/orion-canvas/src")
local sortTasks = require("@root/output/sortTasks")
local testing = require("@workspace/orion-testing/src")

local derive = orionCanvas.derive

test.case("sortTasks keeps cards that pass, the ones that unblock the most first", function(assert)
	local doc = testing.createDoc({
		testing.task("b", "B", "todo"),
		testing.task("a", "A", "todo"),
		testing.task("root", "Root", "todo"),
		testing.task("skip", "Skip", "todo"),
		testing.group("group", "Group"),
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
