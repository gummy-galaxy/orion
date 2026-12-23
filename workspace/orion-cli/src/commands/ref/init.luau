local cli = require("@batteries/cli")

local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local remove = require("@root/commands/ref/remove")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	remove = remove,
}

local command: Command = {
	help = "Outside work attached to cards",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "remove" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
