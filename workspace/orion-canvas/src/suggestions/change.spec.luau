local json = require("@std/json")
local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local change = require("@root/suggestions/change")
local computeAsync = require("@root/suggestions/computeAsync")
local getItem = require("@root/items/getItem")
local getStored = require("@root/suggestions/getStored")
local save = require("@root/suggestions/save")

local function runUnexpected(_argv: { string }, _stdin: string?): OrionCommon.CommandResult
	error("unexpected command call")
end

local function getSuggestions(doc: OrionCommon.Doc)
	return computeAsync(doc, "unsorted", nil, runUnexpected, "2026-10-04T00:00:00Z")
end

local function getPair(extraA: json.Object?, extraB: json.Object?)
	return OrionTesting.createDoc({
		OrionTesting.task("a", "First work", "todo", nil, extraA),
		OrionTesting.task("b", "Second work", "todo", nil, extraB),
	})
end

test.case("suggestions apply asks the app to tidy groups that lost cards", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("unsorted", "Unsorted"),
		OrionTesting.task("a", "Avatar one", "todo", "unsorted"),
		OrionTesting.task("b", "Avatar two", "todo", "unsorted"),
		OrionTesting.task("c", "Something else", "todo", "unsorted"),
	}, {})
	save(doc, {
		createdAt = "2026-10-04T00:00:00Z",
		groups = { { id = "s1", title = "Avatars", members = { "a", "b" }, reason = "", source = "agent" } },
	})
	change(doc, "apply", { "s1" }, false)
	local unsorted = getItem(doc, "unsorted")
	assert.eq(unsorted.data.layout, "refit")
	assert.eq(getItem(doc, "c").parentId, "unsorted")
end)

test.case("suggestions dismiss removes chosen suggestions without moving cards", function(assert)
	local doc = getPair(
		json.object({ repo = "vocksel/app", refs = { { source = "hop", kind = "branch", key = "vocksel/app@same" } } }),
		json.object({ repo = "vocksel/app", refs = { { source = "hop", kind = "branch", key = "vocksel/app@same" } } })
	)
	save(doc, getSuggestions(doc))
	local changed = change(doc, "dismiss", { "s1" }, false)
	assert.eq(changed[1], "s1")
	assert.eq(#getStored(doc).groups, 0)
	assert.eq(doc.nodes[1].parentId, nil)
end)
