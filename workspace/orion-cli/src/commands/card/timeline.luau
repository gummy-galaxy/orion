local cli = require("@batteries/cli")
local json = require("@std/json")

local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local parseLimit = require("@root/arguments/parseLimit")

local encodeEntry = orionStorage.encodeEntry
local formatEntry = orionStorage.formatEntry
local getCardEntries = orionStorage.getCardEntries
local getItem = orionCanvas.getItem
local isGroup = orionCanvas.isGroup
local loadDoc = orionStorage.loadDoc
local newestFirst = orionStorage.newestFirst
local readLog = orionStorage.readLog

type Command = context.Command
type Context = context.Context

local DEFAULT_LIMIT = 5

local command: Command = {
	help = "Show a card's timeline: its most recent log entries, newest first",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		addArgument(parser, "id", "positional", { help = "Card id", type = "id" })
		addArgument(
			parser,
			"limit",
			"option",
			{ help = `How many recent entries to show (default {DEFAULT_LIMIT})`, type = "integer" }
		)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local id = assert(parser:get("id"), "missing <id>")
		local limit = parseLimit(parser:get("limit")) or DEFAULT_LIMIT

		local item = getItem(loadDoc(options.dir), id)
		assert(not isGroup(item), `"{id}" is a group; only cards have a timeline`)

		local recent = newestFirst(getCardEntries(readLog(options.dir), id), limit)

		if options.asJson then
			local values: json.Array = {}

			for _, entry in recent do
				table.insert(values, encodeEntry(entry))
			end

			options.write(json.serialize(values, true))
			return
		end

		local lines: { string } = {}

		for _, entry in recent do
			table.insert(lines, `{entry.id}  {formatEntry(entry, false)}`)
		end

		options.write(if #lines > 0 then table.concat(lines, "\n") else "No entries yet.")
	end,
}

return table.freeze(command)
