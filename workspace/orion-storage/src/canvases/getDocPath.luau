local path = require("@std/path")

local OrionCommon = require("@workspace/orion-common/src")

local fileNames = OrionCommon.fileNames

-- A canvas folder's `canvas.json`. Every write replaces it last, so a change to
-- it marks a finished write.
local function getDocPath(dir: string): string
	return tostring(path.join(dir, fileNames.document))
end

return getDocPath
