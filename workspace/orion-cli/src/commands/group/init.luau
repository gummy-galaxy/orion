local cli = require("@batteries/cli")

local context = require("@root/context")
local create = require("@root/commands/group/create")
local defineSubcommands = require("@root/defineSubcommands")
local list = require("@root/commands/group/list")
local remove = require("@root/commands/group/remove")
local runSubcommand = require("@root/runSubcommand")
local set = require("@root/commands/group/set")
local tidy = require("@root/commands/group/tidy")
local ungroup = require("@root/commands/group/ungroup")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	list = list,
	create = create,
	remove = remove,
	set = set,
	ungroup = ungroup,
	tidy = tidy,
}

local command: Command = {
	help = "Groups of items",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "list", "create", "remove", "set", "ungroup", "tidy" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
