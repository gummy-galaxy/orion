local json = require("@std/json")

local findPlacement = require("@root/placement/findPlacement")
local getGroup = require("@root/groups/getGroup")
local orionCommon = require("@workspace/orion-common/src")

local createId = orionCommon.createId
local geometry = orionCommon.geometry

type Doc = orionCommon.Doc
type Item = orionCommon.Item

local function addImage(doc: Doc, label: string, extension: string, canvas: string, group: string?): Item
	assert(label ~= "", "an image needs a label")

	if group then
		getGroup(doc, group)
	end

	local id = createId()
	local item: Item = {
		id = id,
		type = "image",
		position = { x = 0, y = 0 },
		parentId = group,
		width = geometry.IMAGE_SIZE.width,
		height = geometry.IMAGE_SIZE.height,
		data = json.object({ kind = "image", label = label, asset = `{id}.{extension}`, canvas = canvas }),
	}
	item.position = findPlacement(doc, item)
	table.insert(doc.nodes, item)
	return item
end

return addImage
