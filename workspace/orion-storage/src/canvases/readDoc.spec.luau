local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local readDoc = require("@root/canvases/readDoc")
local writeDoc = require("@root/canvases/writeDoc")

test.case("readDoc is nil until the workspace has a data file", function(assert)
	local dir = OrionTesting.directory("read-missing")
	assert.eq(readDoc(dir), nil)

	writeDoc(dir, OrionTesting.createDoc({ OrionTesting.task("a", "A", "todo") }))
	local doc = readDoc(dir)
	assert.eq(doc and doc.nodes[1].id, "a")
end)
