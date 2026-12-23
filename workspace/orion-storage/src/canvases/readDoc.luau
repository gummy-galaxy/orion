local decodeDocObject = require("@root/files/decodeDocObject")
local orionCommon = require("@workspace/orion-common/src")
local readCanvasFiles = require("@root/files/readCanvasFiles")

type Doc = orionCommon.Doc

-- Nil when the canvas has no files yet.
local function readDoc(dir: string): Doc?
	local snapshot = readCanvasFiles(dir)
	return if snapshot then decodeDocObject(snapshot.document) else nil
end

return readDoc
