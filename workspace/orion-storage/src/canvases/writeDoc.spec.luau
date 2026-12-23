local fs = require("@std/fs")
local path = require("@std/path")
local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local loadDoc = require("@root/canvases/loadDoc")
local writeDoc = require("@root/canvases/writeDoc")

test.case("writeDoc writes the document as given, without bumping its revision", function(assert)
	local dir = OrionTesting.directory("write-doc")
	local doc = OrionTesting.createDoc({ OrionTesting.task("a", "A", "todo") })
	doc.revision = 7
	writeDoc(dir, doc)

	local reread = loadDoc(dir)
	assert.eq(reread.revision, 7)
	assert.eq(reread.nodes[1].id, "a")
	assert.eq(fs.exists(path.join(dir, "orion.lock")), false)
end)
