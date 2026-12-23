local cli = require("@batteries/cli")

local add = require("@root/commands/source/add")
local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local list = require("@root/commands/source/list")
local matches = require("@root/commands/source/matches")
local remove = require("@root/commands/source/remove")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { list = list, add = add, remove = remove, matches = matches }

local command: Command = {
	help = "Sources that ingest imports work from",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "list", "add", "remove", "matches" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
