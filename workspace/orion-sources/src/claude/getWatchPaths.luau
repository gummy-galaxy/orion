local OrionCommon = require("@workspace/orion-common/src")
local getClaudeDir = require("@root/claude/getClaudeDir")

type Source = OrionCommon.Source

-- Each running Claude Code process rewrites its record in `sessions/` when it
-- turns busy or idle, so that folder changes whenever a session's state does.
local function getWatchPaths(source: Source): { string }
	return { `{getClaudeDir(source)}/sessions` }
end

return getWatchPaths
