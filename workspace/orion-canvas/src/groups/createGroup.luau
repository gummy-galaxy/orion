local json = require("@std/json")

local findPlacement = require("@root/placement/findPlacement")
local getGroup = require("@root/groups/getGroup")
local orionCommon = require("@workspace/orion-common/src")

local createId = orionCommon.createId
local geometry = orionCommon.geometry

type Doc = orionCommon.Doc
type Item = orionCommon.Item

-- Makes an empty group, inside `parentId` when given. Its size is one card's
-- worth, so layout checks leave room for it.
local function createGroup(doc: Doc, label: string, parentId: string?): Item
	assert(label ~= "", "a group needs a name")

	if parentId then
		getGroup(doc, parentId)
	end

	local group: Item = {
		id = createId(),
		type = "cluster",
		position = { x = 0, y = 0 },
		parentId = parentId,
		width = geometry.TASK_WIDTH + geometry.GROUP_PADDING * 2,
		height = geometry.TASK_HEIGHT + geometry.GROUP_HEADER_HEIGHT + geometry.GROUP_PADDING,
		data = json.object({ kind = "cluster", label = label }),
	}
	group.position = findPlacement(doc, group)
	table.insert(doc.nodes, group)
	return group
end

return createGroup
