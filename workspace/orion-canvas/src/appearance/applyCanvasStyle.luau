local checkBackground = require("@root/appearance/checkBackground")
local checkHeader = require("@root/appearance/checkHeader")
local checkStyleAssets = require("@root/appearance/checkStyleAssets")
local orionCommon = require("@workspace/orion-common/src")

local isAssetId = orionCommon.isAssetId

type Doc = orionCommon.Doc

export type CanvasStyleChange = {
	cover: string?,
	background: string?,
	header: string?,
}

-- Sets the canvas's cover, background, and header. A nil value leaves that
-- setting alone, and an empty string clears it.
return function(doc: Doc, dir: string, change: CanvasStyleChange)
	if change.cover and change.cover ~= "" then
		assert(isAssetId(change.cover), "cover must be an image asset id, such as the asset from orion media add")
	end

	if change.background and change.background ~= "" then
		checkBackground(change.background)
	end

	if change.header and change.header ~= "" then
		checkHeader(change.header)
	end

	checkStyleAssets(dir, change.cover)
	checkStyleAssets(dir, change.background)

	if change.cover then
		doc.settings.cover = if change.cover == "" then nil else change.cover
	end

	if change.background then
		doc.settings.background = if change.background == "" then nil else change.background
	end

	if change.header then
		doc.settings.header = if change.header == "" then nil else change.header
	end
end
