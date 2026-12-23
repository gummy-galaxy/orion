local cli = require("@batteries/cli")

local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local find = require("@root/commands/node/find")
local move = require("@root/commands/node/move")
local query = require("@root/commands/node/query")
local remove = require("@root/commands/node/remove")
local runSubcommand = require("@root/runSubcommand")
local show = require("@root/commands/node/show")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	show = show,
	query = query,
	find = find,
	remove = remove,
	move = move,
}

local command: Command = {
	help = "Any item or group",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "show", "query", "find", "remove", "move" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
