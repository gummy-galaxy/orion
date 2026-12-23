local cli = require("@batteries/cli")

local context = require("@root/cli/context")
local defineSubcommands = require("@root/cli/defineSubcommands")
local list = require("@root/cli/commands/ci/list")
local runSubcommand = require("@root/cli/runSubcommand")
local snooze = require("@root/cli/commands/ci/snooze")
local unsnooze = require("@root/cli/commands/ci/unsnooze")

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
