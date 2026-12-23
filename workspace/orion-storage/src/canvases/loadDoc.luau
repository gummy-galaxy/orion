local OrionCommon = require("@workspace/orion-common/src")
local createEmptyDoc = require("@root/canvases/createEmptyDoc")
local readDoc = require("@root/canvases/readDoc")

type Doc = OrionCommon.Doc

-- A workspace without a data file reads as empty; the first change writes it.
local function loadDoc(dir: string): Doc
	return readDoc(dir) or createEmptyDoc()
end

return loadDoc
