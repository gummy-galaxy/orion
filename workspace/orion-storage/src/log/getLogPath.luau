local path = require("@std/path")

local orionCommon = require("@workspace/orion-common/src")

local fileNames = orionCommon.fileNames

local function getLogPath(dir: string): string
	return tostring(path.join(dir, fileNames.log))
end

return getLogPath
