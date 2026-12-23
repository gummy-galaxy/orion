local OrionCanvas = require("@workspace/orion-canvas/src")
local githubTypes = require("@root/github/types")

local getGithubKey = OrionCanvas.getGithubKey

type Ref = githubTypes.Ref

local function getKey(ref: Ref): string
	return getGithubKey(ref.owner, ref.name, `#{ref.number}`, ref.host):lower()
end

return getKey
