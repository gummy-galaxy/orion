local githubTypes = require("@root/github/types")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local findRef = orionCanvas.findRef
local getGithubKey = orionCanvas.getGithubKey
local isNote = orionCanvas.isNote

type PullState = githubTypes.PullState
type Doc = orionCommon.Doc
type Item = orionCommon.Item

-- Cards whose branch ref names the pull request's head branch in its
-- repository. A card that already tracks a pull request, is done, or is a note
-- doesn't take another one.
local function findBranchCards(doc: Doc, pull: PullState): { Item }
	local cards: { Item } = {}

	if pull.headRefName == "" then
		return cards
	end

	local key = getGithubKey(pull.owner, pull.name, `@{pull.headRefName}`, pull.host)

	for _, item in doc.nodes do
		if
			item.type == "task"
			and not isNote(item)
			and item.data.status ~= "done"
			and findRef(item, "branch", key)
			and not findRef(item, "pull")
		then
			table.insert(cards, item)
		end
	end

	return cards
end

return findBranchCards
