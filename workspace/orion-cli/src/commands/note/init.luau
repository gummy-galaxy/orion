local cli = require("@batteries/cli")

local context = require("@root/context")
local create = require("@root/commands/note/create")
local defineSubcommands = require("@root/defineSubcommands")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	create = create,
}

local command: Command = {
	help = "Notes for context, decisions, and reminders",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "create" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
