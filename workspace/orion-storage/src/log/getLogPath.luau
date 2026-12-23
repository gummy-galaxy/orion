local path = require("@std/path")

local OrionCommon = require("@workspace/orion-common/src")

local fileNames = OrionCommon.fileNames

local function getLogPath(dir: string): string
	return tostring(path.join(dir, fileNames.log))
end

return getLogPath
