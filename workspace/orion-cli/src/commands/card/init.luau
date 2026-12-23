local cli = require("@batteries/cli")

local chainClose = require("@root/commands/card/chainClose")
local context = require("@root/context")
local create = require("@root/commands/card/create")
local defineSubcommands = require("@root/defineSubcommands")
local done = require("@root/commands/card/done")
local import = require("@root/commands/card/import")
local list = require("@root/commands/card/list")
local runSubcommand = require("@root/runSubcommand")
local set = require("@root/commands/card/set")
local snooze = require("@root/commands/card/snooze")
local timeline = require("@root/commands/card/timeline")
local unsnooze = require("@root/commands/card/unsnooze")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = {
	list = list,
	create = create,
	set = set,
	timeline = timeline,
	done = done,
	["chain-close"] = chainClose,
	import = import,
	snooze = snooze,
	unsnooze = unsnooze,
}

local command: Command = {
	help = "Work items on the canvas",
	define = function(parser: cli.Parser)
		defineSubcommands(
			parser,
			COMMANDS,
			{ "list", "create", "set", "timeline", "done", "chain-close", "import", "snooze", "unsnooze" }
		)
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
