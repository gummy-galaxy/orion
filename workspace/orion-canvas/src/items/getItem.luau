local OrionCommon = require("@workspace/orion-common/src")
local findItem = require("@root/items/findItem")

local raiseFailure = OrionCommon.raiseFailure

type Doc = OrionCommon.Doc
type Item = OrionCommon.Item

local function getItem(doc: Doc, id: string): Item
	local item = findItem(doc, id)

	if not item then
		raiseFailure("missing-item", `no item or group with id "{id}"`)
	end

	return item :: Item
end

return getItem
