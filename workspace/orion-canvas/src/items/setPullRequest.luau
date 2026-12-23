local attachRef = require("@root/refs/attachRef")
local findRef = require("@root/refs/findRef")
local getItem = require("@root/items/getItem")
local isGroup = require("@root/groups/isGroup")
local orionCommon = require("@workspace/orion-common/src")
local refreshItemKind = require("@root/items/refreshItemKind")
local removeRef = require("@root/refs/removeRef")
local resolveRef = require("@root/refs/resolveRef")

local getStringField = orionCommon.getStringField

type Doc = orionCommon.Doc

-- Points a card at a pull request in its repository, resolved through the
-- GitHub adapter, or takes its pull request off when `number` is nil. A pull
-- request the card already carries keeps the facts its source filled in.
local function setPullRequest(doc: Doc, id: string, number: number?)
	local item = getItem(doc, id)
	assert(not isGroup(item), "groups don't take refs; attach it to an item")

	if number == nil then
		removeRef(item, "pull")
		refreshItemKind(item)
		return
	end

	assert(number >= 1 and number == math.floor(number), "pr must be a pull request number")

	local repo = getStringField(item.data.repo)
	assert(repo, `"{id}" needs a repo before it takes a pull request`)

	local resolved = resolveRef(`https://github.com/{repo}/pull/{number}`, doc.settings.sources)

	if findRef(item, "pull", resolved.ref.key) == nil then
		removeRef(item, "pull")
		attachRef(doc, id, resolved)
	end
end

return setPullRequest
