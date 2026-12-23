local cli = require("@batteries/cli")
local json = require("@std/json")
local process = require("@std/process")

local context = require("@root/context")
local orionTelemetry = require("@workspace/orion-telemetry/src")

local chooseTelemetry = orionTelemetry.chooseTelemetry
local describeTelemetryStatus = orionTelemetry.describeTelemetryStatus
local getTelemetryStatus = orionTelemetry.getTelemetryStatus
local serializeTelemetryStatus = orionTelemetry.serializeTelemetryStatus

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Share anonymous usage data from this machine",
	mcp = { skip = "changes the person's consent, which only they should give" },
	define = function(_parser: cli.Parser) end,

	run = function(_parser: cli.Parser, options: Context)
		chooseTelemetry(options.root, true, "cli", process.env)

		local status = getTelemetryStatus(options.root, process.env)
		options.write(
			if options.asJson
				then json.serialize(serializeTelemetryStatus(status), true)
				else describeTelemetryStatus(status)
		)
	end,
}

return table.freeze(command)
