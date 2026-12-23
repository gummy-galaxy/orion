local cli = require("@batteries/cli")

local context = require("@root/context")
local create = require("@root/commands/link/create")
local defineSubcommands = require("@root/defineSubcommands")
local insert = require("@root/commands/link/insert")
local remove = require("@root/commands/link/remove")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	create = create,
	remove = remove,
	insert = insert,
}

local command: Command = {
	help = "Dependencies between items",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "create", "remove", "insert" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
