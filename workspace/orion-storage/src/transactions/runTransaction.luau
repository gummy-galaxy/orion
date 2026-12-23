local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local createEmptyDoc = require("@root/canvases/createEmptyDoc")
local decodeDocObject = require("@root/files/decodeDocObject")
local encodeDocObject = require("@root/files/encodeDocObject")
local readCanvasFiles = require("@root/files/readCanvasFiles")
local recoverCanvasWrite = require("@root/transactions/recoverCanvasWrite")
local runWithLock = require("@root/transactions/runWithLock")
local writeCanvasFiles = require("@root/files/writeCanvasFiles")

local getRecordedStatuses = OrionCanvas.getRecordedStatuses
local markCelebrations = OrionCanvas.markCelebrations

type Doc = OrionCommon.Doc

-- Reads the latest data under the lock, applies `mutate`, and writes the next
-- revision.
local function runTransaction(dir: string, mutate: (Doc) -> ()): Doc
	return runWithLock(dir, function(): Doc
		recoverCanvasWrite(dir)
		local snapshot = readCanvasFiles(dir, true)
		local doc = if snapshot then decodeDocObject(snapshot.document) else createEmptyDoc()
		local previous = getRecordedStatuses(doc)
		mutate(doc)
		markCelebrations(doc, previous)
		doc.revision += 1
		writeCanvasFiles(dir, encodeDocObject(doc), snapshot)

		return doc
	end)
end

return runTransaction
