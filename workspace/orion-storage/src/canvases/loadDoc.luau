local createEmptyDoc = require("@root/canvases/createEmptyDoc")
local orionCommon = require("@workspace/orion-common/src")
local readDoc = require("@root/canvases/readDoc")

type Doc = orionCommon.Doc

-- A workspace without a data file reads as empty; the first change writes it.
local function loadDoc(dir: string): Doc
	return readDoc(dir) or createEmptyDoc()
end

return loadDoc
