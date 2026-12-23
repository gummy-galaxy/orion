local adapterTypes = require("@root/types")
local findTranscript = require("@root/claude/findTranscript")
local getClaudeDir = require("@root/claude/getClaudeDir")
local orionCommon = require("@workspace/orion-common/src")
local parseTranscript = require("@root/claude/parseTranscript")
local readTail = require("@root/claude/readTail")

type Turn = adapterTypes.Turn
type Source = orionCommon.Source
type CommandRunner = orionCommon.CommandRunner

local TAIL_BYTES = 512 * 1024

-- A session's last turns, prose only. Nil when no transcript has that id.
local function readTurnsAsync(source: Source, _run: CommandRunner, sessionId: string, limit: number): { Turn }?
	local filePath = findTranscript(getClaudeDir(source), sessionId)

	if not filePath then
		return nil
	end

	local turns = parseTranscript(readTail(filePath, TAIL_BYTES)).turns
	local first = math.max(1, #turns - limit + 1)

	return table.move(turns, first, #turns, 1, {})
end

return readTurnsAsync
