local json = require("@std/json")
local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local computeAsync = require("@root/suggestions/computeAsync")
local linkItems = require("@root/links/linkItems")

local function runUnexpected(_argv: { string }, _stdin: string?): OrionCommon.CommandResult
	error("unexpected command call")
end

local function getSuggestions(
	doc: OrionCommon.Doc,
	command: { string }?,
	runner: OrionCommon.CommandRunner?,
	scope: string?
)
	return computeAsync(doc, scope or "unsorted", command, runner or runUnexpected, "2026-10-04T00:00:00Z")
end

local function getPair(extraA: json.Object?, extraB: json.Object?)
	return OrionTesting.createDoc({
		OrionTesting.task("a", "First work", "todo", nil, extraA),
		OrionTesting.task("b", "Second work", "todo", nil, extraB),
	})
end

test.case("heuristics join linked cards", function(assert)
	local doc = getPair()
	linkItems(doc, "a", "b", "related")
	local result = getSuggestions(doc)
	assert.eq(#result.groups, 1)
	assert.eq(result.groups[1].reason, "Linked work")
end)

test.case("heuristics join a shared Jira epic", function(assert)
	local doc = getPair(
		json.object({
			refs = {
				json.object({
					source = "jira",
					kind = "issue",
					key = "ITEM-1",
					details = json.object({ epicKey = "ABC-1", epicSummary = "Avatar loading" }),
				}),
			},
		}),
		json.object({
			refs = {
				json.object({
					source = "jira",
					kind = "issue",
					key = "ITEM-2",
					details = json.object({ epicKey = "ABC-1" }),
				}),
			},
		})
	)
	local result = getSuggestions(doc)
	assert.eq(result.groups[1].title, "Avatar loading")
	assert.eq(result.groups[1].reason, "Shared epic ABC-1")
end)

test.case("heuristics join the same repository branch", function(assert)
	local doc = getPair(
		json.object({
			repo = "vocksel/app",
			refs = { { source = "hop", kind = "branch", key = "vocksel/app@agent/avatar" } },
		}),
		json.object({
			repo = "vocksel/app",
			refs = { { source = "hop", kind = "branch", key = "vocksel/app@agent/avatar" } },
		})
	)
	table.insert(
		doc.nodes,
		OrionTesting.task(
			"c",
			"Other work",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "github.example.com/vocksel/app@agent/avatar" } },
			})
		)
	)
	local result = getSuggestions(doc)
	assert.eq(#result.groups, 1)
	assert.eq(table.concat(result.groups[1].members, ","), "a,b")
	assert.eq(result.groups[1].reason, "Shared branch agent/avatar")
end)

test.case("heuristics join issue references in titles and branches", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task(
			"a",
			"Issue #123",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "github", kind = "issue", key = "vocksel/app#123" } },
			})
		),
		OrionTesting.task(
			"b",
			"Build view",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@fix-#123" } },
			})
		),
		OrionTesting.task("c", "ABC-9 migration", "todo"),
		OrionTesting.task(
			"d",
			"Migrate data",
			"todo",
			nil,
			json.object({
				repo = "vocksel/other",
				refs = { { source = "hop", kind = "branch", key = "vocksel/other@work/ABC-9" } },
			})
		),
	})
	local result = getSuggestions(doc)
	assert.eq(#result.groups, 2)
	assert.eq(result.groups[1].reason, "Shared Jira or issue reference")
	assert.eq(result.groups[2].reason, "Shared Jira or issue reference")
end)

test.case("title overlap joins only a matching repository without epic conflict", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task("a", "Improve avatar loading", "todo", nil, json.object({ repo = "vocksel/app" })),
		OrionTesting.task("b", "Fix avatar loading", "todo", nil, json.object({ repo = "vocksel/app" })),
		OrionTesting.task("c", "Fix avatar loading", "todo", nil, json.object({ repo = "vocksel/other" })),
	})
	local result = getSuggestions(doc)
	assert.eq(#result.groups, 1)
	assert.eq(table.concat(result.groups[1].members, ","), "a,b")
	assert.eq(result.groups[1].reason, "Strong title overlap")

	local conflicting = OrionTesting.createDoc({
		OrionTesting.task(
			"a",
			"Improve avatar loading",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = {
					json.object({
						source = "jira",
						kind = "issue",
						key = "ITEM-3",
						details = json.object({ epicKey = "ABC-1" }),
					}),
				},
			})
		),
		OrionTesting.task(
			"b",
			"Fix avatar loading",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = {
					json.object({
						source = "jira",
						kind = "issue",
						key = "ITEM-4",
						details = json.object({ epicKey = "ABC-2" }),
					}),
				},
			})
		),
	})
	assert.eq(#getSuggestions(conflicting).groups, 0)
end)

test.case("default scope includes unsorted and top-level cards, ignoring notes", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.group("unsorted", "Unsorted"),
		OrionTesting.group("placed", "Placed"),
		OrionTesting.task("a", "Alpha loading", "todo", "unsorted", json.object({ repo = "vocksel/app" })),
		OrionTesting.task("b", "Alpha loading", "todo", nil, json.object({ repo = "vocksel/app" })),
		OrionTesting.task("c", "Alpha loading", "todo", "placed", json.object({ repo = "vocksel/app" })),
		OrionTesting.task(
			"note",
			"Alpha loading",
			"todo",
			nil,
			json.object({ itemKind = "note", repo = "vocksel/app" })
		),
	})
	assert.eq(table.concat(getSuggestions(doc).groups[1].members, ","), "a,b")
	assert.eq(table.concat(getSuggestions(doc, nil, nil, "all").groups[1].members, ","), "a,b,c")
end)

test.case("command reply drops unknown and duplicate ids while retaining ignored heuristics", function(assert)
	local doc = OrionTesting.createDoc({
		OrionTesting.task(
			"a",
			"Avatar one",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@avatar" } },
			})
		),
		OrionTesting.task(
			"b",
			"Avatar two",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@avatar" } },
			})
		),
		OrionTesting.task(
			"c",
			"Color one",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@color" } },
			})
		),
		OrionTesting.task(
			"d",
			"Color two",
			"todo",
			nil,
			json.object({
				repo = "vocksel/app",
				refs = { { source = "hop", kind = "branch", key = "vocksel/app@color" } },
			})
		),
	})
	local prompt = ""
	local result, didFallback = getSuggestions(doc, { "grouper", "--json" }, function(argv, stdin)
		assert.eq(table.concat(argv, " "), "grouper --json")
		prompt = stdin
		return OrionTesting.result(
			true,
			[[{"result":"{\"groups\":[{\"title\":\"Avatar work\",\"members\":[\"a\",\"missing\",\"a\",\"b\"]},]]
				.. [[{\"title\":\"Too small\",\"members\":[\"b\",\"c\"]}]}"}]]
		)
	end)

	assert.eq(didFallback, false)
	assert.strContains(prompt, "heuristicComponents")
	assert.eq(#result.groups, 2)
	assert.eq(result.groups[1].source, "agent")
	assert.eq(table.concat(result.groups[1].members, ","), "a,b")
	assert.eq(result.groups[2].source, "heuristic")
	assert.eq(table.concat(result.groups[2].members, ","), "c,d")
end)

test.case("garbage command reply keeps heuristic suggestions", function(assert)
	local doc = getPair(
		json.object({ repo = "vocksel/app", refs = { { source = "hop", kind = "branch", key = "vocksel/app@same" } } }),
		json.object({ repo = "vocksel/app", refs = { { source = "hop", kind = "branch", key = "vocksel/app@same" } } })
	)
	local result, didFallback = getSuggestions(doc, { "grouper" }, function(argv, stdin)
		assert.eq(argv[1], "grouper")
		assert.strContains(stdin or "", "cards")
		return OrionTesting.result(true, "not JSON")
	end)

	assert.eq(didFallback, true)
	assert.eq(result.groups[1].source, "heuristic")
end)
