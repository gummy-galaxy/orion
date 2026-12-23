local path = require("@std/path")

local orionCommon = require("@workspace/orion-common/src")

local fileNames = orionCommon.fileNames

-- A canvas folder's SQLite index, which `openCanvasIndex` builds from its
-- files.
local function getIndexPath(dir: string): string
	return tostring(path.join(dir, fileNames.index))
end

return getIndexPath
