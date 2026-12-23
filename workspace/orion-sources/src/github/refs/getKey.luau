local githubTypes = require("@root/github/types")
local orionCanvas = require("@workspace/orion-canvas/src")

local getGithubKey = orionCanvas.getGithubKey

type Ref = githubTypes.Ref

local function getKey(ref: Ref): string
	return getGithubKey(ref.owner, ref.name, `#{ref.number}`, ref.host):lower()
end

return getKey
