local cli = require("@batteries/cli")

local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local list = require("@root/commands/ci/list")
local runSubcommand = require("@root/runSubcommand")
local snooze = require("@root/commands/ci/snooze")
local unsnooze = require("@root/commands/ci/unsnooze")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { list = list, snooze = snooze, unsnooze = unsnooze }

local command: Command = {
	help = "CI jobs whose failures cards leave out",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "list", "snooze", "unsnooze" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
