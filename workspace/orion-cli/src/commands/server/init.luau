local cli = require("@batteries/cli")

local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local runSubcommand = require("@root/runSubcommand")
local start = require("@root/commands/server/start")
local status = require("@root/commands/server/status")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { start = start, status = status }

local command: Command = {
	help = "The server the app and agents talk to",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "start", "status" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
