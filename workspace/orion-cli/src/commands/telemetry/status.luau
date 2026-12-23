local cli = require("@batteries/cli")
local json = require("@std/json")
local process = require("@std/process")

local OrionTelemetry = require("@workspace/orion-telemetry/src")
local context = require("@root/context")

local describeTelemetryStatus = OrionTelemetry.describeTelemetryStatus
local getTelemetryStatus = OrionTelemetry.getTelemetryStatus
local serializeTelemetryStatus = OrionTelemetry.serializeTelemetryStatus

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Show whether this machine shares anonymous usage data",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(_parser: cli.Parser) end,

	run = function(_parser: cli.Parser, options: Context)
		local status = getTelemetryStatus(options.root, process.env)

		options.write(
			if options.asJson
				then json.serialize(serializeTelemetryStatus(status), true)
				else describeTelemetryStatus(status)
		)
	end,
}

return table.freeze(command)
