local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local getItem = orionCanvas.getItem
local isGroup = orionCanvas.isGroup

type Doc = orionCommon.Doc

-- Card commands take items and group commands take groups. Each names the other
-- when it gets the wrong one.
local function requireItem(doc: Doc, id: string)
	assert(not isGroup(getItem(doc, id)), `"{id}" is a group; use orion group set`)
end

return requireItem
