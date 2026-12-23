local clearTelemetryQueue = require("@root/clearTelemetryQueue")
local orionCommon = require("@workspace/orion-common/src")
local queueTelemetryEvents = require("@root/queueTelemetryEvents")
local readTelemetryConsent = require("@root/readTelemetryConsent")
local telemetryTypes = require("@root/types")
local writeTelemetryConsent = require("@root/writeTelemetryConsent")

local formatTimestamp = orionCommon.formatTimestamp

type Build = orionCommon.Build
type Consent = telemetryTypes.Consent

-- Records the person's answer from the app or the CLI.
--
-- Turning sharing on queues a `telemetry_opted_in` event saying where the
-- choice was made. Choosing "on" while it's already on queues nothing more.
-- Like any event, it isn't queued in a dev build or under an override such as
-- `DO_NOT_TRACK`, though the choice is still saved.
--
-- Turning sharing off deletes any events still waiting to be sent.
local function chooseTelemetry(
	root: string,
	enabled: boolean,
	surface: "app" | "cli",
	environment: { [string]: string },
	build: Build?
): Consent
	local previous = readTelemetryConsent(root)
	local consent = writeTelemetryConsent(root, enabled)

	if not enabled then
		clearTelemetryQueue(root)
	elseif previous.choice ~= "on" then
		queueTelemetryEvents(root, {
			{
				name = "telemetry_opted_in",
				timestamp = formatTimestamp(),
				properties = { surface = surface },
			},
		}, environment, build)
	end

	return consent
end

return chooseTelemetry
