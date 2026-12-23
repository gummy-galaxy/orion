local test = require("@std/test")

local OrionTesting = require("@workspace/orion-testing/src")
local match = require("@root/query/match")

test.case(
	"candidates rank words and repository agreement, excluding notes, linked cards, and done work",
	function(assert)
		local doc = OrionTesting.createDoc({
			OrionTesting.task(
				"best",
				"Release dashboard",
				"todo",
				nil,
				{ repo = "flipbook-labs/flipbook", note = "health" }
			),
			OrionTesting.task("generic", "Release health", "active"),
			OrionTesting.task("other", "Release health dashboard", "todo", nil, { repo = "storyteller" }),
			OrionTesting.task("linked", "Release health dashboard", "todo", nil, {
				repo = "flipbook-labs/flipbook",
				refs = { { source = "github", kind = "pull", key = "flipbook-labs/flipbook#1" } },
			}),
			OrionTesting.task("done", "Release health dashboard", "done", nil, { repo = "flipbook-labs/flipbook" }),
			OrionTesting.task("note", "Release health dashboard", "todo", nil, { itemKind = "note" }),
		})
		local candidates = match.candidates(doc, "Add release health dashboard", "flipbook-labs", "flipbook")
		assert.eq(#candidates, 3)
		assert.eq(candidates[1].id, "best")
		assert.eq(candidates[1].score, 1)
		assert.eq(candidates[2].id, "other")
		assert.eq(candidates[3].id, "generic")
	end
)
