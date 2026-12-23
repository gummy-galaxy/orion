local fs = require("@std/fs")
local json = require("@std/json")
local path = require("@std/path")
local test = require("@std/test")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local OrionStorage = require("@workspace/orion-storage/src")
local OrionTesting = require("@workspace/orion-testing/src")
local aliasTypes = require("@root/aliases/types")
local buildTools = require("@root/mcp/catalog/buildTools")
local cli = require("@root")
local describeCommands = require("@root/describeCommands")
local serializeFailure = require("@root/output/serializeFailure")

local findRef = OrionCanvas.findRef
local getItem = OrionCanvas.getItem
local getVersion = OrionCommon.getVersion
local loadDoc = OrionStorage.loadDoc
local runTransaction = OrionStorage.runTransaction
local writeDoc = OrionStorage.writeDoc

-- The first capture of `pattern` in `text`, such as the id a command printed.
local function capture(text: string, pattern: string): string
	return (text:match(pattern) or error(`"{pattern}" isn't in "{text}"`)) :: string
end

test.case("help opens with the shared orientation and no MCP tool names", function(assert)
	local _, run = OrionTesting.createHarness("help-orientation")
	local text = run({ "help" })
	assert.strContains(text, "canvas")
	assert.strContains(text, "replaces its whole text")
	assert.strContains(text, "branch:<owner>/<repo>@<branch>")
	assert.strNotContains(text, "orion_")
end)

test.case("help --all lists every command with its options, and as JSON", function(assert)
	local _, run = OrionTesting.createHarness("help-all")
	local text = run({ "help", "--all" })
	assert.strContains(text, "replaces its whole text")
	assert.strContains(text, "card: Work items on the canvas")
	assert.strContains(text, "  orion card set [id]")
	assert.strContains(text, "--if-revision <value>")
	assert.strContains(text, "  orion source add github")
	assert.strContains(text, "Fields: kind")
	assert.strNotContains(text, "\27[")
	assert.strNotContains(text, "orion_")

	local described = json.asObject(json.deserialize(run({ "help", "--all", "--json" })) :: json.Value)
	local commands = described and json.asArray(described.commands)
	assert.eq(described and described.name, "orion")
	assert.eq(commands and #commands > 0, true)

	assert.throwsWith("leave out the command name", function()
		run({ "help", "card", "--all" })
	end)
end)

-- Collects each command's declaration problems: a leaf with none, and a skip or
-- omission with no reason.
local function findUndeclared(command: describeCommands.CommandDescription, problems: { string })
	local declaration = command.mcp

	if declaration and declaration.skip ~= nil then
		if declaration.skip == "" then
			table.insert(problems, `{command.name} skips MCP without a reason`)
		end

		return
	elseif #command.commands == 0 and command.name ~= "orion" then
		if declaration == nil then
			table.insert(problems, `{command.name} declares no MCP tool`)
		end

		for _, omission in if declaration then declaration.omit or {} else {} do
			if omission.reason == "" then
				table.insert(problems, `{command.name} omits --{omission.option} without a reason`)
			end
		end
	end

	for _, child in command.commands do
		findUndeclared(child, problems)
	end
end

test.case("every command declares its MCP tool, or why it has none", function(assert)
	local problems: { string } = {}
	findUndeclared(cli.describe(), problems)
	assert.eq(table.concat(problems, "\n"), "")

	local tools = buildTools(cli.describe())
	local names: { [string]: boolean } = {}

	for _, tool in tools do
		names[tool.name] = true
	end

	assert.eq(names.orion_card_create, true)
	assert.eq(names.orion_next, true)
	assert.eq(names.orion_help, nil)
	assert.eq(names.orion_source_add_github, true)
	assert.eq(names.orion_source_add_hop, true)
	assert.eq(names.orion_source_remove, true)
	assert.eq(names.orion_source_add_jira, nil)
end)

test.case("ready lists startable work, most unblocking first", function(assert)
	local _, run = OrionTesting.createHarness("ready")
	local text = run({ "next" })
	assert.strContains(text, "ci")
	assert.strContains(text, "unblocks 1")
	assert.strNotContains(text, "pub")
end)

test.case("add, link, and done change the shared data", function(assert)
	local dir, run = OrionTesting.createHarness("edit")
	local added = run({ "card", "create", "Write", "release", "notes", "--group", "ws" })
	local id = capture(added, "^Added (%S+) · Write release notes")
	run({ "link", "create", "pub", id })
	local shown = json.asObject(json.deserialize(run({ "node", "show", id, "--json" })) :: json.Value)
	assert.eq(shown and shown.status, "blocked")
	run({ "card", "done", "ci" })
	run({ "card", "done", "pub" })
	assert.eq(loadDoc(dir).revision, 4)
	assert.strContains(run({ "next" }), id)
end)

test.case("group create makes an empty group that cards can be added to by its id", function(assert)
	local dir, run = OrionTesting.createHarness("group-create")
	local week = capture(run({ "group", "create", "Week", "1" }), "^Created group (%S+) · Week 1")
	local monday = capture(run({ "group", "create", "Monday", "--in", week }), "^Created group (%S+) · Monday")
	local ship = capture(run({ "card", "create", "Ship", "--group", week }), "^Added (%S+)")
	local plan = capture(run({ "card", "create", "Plan", "--group", monday }), "^Added (%S+)")
	local doc = loadDoc(dir)
	assert.eq(getItem(doc, monday).parentId, week)
	assert.eq(getItem(doc, ship).parentId, week)
	assert.eq(getItem(doc, plan).parentId, monday)
end)

test.case("group create prints the new group as JSON with the revision it made", function(assert)
	local _, run = OrionTesting.createHarness("group-create-json")
	local result = json.asObject(json.deserialize(run({ "group", "create", "Foundation", "--json" })) :: json.Value)
	local made = if result then json.asObject(result.item) else nil
	assert.eq(result and result.revision, 1)
	assert.eq(OrionTesting.isRandomId(made and made.id), true)
	assert.eq(made and made.kind, "group")
	assert.eq(made and made.status, nil)
	assert.eq(made and made.waitsOn, nil)
end)

test.case("a bare group label is not looked up as an id", function(assert)
	local _, run = OrionTesting.createHarness("group-label")
	run({ "group", "create", "Week", "1" })
	assert.throwsWith('no item or group with id "Week 1"', function()
		run({ "card", "create", "Ship", "--group", "Week 1" })
	end)
end)

test.case("group parses comma-separated ids with spaces and empty entries", function(assert)
	local dir, run = OrionTesting.createHarness("group-items")
	run({ "group", "create", "Milestone", "--items", " ci, pub, , " })
	local doc = loadDoc(dir)
	assert.eq(doc.nodes[2].parentId, doc.nodes[3].parentId)
	assert.eq(doc.nodes[2].parentId == "ws", false)
end)

test.case("group set arranges a group and node show reports it", function(assert)
	local dir, run = OrionTesting.createHarness("arrange")
	local shown = json.asObject(json.deserialize(run({ "node", "show", "ws", "--json" })) :: json.Value)
	assert.eq(shown and shown.arrange, "auto")
	run({ "group", "set", "ws", "--arrange", "custom" })
	shown = json.asObject(json.deserialize(run({ "node", "show", "ws", "--json" })) :: json.Value)
	assert.eq(shown and shown.arrange, "custom")
	assert.strContains(run({ "node", "show", "ws" }), "arrange  custom")
	run({ "group", "set", "ws", "--arrange", "auto" })
	assert.eq(loadDoc(dir).nodes[1].data.layout, "refit")
	assert.throwsWith("Unknown argument: arrange", function()
		run({ "card", "set", "pub", "--arrange", "custom" })
	end)
	local item = json.asObject(json.deserialize(run({ "node", "show", "pub", "--json" })) :: json.Value)
	assert.eq(item and item.arrange, nil)
end)

test.case("set renames items and groups and reports the new labels", function(assert)
	local dir, run = OrionTesting.createHarness("set-label")
	assert.eq(run({ "card", "set", "pub", "--label", "New item name" }), "Updated pub · New item name")
	assert.eq(run({ "group", "set", "ws", "--label", "New group name" }), "Updated ws · New group name")
	local doc = loadDoc(dir)
	assert.eq(doc.nodes[1].data.label, "New group name")
	assert.eq(doc.nodes[3].data.label, "New item name")
end)

test.case("ingest refreshes pull request cards without any sources configured", function(assert)
	local dir, run = OrionTesting.createHarness("ingest-refresh")
	local text = run({ "ingest" }, function(argv)
		if argv[5]:find("pullRequests", 1, true) then
			return OrionTesting.result(true, [[{"data":{"viewer":{"login":"vocksel","pullRequests":{"nodes":[]}}}}]])
		elseif argv[5]:find("search(", 1, true) then
			return OrionTesting.result(true, [[{"data":{"search":{"nodes":[]}}}]])
		end

		return OrionTesting.result(
			true,
			[[{"data":{"p1":{"pullRequest":{"number":658,"title":"Report release health to PostHog","url":"u",]]
				.. [["state":"MERGED","isDraft":false,"reviewDecision":null,]]
				.. [["reviewRequests":{"totalCount":0},"author":{"login":"vocksel"},]]
				.. [["updatedAt":"2026-10-04T01:00:00Z","additions":120,"deletions":30,]]
				.. [["commits":{"nodes":[{"commit":{"statusCheckRollup":{"state":"SUCCESS"}}}]}}}}}]]
		)
	end)

	assert.strContains(text, "Checked 1 pull requests on GitHub.")
	assert.strContains(text, "ci: active → done")
	local item = loadDoc(dir).nodes[2]
	assert.eq(item.data.status, "done")
	local recorded = (findRef(item, "pull") :: any).details
	assert.eq(recorded and recorded.state, "MERGED")
	assert.eq(recorded and recorded.checks, "SUCCESS")
	assert.eq(recorded and recorded.additions, 120)
	assert.eq(recorded and recorded.mine, true)
end)

-- Answers a refresh with flipbook #658 in the given state, which the harness
-- card tracks.
local function refreshRunner(state: string)
	return function(argv: { string })
		if argv[5]:find("pullRequests", 1, true) then
			return OrionTesting.result(true, [[{"data":{"viewer":{"login":"vocksel","pullRequests":{"nodes":[]}}}}]])
		elseif argv[5]:find("search(", 1, true) then
			return OrionTesting.result(true, [[{"data":{"search":{"nodes":[]}}}]])
		end

		return OrionTesting.result(
			true,
			[[{"data":{"p1":{"pullRequest":{"number":658,"title":"t","url":"u","state":"]]
				.. state
				.. [[","isDraft":false,"author":{"login":"vocksel"},"updatedAt":"2026-10-04T01:00:00Z",]]
				.. [["additions":1,"deletions":1,"reviewRequests":{"totalCount":0}}}}}]]
		)
	end
end

test.case(
	"ingest defers a card whose pull request closed and resumes it when the pull request reopens",
	function(assert)
		local dir, run = OrionTesting.createHarness("ingest-closed")
		assert.strContains(run({ "ingest" }, refreshRunner("CLOSED")), "ci: active → deferred")
		assert.eq(loadDoc(dir).nodes[2].data.deferredByClosedPull, true)
		assert.strContains(run({ "ingest" }, refreshRunner("OPEN")), "ci: deferred → review")
		assert.eq(loadDoc(dir).nodes[2].data.status, "review")
		assert.eq(loadDoc(dir).nodes[2].data.deferredByClosedPull, nil)
	end
)

test.case("sync is gone, since ingest refreshes pull requests", function(assert)
	local _, run = OrionTesting.createHarness("sync-removed")
	assert.throwsWith("Unknown command: sync", function()
		run({ "sync" })
	end)
end)

test.case("ingest --dry-run leaves the data alone", function(assert)
	local dir, run = OrionTesting.createHarness("dry")
	run({ "ingest", "--dry-run" }, function(argv)
		if argv[5]:find("pullRequests", 1, true) then
			return OrionTesting.result(true, [[{"data":{"viewer":{"login":"vocksel","pullRequests":{"nodes":[]}}}}]])
		elseif argv[5]:find("search(", 1, true) then
			return OrionTesting.result(true, [[{"data":{"search":{"nodes":[]}}}]])
		end

		return OrionTesting.result(
			true,
			[[{"data":{"p1":{"pullRequest":{"number":658,"title":"t","url":"u","state":"MERGED","isDraft":false,]]
				.. [["reviewRequests":{"totalCount":0}}}}}]]
		)
	end)

	assert.eq(loadDoc(dir).revision, 0)
end)

test.case("matches reads stored suggestions without a runner", function(assert)
	local dir, run = OrionTesting.createHarness("matches")
	runTransaction(dir, function(doc)
		doc.github = json.object({
			viewer = "vocksel",
			checkedAt = "now",
			unplaced = {
				json.object({
					repo = "flipbook-labs/flipbook",
					number = 670,
					title = "Release health dashboard",
					matches = { json.object({ id = "pub", score = 0.72 }) },
				}),
			},
		})
	end)

	assert.strContains(run({ "source", "matches" }), "flipbook#670")
	assert.strContains(run({ "source", "matches" }), "pub")
	local values = json.asArray(json.deserialize(run({ "source", "matches", "--json" })) :: json.Value)
	assert.eq(values and #values, 1)
end)

test.case("ingest records unplaced authored pulls without adding review request cards", function(assert)
	local dir, run = OrionTesting.createHarness("review")
	local isSearched = false
	local output = run({ "ingest" }, function(argv)
		if argv[5]:find("pullRequests", 1, true) then
			return OrionTesting.result(
				true,
				[[{"data":{"viewer":{"login":"vocksel","pullRequests":{"nodes":[{"number":670,]]
					.. [["title":"Add release health dashboard","url":"u670","state":"OPEN","isDraft":false,]]
					.. [["author":{"login":"vocksel"},"updatedAt":"2026-10-04T18:00:00Z","additions":80,]]
					.. [["deletions":4,"repository":{"name":"flipbook","owner":{"login":"flipbook-labs"}}}]}}}}]]
			)
		elseif argv[5]:find("review-requested", 1, true) then
			isSearched = true
		end

		return OrionTesting.result(true, [[{"data":{"p1":{"pullRequest":null}}}]])
	end)
	assert.eq(isSearched, false)
	assert.eq(output:find("Review requests", 1, true), nil)
	local doc = loadDoc(dir)
	for _, item in doc.nodes do
		assert.neq(item.id, "reviews")
	end
	local top = doc.github
	local unplaced = if top then json.asArray(top.unplaced) else nil
	assert.eq(unplaced and #unplaced, 1)
	assert.strContains(run({ "source", "matches" }), "flipbook#670")
end)

test.case("set puts a cover and background on a group, and needs the cover image in the workspace", function(assert)
	local dir, run = OrionTesting.createHarness("set-group-style")
	assert.throws(function()
		run({ "group", "set", "ws", "--cover", "image-missing.png" })
	end)
	fs.createDirectory(path.join(dir, "assets"), { makeParents = true })
	fs.writeStringToFile(path.join(dir, "assets", "image-logo.png"), "bytes")
	run({ "group", "set", "ws", "--cover", "image-logo.png", "--background", "#1d1b2e" })
	local group = loadDoc(dir).nodes[1]
	assert.eq(group.data.cover, "image-logo.png")
	assert.eq(group.data.background, "#1d1b2e")
	assert.throws(function()
		run({ "card", "set", "pub", "--background", "#1d1b2e" })
	end)
	run({ "group", "set", "ws", "--background", "" })
	assert.eq(loadDoc(dir).nodes[1].data.background, nil)
end)

test.case("set attaches a GitHub issue from a URL and fills in an empty repository", function(assert)
	local dir, run = OrionTesting.createHarness("attach-issue")
	assert.strContains(
		run({ "card", "set", "pub", "--ref", "https://github.com/Roblox/avatar/issues/3" }),
		"Updated pub · Publish v2.6.0"
	)
	local item = loadDoc(dir).nodes[3]
	assert.eq(item.data.repo, "Roblox/avatar")
	assert.eq(item.data.itemKind, "placeholder")
	assert.neq(findRef(item, "issue", "Roblox/avatar#3"), nil)
end)

test.case("set keeps the repository an item already has when a ref names another", function(assert)
	local dir, run = OrionTesting.createHarness("attach-keeps-repo")
	run({ "card", "set", "ci", "--ref", "https://github.com/Roblox/avatar/issues/3" })
	local item = loadDoc(dir).nodes[2]
	assert.eq(item.data.repo, "flipbook-labs/flipbook")
	assert.neq(findRef(item, "issue", "Roblox/avatar#3"), nil)
end)

test.case("add attaches a pull request URL as a pr card", function(assert)
	local dir, run = OrionTesting.createHarness("add-ref")
	assert.strContains(
		run({ "card", "create", "Write", "notes", "--group", "ws", "--ref", "https://github.com/Roblox/avatar/pull/9" }),
		"· Write notes"
	)
	local item = loadDoc(dir).nodes[4]
	assert.eq(item.data.repo, "Roblox/avatar")
	assert.eq(item.data.itemKind, "pr")
	assert.neq(findRef(item, "pull", "Roblox/avatar#9"), nil)
end)

test.case("set attaches Jira issues by source:key through a configured source", function(assert)
	local dir, run = OrionTesting.createHarness("attach-jira")
	run({
		"source",
		"add",
		"jira",
		"--command",
		[[ ["acli","jira","workitem","search"] ]],
		"--browse",
		"https://jira.example.com/browse/",
	})
	run({ "card", "set", "pub", "--ref", "jira:ABC-12" })
	run({ "card", "set", "ci", "--ref", "https://jira.example.com/browse/ABC-13" })
	local nodes = loadDoc(dir).nodes
	local attached = findRef(nodes[3], "issue", "ABC-12")
	assert.eq(attached and attached.url, "https://jira.example.com/browse/ABC-12")
	local retitled = findRef(nodes[2], "issue", "ABC-13")
	assert.eq(retitled and retitled.source, "jira")
	assert.eq(nodes[3].data.repo, nil)
end)

test.case("a ref that cannot be resolved writes nothing", function(assert)
	local dir, run = OrionTesting.createHarness("attach-invalid")
	local before = loadDoc(dir).revision
	assert.throwsWith(
		"no source recognizes https://git.example.org/a/b/pull/1; add its GitHub or Jira source first, or use source:key",
		function()
			run({ "card", "set", "pub", "--ref", "https://git.example.org/a/b/pull/1" })
		end
	)
	assert.throwsWith('no source with id "missing"', function()
		run({ "card", "create", "Write", "notes", "--ref", "missing:ABC-1" })
	end)
	assert.eq(loadDoc(dir).revision, before)
	assert.eq(#loadDoc(dir).nodes, 3)
end)

test.case("group set rejects item-only fields and card set rejects groups", function(assert)
	local dir, run = OrionTesting.createHarness("set-groups")
	assert.throwsWith("Unknown argument: note", function()
		run({ "group", "set", "ws", "--note", "Remember" })
	end)
	assert.throwsWith("Unknown argument: ref", function()
		run({ "group", "set", "ws", "--ref", "https://github.com/Roblox/avatar/issues/3" })
	end)
	assert.throwsWith('"ws" is a group; use orion group set', function()
		run({ "card", "set", "ws", "--status", "done" })
	end)
	assert.throwsWith('"ws" is a group; use orion group set', function()
		run({ "card", "set", "ws", "--ref", "https://github.com/Roblox/avatar/issues/3" })
	end)
	assert.throwsWith('"pub" is an item; use orion card set', function()
		run({ "group", "set", "pub", "--blurb", "Not for items" })
	end)
	assert.eq(loadDoc(dir).nodes[1].data.blurb, nil)
end)

test.case("card create and set take a pull request through ref, not pr", function(assert)
	local dir, run = OrionTesting.createHarness("removed-pr")
	assert.throwsWith("Unknown argument: pr", function()
		run({ "card", "set", "pub", "--repo", "Roblox/avatar", "--pr", "4" })
	end)
	assert.throwsWith("Unknown argument: pr", function()
		run({ "card", "create", "Write", "notes", "--repo", "Roblox/avatar", "--pr", "4" })
	end)
	assert.eq(loadDoc(dir).revision, 0)
	assert.strNotContains(run({ "card", "set", "--help" }), "Deprecated")
	assert.strContains(run({ "card", "create", "--help" }), "--ref")
end)

test.case("ingest attaches a new pull request to the card its branch was recorded on", function(assert)
	local dir, run = OrionTesting.createHarness("attach-branch")
	run({ "card", "set", "pub", "--ref", "branch:flipbook-labs/flipbook@feature/a" })
	local text = run({ "ingest" }, function(argv)
		if argv[5]:find("pullRequests", 1, true) then
			return OrionTesting.result(
				true,
				[[{"data":{"viewer":{"login":"vocksel","pullRequests":{"nodes":[{"number":670,]]
					.. [["title":"Add release health dashboard","url":"u670","state":"OPEN","isDraft":false,]]
					.. [["headRefName":"feature/a","author":{"login":"vocksel"},]]
					.. [["updatedAt":"2026-10-04T18:00:00Z","additions":80,"deletions":4,]]
					.. [["repository":{"name":"flipbook","owner":{"login":"flipbook-labs"}}}]}}}}]]
			)
		elseif argv[5]:find("search(", 1, true) then
			return OrionTesting.result(true, [[{"data":{"search":{"nodes":[]}}}]])
		end

		-- The branch match is fetched in full before it's attached.
		local alias = argv[5]:match(
			'(p%d+): repository%(owner: "flipbook%-labs", name: "flipbook"%) { pullRequest%(number: 670%)'
		)

		if alias then
			return OrionTesting.result(
				true,
				`\{"data":\{"{alias}":\{"pullRequest":\{"number":670,"title":"Add release health dashboard",`
					.. `"url":"u670","state":"OPEN","isDraft":false,"headRefName":"feature/a",`
					.. `"author":\{"login":"vocksel"},"updatedAt":"2026-10-04T18:00:00Z"}}}}`
			)
		end

		return OrionTesting.result(true, [[{"data":{"p1":{"pullRequest":null}}}]])
	end)

	assert.strContains(text, "attached flipbook-labs/flipbook#670 to pub")
	local item = loadDoc(dir).nodes[3]
	assert.eq((findRef(item, "pull") :: any).key, "flipbook-labs/flipbook#670")
	assert.strContains(run({ "source", "matches" }), "No unplaced pull requests.")
end)

test.case("group create wraps items, and the old bare group form is gone", function(assert)
	local dir, run = OrionTesting.createHarness("group-add")
	assert.strContains(run({ "group", "create", "Things", "to", "remove", "--items", "ci" }), "Grouped into")
	assert.strContains(run({ "group", "create", "Ship", "it", "--items", "pub" }), "Grouped into")
	assert.throwsWith("Unknown command: Ship", function()
		run({ "group", "Ship", "--items", "pub" })
	end)
	assert.throwsWith("a group made from --items goes where they are, so it can't take --in", function()
		run({ "group", "create", "Both", "--items", "ci", "--in", "ws" })
	end)
	local labels: { [string]: boolean } = {}

	for _, item in loadDoc(dir).nodes do
		labels[item.data.label :: string] = true
	end

	assert.eq(labels["Things to remove"], true)
	assert.eq(labels["Ship it"], true)
end)

test.case("group remove previews and removes a group with everything inside", function(assert)
	local dir, run = OrionTesting.createHarness("group-remove")
	local outside = capture(run({ "card", "create", "Outside", "--group", "ws" }), "^Added (%S+)")
	run({ "group", "create", "Inner", "--items", outside })
	local before = loadDoc(dir).revision
	local preview = run({ "group", "remove", "ws", "--dry-run" })
	assert.strContains(preview, "Would remove 1 group and 4 things inside")
	assert.strContains(preview, "    pub · Publish v2.6.0")
	assert.eq(loadDoc(dir).revision, before)

	assert.throwsWith('"pub" is an item, not a group', function()
		run({ "group", "remove", "pub" })
	end)

	run({ "group", "remove", "ws" })
	local doc = loadDoc(dir)
	assert.eq(#doc.nodes, 0)
	assert.eq(#doc.links, 0)
end)

test.case("node remove still points groups at group ungroup or group remove", function(assert)
	local _, run = OrionTesting.createHarness("remove-group-hint")
	assert.throwsWith('"ws" is a group; use group ungroup or group remove instead', function()
		run({ "node", "remove", "ws" })
	end)
end)

test.case("ref remove takes a ref off by its key or URL", function(assert)
	local dir, run = OrionTesting.createHarness("ref-remove")
	run({ "card", "set", "ci", "--ref", "https://github.com/Roblox/avatar/issues/3" })
	assert.eq(run({ "ref", "remove", "ci", "FLIPBOOK-LABS/flipbook#658" }), "Updated ci · Report release health")
	local item = loadDoc(dir).nodes[2]
	assert.eq(findRef(item, "pull"), nil)
	assert.eq(item.data.itemKind, "placeholder")

	run({ "ref", "remove", "ci", "https://github.com/Roblox/avatar/issues/3" })
	assert.eq(loadDoc(dir).nodes[2].data.refs, nil)

	assert.throwsWith('"ci" has no ref Roblox/avatar#3', function()
		run({ "ref", "remove", "ci", "Roblox/avatar#3" })
	end)
	assert.throwsWith("groups don't take refs", function()
		run({ "ref", "remove", "ws", "Roblox/avatar#3" })
	end)
end)

test.case("flat command names and --workspace are gone, and help uses the noun form", function(assert)
	local _, run = OrionTesting.createHarness("noun-names")
	assert.throwsWith("Unknown command: list", function()
		run({ "list" })
	end)
	assert.throwsWith("Unknown command: workspace", function()
		run({ "workspace", "list" })
	end)
	assert.throwsWith("Unknown argument: workspace", function()
		run({ "--workspace", "roblox", "card", "list" })
	end)
	assert.throwsWith("choose list, create, set, timeline, done, chain-close, import, snooze, unsnooze", function()
		run({ "card" })
	end)
	assert.strContains(run({ "help", "card", "list" }), "orion card list")
	assert.strContains(run({ "help", "node", "query" }), "Fields: kind")
	assert.strContains(run({ "card", "--help" }), "import")
end)

test.case("node query sorts and pages its matches", function(assert)
	local _, run = OrionTesting.createHarness("query-page")
	local sorted = json.asArray(
		json.deserialize(run({ "node", "query", "--where", [[group = "ws"]], "--sort", "-label", "--json" })) :: json.Value
	)
	local ids: { string } = {}

	for _, value in sorted or {} do
		local item = json.asObject(value)
		table.insert(ids, if item then tostring(item.id) else "")
	end

	assert.eq(table.concat(ids, ","), "ci,pub")

	local page =
		run({ "node", "query", "--where", [[group = "ws"]], "--sort", "label", "--offset", "1", "--limit", "1" })
	assert.strContains(page, "Report release health")
	assert.strContains(page, "Showing 2 of 2 matches.")
	assert.throwsWith("sort: unknown field 'owner'", function()
		run({ "node", "query", "--where", [[kind = "step"]], "--sort", "owner" })
	end)
	assert.throwsWith("offset must be a whole number", function()
		run({ "node", "query", "--where", [[kind = "step"]], "--offset", "soon" })
	end)
end)

test.case("node find matches labels, refs, and notes, label matches first", function(assert)
	local _, run = OrionTesting.createHarness("find-rank")
	run({ "card", "set", "pub", "--note", "Needs the release checklist" })
	local found = json.asObject(json.deserialize(run({ "node", "find", "release", "--json" })) :: json.Value)
	assert.eq(found and found.total, 3)
	local items = if found then json.asArray(found.items) or {} else {}
	local ids: { string } = {}

	for _, value in items do
		local item = json.asObject(value)
		table.insert(ids, if item then tostring(item.id) else "")
	end

	assert.eq(table.concat(ids, ","), "ws,ci,pub")
	assert.strContains(run({ "node", "find", "flipbook-labs/flipbook#658" }), "ci")
	assert.strContains(run({ "node", "find", "release", "--limit", "1" }), "Showing 1 of 3 matches")
	assert.strContains(run({ "node", "find", "publish" }), "pub")
	assert.eq(run({ "node", "find", "nothing like this" }), "Nothing matches.")
	assert.throws(function()
		run({ "node", "find", "release", "--limit", "0" })
	end)
end)

test.case("node find --all-canvases searches every canvas", function(assert)
	local _, run, setWorkspace = OrionTesting.createHarness("find-canvases")
	run({ "canvas", "create", "other" })
	setWorkspace("other")
	run({ "card", "create", "Release", "notes" })
	setWorkspace("")
	assert.strNotContains(run({ "node", "find", "release" }), "other")
	local text = run({ "node", "find", "release", "--all-canvases" })
	assert.strContains(text, "other")
	local found =
		json.asObject(json.deserialize(run({ "node", "find", "release", "--all-canvases", "--json" })) :: json.Value)
	assert.eq(found and found.total, 3)
end)

test.case("selectors name an item by label, ref, or pr and must match exactly one", function(assert)
	local _, run = OrionTesting.createHarness("selectors")
	local function idOf(selector: string): any
		local shown = json.asObject(json.deserialize(run({ "node", "show", selector, "--json" })) :: json.Value)
		return shown and shown.id
	end
	assert.eq(idOf(`label:"Publish v2.6.0"`), "pub")
	assert.eq(idOf("label:'Report release health'"), "ci")
	assert.eq(idOf("ref:flipbook-labs/flipbook#658"), "ci")
	assert.eq(idOf("pr:658"), "ci")
	assert.eq(idOf("pub"), "pub")
	assert.throws(function()
		run({ "node", "show", `label:"Nothing like this"` })
	end)
	assert.throws(function()
		run({ "node", "show", "owner:orion" })
	end)
	run({ "card", "create", "Publish v2.6.0" })
	assert.throws(function()
		run({ "node", "show", `label:"Publish v2.6.0"` })
	end)
end)

test.case("selectors work in writes and report the ids they resolved to", function(assert)
	local dir, run = OrionTesting.createHarness("selector-writes")
	assert.eq(run({ "card", "set", `label:"Publish v2.6.0"`, "--label", "Ship v2.6.0" }), "Updated pub · Ship v2.6.0")
	assert.eq(run({ "card", "done", "ref:flipbook-labs/flipbook#658" }), "Done: ci · Report release health")
	assert.eq(run({ "link", "create", "ci", `label:"Ship v2.6.0"`, "--related" }), "ci and pub are related")
	assert.eq(run({ "node", "move", `label:"Ship v2.6.0"`, "--to", "ws" }), "Moved pub to ws")
	assert.eq(run({ "group", "set", `label:"Release"`, "--label", "Renamed" }), "Updated ws · Renamed")
	assert.eq(loadDoc(dir).nodes[1].data.label, "Renamed")
end)

test.case("--version prints the version and build commit the MCP server reports", function(assert)
	local _, run = OrionTesting.createHarness("version")
	assert.eq(run({ "--version" }), `orion {getVersion()}`)
end)

test.case("every command takes --json", function(assert)
	local missing: { string } = {}

	local function visit(command: describeCommands.CommandDescription)
		if #command.commands == 0 then
			local found = false

			for _, argument in command.arguments do
				found = found or argument.name == "json"
			end

			if not found then
				table.insert(missing, command.name)
			end
		end

		for _, child in command.commands do
			visit(child)
		end
	end

	visit(cli.describe())
	assert.eq(table.concat(missing, ", "), "")
end)

test.case("help --json describes one command", function(assert)
	local _, run = OrionTesting.createHarness("help-json-topic")
	local value = json.asObject(json.deserialize(run({ "help", "card", "create", "--json" })) :: json.Value)
	assert.eq(value and value.name, "orion card create")
	assert.eq(value and value.help, "Add a work item")
end)

-- Sample entries only: the shipped list starts each release empty.
local SAMPLE_ALIASES: { aliasTypes.Alias } = {
	{ kind = "command", from = "card new", to = "card create", added = "2026-10-19", pr = 1 },
	{ kind = "option", command = "card create", from = "folder", to = "group", added = "2026-10-19", pr = 1 },
}

test.case("an old command name runs the new command and notices only on stderr", function(assert)
	local dir = OrionTesting.directory("alias-execute")
	writeDoc(dir, OrionTesting.createDoc({ OrionTesting.group("ws", "Release") }))
	local output: { string } = {}
	local notices: { string } = {}

	local function execute(args: { string })
		table.clear(output)
		cli.execute(args, {
			dataDir = dir,
			aliases = SAMPLE_ALIASES,
			write = function(line)
				table.insert(output, line)
			end,
			warn = function(line)
				table.insert(notices, line)
			end,
		})
	end

	execute({ "card", "new", "Old", "name", "--folder", "ws", "--json" })
	local added = json.asObject(json.deserialize(table.concat(output, "\n")) :: json.Value)
	local item = added and json.asObject(added.item)
	assert.eq(item and item.label, "Old name")
	assert.eq(item and item.group, "ws")
	assert.eq(#notices, 2)
	assert.strContains(notices[1], "orion card new is now orion card create")
	assert.strContains(notices[2], "--folder on orion card create is now --group")

	execute({ "help", "--all" })
	assert.strNotContains(table.concat(output, "\n"), "card new")
	assert.strNotContains(table.concat(output, "\n"), "--folder")
	execute({ "help", "card", "new" })
	assert.strContains(table.concat(output, "\n"), "orion card create")
end)

test.case("the renamed verbs still run under their old names", function(assert)
	local dir = OrionTesting.directory("alias-verbs")
	writeDoc(
		dir,
		OrionTesting.createDoc({ OrionTesting.group("ws", "Release"), OrionTesting.task("ci", "Fix CI", "todo") })
	)
	local output: { string } = {}
	local notices: { string } = {}

	local function execute(args: { string })
		cli.execute(args, {
			dataDir = dir,
			write = function(line)
				table.insert(output, line)
			end,
			warn = function(line)
				table.insert(notices, line)
			end,
		})
	end

	execute({ "card", "add", "Ship", "--group", "ws" })
	execute({ "note", "add", "Waiting", "on", "review" })
	execute({ "group", "add", "Milestone", "--items", "ci" })

	assert.strContains(table.concat(output, "\n"), "Grouped into")
	assert.strContains(notices[1], "orion card add is now orion card create")
	assert.strContains(notices[2], "orion note add is now orion note create")
	assert.strContains(notices[3], "orion group add is now orion group create")
end)

-- The JSON error a failed command prints under --json.
local function getFailure(run: (args: { string }, ...any) -> string, args: { string }): json.Object
	local succeeded, failure = pcall(run, args)
	assert(not succeeded, `orion {table.concat(args, " ")} succeeded`)

	local printed = json.asObject(json.deserialize(serializeFailure(failure)))
	return assert(printed and json.asObject(printed.error))
end

test.case("failures a script can act on carry a code in their JSON error", function(assert)
	local _, run = OrionTesting.createHarness("failure-codes")
	run({ "card", "create", "Publish v2.6.0" })

	local stale = getFailure(run, { "card", "done", "pub", "--if-revision", "0", "--json" })
	assert.eq(stale.code, "revision-conflict")
	assert.eq(stale.message, "revision changed: expected 0, current 1")

	local missing = getFailure(run, { "node", "show", "missing", "--json" })
	assert.eq(missing.code, "missing-item")
	assert.eq(missing.message, 'no item or group with id "missing"')

	local unmatched = getFailure(run, { "node", "show", `label:"Nothing like this"`, "--json" })
	assert.eq(unmatched.code, "missing-item")

	local ambiguous = getFailure(run, { "card", "set", `label:"Publish v2.6.0"`, "--status", "done", "--json" })
	assert.eq(ambiguous.code, "ambiguous-selector")
	assert.strContains(ambiguous.message :: string, "matches 2 items")

	local other = getFailure(run, { "card", "done", "pub", "--if-revision", "soon", "--json" })
	assert.eq(other.code, nil)
	assert.eq(other.message, "--if-revision must be a nonnegative integer")
end)

test.case("a command reports its name and the flag names it was given, never values", function(assert)
	local dir = OrionTesting.directory("command-telemetry")
	local reported: { { command: string, flags: string } } = {}
	local function run(argv: { string })
		cli.execute(argv, {
			dataDir = dir,
			write = function(_line: string) end,
			onCommand = function(command: string, flags: string)
				table.insert(reported, { command = command, flags = flags })
			end,
		})
	end

	run({ "card", "create", "--note", "--json", "Secret label", "--json" })
	run({ "--canvas", "default", "node", "query", "--where", 'label ~ "Secret"' })

	assert.eq(reported[1].command, "card create")
	assert.eq(reported[1].flags, "--json,--note")
	assert.eq(reported[2].command, "node query")
	assert.eq(reported[2].flags, "--canvas,--where")
end)
