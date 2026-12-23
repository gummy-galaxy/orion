local fs = require("@std/fs")
local test = require("@std/test")

local OrionCommon = require("@workspace/orion-common/src")
local OrionTesting = require("@workspace/orion-testing/src")
local readTurnsAsync = require("@root/claude/readTurnsAsync")

type Source = OrionCommon.Source

test.case("a session's last turns read from its transcript, and an unknown id reads nothing", function(assert)
	local dir = OrionTesting.directory("claude-turns")
	local id = OrionTesting.writeClaudeFixture(dir, { branch = "agent/fix", stop = "end_turn" })
	local source: Source = { id = "claude", kind = "claude", dir = dir }
	local run = function()
		return OrionTesting.result(false, "")
	end
	local turns = readTurnsAsync(source, run, id, 1)

	assert.eq(turns and #turns, 1)
	assert.eq(turns and turns[1].text, "On it.")
	assert.eq(#(readTurnsAsync(source, run, id, 10) or {}), 2)
	assert.eq(readTurnsAsync(source, run, "0000", 10), nil)
	assert.eq(readTurnsAsync(source, run, "../escape", 10), nil)
	fs.removeDirectory(dir, { recursive = true })
end)
