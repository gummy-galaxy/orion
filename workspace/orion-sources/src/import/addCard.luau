local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local adapterTypes = require("@root/types")

local addItem = OrionCanvas.addItem
local attachRef = OrionCanvas.attachRef

type Record = adapterTypes.Record
type Doc = OrionCommon.Doc
type Item = OrionCommon.Item

-- Adds a card for a looked-up record, shaped the way ingest shapes the same
-- record.
local function addCard(doc: Doc, record: Record, groupId: string?): Item
	local item = addItem(doc, record.label, {
		group = groupId,
		repo = record.repo,
		status = record.status or record.createStatus or "todo",
		who = record.who or record.createWho,
	})
	attachRef(doc, item.id, { ref = record.ref, repo = record.repo })
	return item
end

return addCard
