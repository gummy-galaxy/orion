local getGap = require("@root/placement/getGap")
local orionCommon = require("@workspace/orion-common/src")
local overlapsSibling = require("@root/placement/overlapsSibling")

type Doc = orionCommon.Doc
type Position = orionCommon.Position

-- The first spot at or below a preferred one that no sibling covers, for a box
-- of the given size, stepping down one row at a time. Ids in `skip` don't count
-- as siblings.
local function freeSpotBelow(
	doc: Doc,
	parentId: string?,
	preferred: Position,
	width: number,
	height: number,
	skip: { [string]: boolean }?
): Position
	local position = { x = preferred.x, y = preferred.y }

	while overlapsSibling(doc, parentId, position, width, height, skip) do
		position.y += height + getGap(parentId).y
	end

	return position
end

return freeSpotBelow
