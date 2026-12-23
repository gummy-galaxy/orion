local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local getGithubId = require("@root/github/refs/getGithubId")
local getRecorded = require("@root/github/pulls/getRecorded")
local githubTypes = require("@root/github/types")

local findRef = OrionCanvas.findRef
local getGithubKey = OrionCanvas.getGithubKey
local setPullFacts = OrionCanvas.setPullFacts
local setRef = OrionCanvas.setRef

type PullState = githubTypes.PullState
type Item = OrionCommon.Item

local function setPullRef(item: Item, pull: PullState, source: string, viewer: string, checkedAt: string)
	local details = getRecorded(pull, viewer, checkedAt)
	local existing = findRef(item, "pull", getGithubKey(pull.owner, pull.name, `#{pull.number}`, pull.host))
	details.branch = pull.branch or (if existing and existing.details then existing.details.branch else nil)

	local recorded = setRef(item, {
		source = if existing then existing.source else source,
		kind = "pull",
		key = getGithubKey(pull.owner, pull.name, `#{pull.number}`, pull.host),
		id = if pull.repoId then getGithubId(pull.repoId, `#{pull.number}`, pull.host) else nil,
		url = pull.url,
		status = if pull.state == "OPEN" and pull.draft then "draft" else pull.state:lower(),
		isDone = pull.state == "MERGED",
		updatedAt = pull.updatedAt,
		details = details,
	})

	setPullFacts(recorded, details)
end

return setPullRef
