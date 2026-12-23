local json = require("@std/json")
local test = require("@std/test")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local OrionTesting = require("@workspace/orion-testing/src")

local getItem = OrionCanvas.getItem
local loadDoc = OrionStorage.loadDoc
local writeDoc = OrionStorage.writeDoc

local function report(text: string): json.Object
	return json.asObject(json.deserialize(text) :: json.Value) :: json.Object
end

test.case("tidy marks groups for the app and says the layout runs when it opens", function(assert)
	local dir, run = OrionTesting.createHarness("tidy-mark")
	assert.strContains(run({ "group", "tidy", "ws" }), "Marked 1 group to tidy at revision 0 → 1")
	local text = run({ "group", "tidy", "ws", "--dry-run" })
	assert.strContains(text, "Would tidy 1 group at revision 1")
	assert.eq(loadDoc(dir).revision, 1)
	local doc = loadDoc(dir)
	assert.eq(getItem(doc, "ws").data.layout, "refit")
	local tidied = report(OrionTesting.run(dir, { "group", "tidy", "ws", "--json" }))
	assert.eq(tidied.appConnected, false)
	assert.eq(tidied.revision, 2)
	assert.eq(getItem(loadDoc(dir), "ws").data.layout, "refit")
end)

test.case("tidy previews without marking, and text output names the app's next step", function(assert)
	local dir, run = OrionTesting.createHarness("tidy-preview")
	local preview = run({ "group", "tidy", "ws", "--dry-run" })
	assert.strContains(preview, "Would tidy 1 group at revision 0")
	assert.strNotContains(preview, "No app is connected")
	assert.eq(getItem(loadDoc(dir), "ws").data.layout, nil)
	assert.strContains(run({ "group", "tidy", "ws" }), "No app is connected, so the layout runs when the app opens.")
end)

test.case("tidy keeps a pending marker and accepts a where expression", function(assert)
	local dir = OrionTesting.directory("tidy-pending")
	local pending = OrionTesting.group("pending", "Pending")
	pending.data.layout = "pending"
	writeDoc(dir, OrionTesting.createDoc({ pending, OrionTesting.group("other", "Other") }))
	assert.strContains(OrionTesting.run(dir, { "group", "tidy", "--where", [[label = "Other"]] }), "Marked 1 group")
	assert.eq(getItem(loadDoc(dir), "other").data.layout, "refit")
	OrionTesting.run(dir, { "group", "tidy", "pending" })
	assert.eq(getItem(loadDoc(dir), "pending").data.layout, "pending")
end)

test.case("tidy rejects cards, unknown ids, and stale revisions without writing", function(assert)
	local dir, run = OrionTesting.createHarness("tidy-reject")
	assert.throwsWith('"ci" is an item, not a group', function()
		run({ "group", "tidy", "ci" })
	end)
	assert.throwsWith('no item or group with id "missing"', function()
		run({ "group", "tidy", "ws", "missing" })
	end)
	assert.throwsWith("revision changed: expected 4, current 0", function()
		run({ "group", "tidy", "ws", "--if-revision", "4" })
	end)
	assert.throwsWith("--if-revision must be a nonnegative integer", function()
		run({ "group", "tidy", "ws", "--if-revision", "x" })
	end)
	assert.eq(loadDoc(dir).revision, 0)
	assert.eq(getItem(loadDoc(dir), "ws").data.layout, nil)
end)
