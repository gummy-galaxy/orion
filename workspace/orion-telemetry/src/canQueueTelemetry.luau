local OrionCommon = require("@workspace/orion-common/src")
local getTelemetryQuietReason = require("@root/getTelemetryQuietReason")
local getTelemetryStatus = require("@root/getTelemetryStatus")

local getBuild = OrionCommon.getBuild

type Build = OrionCommon.Build

-- Whether events may be queued: the machine opted in, with no override, and
-- this isn't a dev build, perf run, or CI. Callers that do extra work to build
-- an event check this first, so a machine that isn't sharing pays nothing.
local function canQueueTelemetry(root: string, environment: { [string]: string }, build: Build?): boolean
	return getTelemetryStatus(root, environment).enabled
		and getTelemetryQuietReason(environment, build or getBuild()) == nil
end

return canQueueTelemetry
