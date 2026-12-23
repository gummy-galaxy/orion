local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local collectAsync = require("@root/hop/collectAsync")

type Source = OrionCommon.Source

local NOW = "2026-10-04T00:00:00Z"

test.case("hop adapter merges worktree and session activity without writing cards", function(assert)
	local doc = OrionTesting.createDoc({})
	local source: Source = { id = "hop", kind = "hop" }
	local records = collectAsync(source, function(argv)
		if argv[2] == "list" then
			return OrionTesting.result(
				true,
				'{"worktrees":[{"branch":"feature/ABC-1","onDefaultBranch":false,"lastActivity":1791072000,'
					.. '"repository":{"name":"owner/repo"}}]}'
			)
		end

		return OrionTesting.result(
			true,
			'[{"title":"Inspect","repository":"owner/repo","branch":"feature/ABC-1","updatedAt":1791072000}]'
		)
	end, { now = NOW, since = "2026-09-20", doc = doc, commands = {} })
	assert.eq(#records, 1)
	assert.eq(records[1].ref.key, "owner/repo@feature/ABC-1")
	local details = records[1].ref.details
	assert.eq(details and details.sessions, { "Inspect" })
	assert.eq(records[1].createStatus, "active")
	assert.eq(records[1].isUpdateOnly, false)
	assert.eq(#doc.nodes, 0)
end)
