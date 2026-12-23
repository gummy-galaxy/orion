local encodeDocObject = require("@root/files/encodeDocObject")
local orionCommon = require("@workspace/orion-common/src")
local readCanvasFiles = require("@root/files/readCanvasFiles")
local recoverCanvasWrite = require("@root/transactions/recoverCanvasWrite")
local runWithLock = require("@root/transactions/runWithLock")
local writeCanvasFiles = require("@root/files/writeCanvasFiles")

type Doc = orionCommon.Doc

-- Writes a whole document as it is, without bumping its revision. Used to seed
-- data and in tests. Files that can't be read are replaced without a backup.
local function writeDoc(dir: string, doc: Doc)
	runWithLock(dir, function(): nil
		recoverCanvasWrite(dir)
		local succeeded, previous = pcall(readCanvasFiles, dir, true)
		writeCanvasFiles(dir, encodeDocObject(doc), if succeeded then previous else nil)
		return nil
	end)
end

return writeDoc
