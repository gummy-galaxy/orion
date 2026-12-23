local fs = require("@std/fs")
local json = require("@std/json")
local path = require("@std/path")
local test = require("@std/test")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local OrionTesting = require("@workspace/orion-testing/src")

local findItem = OrionCanvas.findItem
local loadDoc = OrionStorage.loadDoc

test.case("media commands insert validated images and list the selected workspace", function(assert)
	local root, run = OrionTesting.createHarness("insert-image")
	local source = path.join(root, "sample.bin")
	local bytes = string.char(137, 80, 78, 71, 13, 10, 26, 10) .. "image bytes"
	fs.writeStringToFile(source, bytes)
	local value = json.asObject(
		json.deserialize(run({ "media", "add", tostring(source), "--label", "Concept", "--group", "ws", "--json" })) :: json.Value
	)
	local id = if value then value.id else nil
	assert.eq(value and value.label, "Concept")
	local doc = loadDoc(root)
	local item = if type(id) == "string" then findItem(doc, id) else nil
	assert.eq(item and item.type, "image")
	assert.eq(item and item.parentId, "ws")
	assert.eq(item and item.data.canvas, "default")
	assert.eq(item and item.width, 256)
	local asset = if item then item.data.asset else nil
	assert.eq(type(asset), "string")
	assert.eq(fs.readFileToString(path.join(root, "assets", asset :: string)), bytes)
	assert.strContains(run({ "media", "list" }), "Concept")
	assert.strContains(run({ "node", "show", id :: string }), "kind     image")
	local invalid = path.join(root, "invalid.png")
	fs.writeStringToFile(invalid, "not an image")
	assert.throwsWith("image must be PNG, JPEG, GIF, or WebP", function()
		run({ "media", "add", tostring(invalid) })
	end)
	assert.eq(loadDoc(root).revision, doc.revision)
	run({ "canvas", "create", "other" })
	assert.eq(run({ "media", "list", "--canvas", "other" }), "No media.")
	assert.throws(function()
		run({ "image", "list" })
	end)
	assert.throws(function()
		run({ "link", "insert", tostring(source) })
	end)
end)
