local json = require("@std/json")

local orionCommon = require("@workspace/orion-common/src")
local readTelemetryConsent = require("@root/readTelemetryConsent")
local telemetryTypes = require("@root/types")

local createId = orionCommon.createId
local ensureDirectory = orionCommon.ensureDirectory
local fileNames = orionCommon.fileNames
local replaceFile = orionCommon.replaceFile

type Consent = telemetryTypes.Consent

-- Saves the choice for this machine. Opting in keeps an existing install id
-- or creates one. Opting out keeps it too, so data shared before then can
-- still be deleted under it.
local function writeTelemetryConsent(root: string, enabled: boolean): Consent
	local current = readTelemetryConsent(root)
	local consent: Consent = if enabled
		then { choice = "on", installId = current.installId or createId() }
		else { choice = "off", installId = current.installId }

	ensureDirectory(root)
	replaceFile(
		root,
		fileNames.telemetry,
		json.serialize(json.object({ choice = consent.choice, installId = consent.installId }), true)
	)

	return consent
end

return writeTelemetryConsent
