local json = require("@std/json")

local orionCommon = require("@workspace/orion-common/src")

local getErrorCode = orionCommon.getErrorCode
local getErrorText = orionCommon.getErrorText

-- A failure as {"error": {"code": …, "message": …}}, leaving the code out
-- when the failure has none.
local function serializeFailure(failure: unknown): string
	return json.serialize(
		json.object({ error = json.object({ code = getErrorCode(failure), message = getErrorText(failure) }) })
	)
end

return serializeFailure
