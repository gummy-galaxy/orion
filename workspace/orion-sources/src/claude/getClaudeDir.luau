local process = require("@std/process")

local OrionCommon = require("@workspace/orion-common/src")

type Source = OrionCommon.Source

-- Claude Code's data folder for a source: its --dir, then CLAUDE_CONFIG_DIR,
-- then ~/.claude.
local function getClaudeDir(source: Source): string
	return source.dir or process.env.CLAUDE_CONFIG_DIR or `{process.homedir()}/.claude`
end

return getClaudeDir
