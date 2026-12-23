local json = require("@std/json")
local test = require("@std/test")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local OrionTesting = require("@workspace/orion-testing/src")
local cli = require("@root")

local findItem = OrionCanvas.findItem
local getStored = OrionCanvas.getStoredSuggestions
local getWorkspaceDir = OrionStorage.getWorkspaceDir
local loadDoc = OrionStorage.loadDoc
local runTransaction = OrionStorage.runTransaction
local save = OrionCanvas.saveSuggestions
local writeDoc = OrionStorage.writeDoc

test.case("suggestions apply keeps links, marks layout pending, and prunes empty Unsorted", function(assert)
	local dir = OrionTesting.directory("suggest-apply")
	local doc = OrionTesting.createDoc({
		OrionTesting.group("unsorted", "Unsorted"),
		OrionTesting.task(
			"a",
			"Avatar one",
			"todo",
			"unsorted",
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@same" } },
			})
		),
		OrionTesting.task(
			"b",
			"Avatar two",
			"todo",
			"unsorted",
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@same" } },
			})
		),
	}, { { "a", "b" } })
	doc.links[1].origin = "mention"
	writeDoc(dir, doc)
	local output = {}

	local function run(args: { string })
		table.clear(output)
		cli.execute(args, {
			dataDir = dir,
			write = function(value)
				table.insert(output, value)
			end,
		})
		return table.concat(output)
	end

	run({ "suggestion", "find", "--dry-run" })
	assert.eq(loadDoc(dir).revision, 0)
	run({ "suggestion", "find" })
	assert.strContains(run({ "suggestion", "list" }), "s1")
	run({ "suggestion", "apply", "s1" })
	local after = loadDoc(dir)
	assert.eq(after.revision, 2)
	assert.eq(findItem(after, "unsorted"), nil)
	assert.eq(#after.links, 1)
	assert.eq(after.links[1].origin, "mention")
	assert.eq(after.nodes[1].parentId, after.nodes[3].id)
	assert.eq(after.nodes[2].parentId, after.nodes[3].id)
	assert.eq(after.nodes[3].data.layout, "pending")
	assert.eq(#getStored(after).groups, 0)
end)

test.case("suggestions apply and dismiss select their workspace", function(assert)
	local root, run = OrionTesting.createHarness("suggestions-workspace")
	run({ "canvas", "create", "roblox" })
	local dir = getWorkspaceDir(root, "roblox")

	local function saveSuggestion()
		writeDoc(
			dir,
			OrionTesting.createDoc({
				OrionTesting.task("a", "First work", "todo"),
				OrionTesting.task("b", "Second work", "todo"),
			})
		)
		runTransaction(dir, function(doc)
			save(doc, {
				createdAt = "2026-10-04T00:00:00Z",
				groups = {
					{
						id = "s1",
						title = "Related work",
						members = { "a", "b" },
						reason = "Linked work",
						source = "heuristic",
					},
				},
			})
		end)
	end

	saveSuggestion()
	assert.eq(run({ "suggestion", "list" }), "No group suggestions.")
	assert.strContains(run({ "suggestion", "apply", "--all", "--canvas", "roblox" }), "Applied 1 suggestions")
	assert.eq(#getStored(loadDoc(dir)).groups, 0)
	assert.eq(#loadDoc(root).nodes, 3)
	saveSuggestion()
	assert.strContains(run({ "--canvas", "roblox", "suggestion", "dismiss", "s1" }), "Dismissed 1 suggestions")
	assert.eq(#getStored(loadDoc(dir)).groups, 0)
	assert.eq(#loadDoc(dir).nodes, 2)
end)
