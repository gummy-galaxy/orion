local json = require("@std/json")
local test = require("@std/test")

local OrionStorage = require("@workspace/orion-storage/src")
local OrionTesting = require("@workspace/orion-testing/src")

local writeDoc = OrionStorage.writeDoc

test.case("check reports a clean canvas as clean in text and as an empty list in JSON", function(assert)
	local outer = OrionTesting.group("outer", "Outer")
	outer.width = 600
	outer.height = 300
	local first = OrionTesting.task("a", "A", "todo", "outer")
	first.position = { x = 32, y = 78 }
	local second = OrionTesting.task("b", "B", "todo", "outer")
	second.position = { x = 280, y = 78 }
	local dir = OrionTesting.directory("check-clean")
	writeDoc(dir, OrionTesting.createDoc({ outer, first, second }))
	assert.eq(OrionTesting.run(dir, { "canvas", "check" }), "No layout problems found.")
	local values = json.asArray(json.deserialize(OrionTesting.run(dir, { "canvas", "check", "--json" })) :: json.Value)
	assert.eq(values and #values, 0)
	assert.eq(OrionTesting.run(dir, { "canvas", "check", "--group", "outer" }), "No layout problems found.")
end)
