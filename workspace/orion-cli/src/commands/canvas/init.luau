local cli = require("@batteries/cli")

local archive = require("@root/commands/canvas/archive")
local check = require("@root/commands/check")
local context = require("@root/context")
local create = require("@root/commands/canvas/create")
local current = require("@root/commands/canvas/current")
local defineSubcommands = require("@root/defineSubcommands")
local list = require("@root/commands/canvas/list")
local path = require("@root/commands/canvas/path")
local rename = require("@root/commands/canvas/rename")
local restore = require("@root/commands/canvas/restore")
local runSubcommand = require("@root/runSubcommand")
local set = require("@root/commands/canvas/set")
local use = require("@root/commands/canvas/use")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	list = list,
	create = create,
	rename = rename,
	set = set,
	archive = archive,
	restore = restore,
	use = use,
	current = current,
	path = path,
	check = check,
}

local command: Command = {
	help = "Canvases and their layout",
	define = function(parser: cli.Parser)
		defineSubcommands(
			parser,
			COMMANDS,
			{ "list", "create", "rename", "set", "archive", "restore", "use", "current", "path", "check" }
		)
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
