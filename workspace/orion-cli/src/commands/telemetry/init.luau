local cli = require("@batteries/cli")

local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local off = require("@root/commands/telemetry/off")
local on = require("@root/commands/telemetry/on")
local runSubcommand = require("@root/runSubcommand")
local status = require("@root/commands/telemetry/status")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { status = status, on = on, off = off }

local command: Command = {
	help = "Choose whether this machine shares anonymous usage data",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "status", "on", "off" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
