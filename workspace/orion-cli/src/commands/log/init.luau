local cli = require("@batteries/cli")

local add = require("@root/commands/log/add")
local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local list = require("@root/commands/log/list")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { add = add, list = list }

local command: Command = {
	help = "Add to the canvas log, and list it",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "add", "list" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
