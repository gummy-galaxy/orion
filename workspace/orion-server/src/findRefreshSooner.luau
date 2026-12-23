local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local findInView = orionCanvas.findInView

type Doc = orionCommon.Doc
type Focus = orionCommon.Focus

--[[
	The ids of the cards the background refresh keeps on its faster cadence. For
	now they're the cards in view; watched cards (#232) join this same set
	rather than adding a cadence of their own.
]]
local function findRefreshSooner(doc: Doc, focus: Focus?): { [string]: boolean }
	return findInView(doc, focus)
end

return findRefreshSooner
