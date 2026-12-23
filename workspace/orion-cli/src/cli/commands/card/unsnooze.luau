local cli = require("@batteries/cli")

local addArgument = require("@root/cli/arguments/addArgument")
local batchEdit = require("@root/cli/edits/batchEdit")
local context = require("@root/cli/context")
local requestedRevision = require("@root/cli/arguments/requestedRevision")

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Show snoozed items again right away",
	mcp = {},
	define = function(parser: cli.Parser)
		parser:add("ids", "variadic", { help = "Item ids" })
		parser:add("where", "option", { help = "Select items with an expression instead of ids" })
		parser:add("dry-run", "flag", { help = "Preview changes and current revision without writing" })
		addArgument(parser, "if-revision", "option", {
			help = "Write only if the document has this revision",
			type = "integer",
			minimum = 0,
		})
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		batchEdit({
			dir = options.dir,
			action = "unsnooze",
			ids = parser:variadics(),
			where = parser:get("where"),
			dryRun = parser:has("dry-run"),
			asJson = options.asJson,
			ifRevision = requestedRevision(parser),
			now = options.now(),
			write = options.write,
		})
	end,
}

return table.freeze(command)
