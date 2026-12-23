local getAdapter = require("@root/getAdapter")
local orionCommon = require("@workspace/orion-common/src")

type Source = orionCommon.Source

local ID = "^[a-z][a-z0-9%-]*$"

-- Returns the source and the command this machine runs for it, when its kind
-- runs one.
local function createSource(kind: string, options: { [string]: { string } }): (Source, { string }?)
	local source, command = getAdapter(kind).createSource(options)
	assert(source.id:match(ID), "source id must use lowercase letters, digits, and hyphens")
	assert(source.id ~= "branch", `source id "branch" is reserved for --ref branch:owner/name@branch`)
	return source, command
end

return createSource
