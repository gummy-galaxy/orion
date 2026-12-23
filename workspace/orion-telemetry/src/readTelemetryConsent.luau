local fs = require("@std/fs")
local json = require("@std/json")
local path = require("@std/path")

local OrionCommon = require("@workspace/orion-common/src")
local telemetryTypes = require("@root/types")

local fileNames = OrionCommon.fileNames

type Consent = telemetryTypes.Consent

-- The choice saved for this machine. A missing or unreadable file reads as
-- undecided, so the app asks again rather than guessing.
local function readTelemetryConsent(root: string): Consent
	local file = path.join(root, fileNames.telemetry)

	if not fs.exists(file) then
		return { choice = "undecided" }
	end

	local didRead, object = pcall(function()
		return json.asObject(json.deserialize(fs.readFileToString(file)) :: json.Value)
	end)

	if not didRead or not object then
		return { choice = "undecided" }
	end

	local choice = object.choice
	local storedId = object.installId
	local installId = if type(storedId) == "string" and storedId ~= "" then storedId else nil

	if choice == "off" then
		return { choice = "off", installId = installId }
	end

	if choice == "on" and installId then
		return { choice = "on", installId = installId }
	end

	return { choice = "undecided" }
end

return readTelemetryConsent
