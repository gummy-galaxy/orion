local path = require("@std/path")

local OrionCommon = require("@workspace/orion-common/src")
local checkOptions = require("@root/checkOptions")
local getOne = require("@root/getOne")

type Source = OrionCommon.Source

-- Claude Code runs no program of its own choosing, so it never has a command.
local function createSource(options: { [string]: { string } }): (Source, { string }?)
	checkOptions("claude", options, { dir = true })
	local dir = getOne(options, "dir")
	assert(not dir or path.isAbsolute(dir), "--dir needs an absolute path")

	return { id = getOne(options, "id") or "claude", kind = "claude", dir = dir }, nil
end

return createSource
