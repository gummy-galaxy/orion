local test = require("@std/test")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionTesting = require("@workspace/orion-testing/src")
local githubTypes = require("@root/github/types")
local setPullRef = require("@root/github/pulls/setPullRef")

local findRef = OrionCanvas.findRef

type PullState = githubTypes.PullState

test.case("setPullRef records source status and branch details", function(assert)
	local item = OrionTesting.task("a", "A", "todo")
	local pull: PullState = {
		owner = "Vocksel",
		name = "Orion",
		number = 12,
		state = "OPEN",
		baseRefName = "main",
		headRefName = "feature/A",
		draft = true,
		reviewRequests = 0,
		requestedReviewers = {},
		title = "Work",
		url = "https://github.com/Vocksel/Orion/pull/12",
		author = "vocksel",
		updatedAt = "now",
		additions = 1,
		deletions = 2,
		branch = "feature/A",
	}
	setPullRef(item, pull, "gh-vocksel", "vocksel", "now")
	local ref = findRef(item, "pull")
	assert.eq(ref and ref.key, "Vocksel/Orion#12")
	assert.eq(ref and ref.source, "gh-vocksel")
	assert.eq(ref and ref.status, "draft")
	assert.eq(ref and ref.isDone, false)
	assert.eq(ref and ref.details and ref.details.branch, "feature/A")
	setPullRef(item, pull, "github", "vocksel", "later")
	assert.eq((findRef(item, "pull") :: any).source, "gh-vocksel")
end)

test.case("setPullRef gives an existing ref its repository's id", function(assert)
	local item = OrionTesting.task("a", "A", "todo")
	local pull = OrionTesting.pull("OPEN")
	setPullRef(item, pull, "github", "vocksel", "now")
	local ref = findRef(item, "pull")
	assert.eq(ref and ref.id, nil)

	pull.repoId = "R_1"
	setPullRef(item, pull, "github", "vocksel", "later")
	ref = findRef(item, "pull")
	assert.eq(ref and ref.id, "R_1#1")
	assert.eq(ref and ref.key, "flipbook-labs/flipbook#1")
	assert.eq(#(item.data.refs :: any), 1)
end)
