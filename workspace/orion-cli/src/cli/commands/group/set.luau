local cli = require("@batteries/cli")

local addArgument = require("@root/cli/arguments/addArgument")
local addIdPositional = require("@root/cli/arguments/addIdPositional")
local appendEmptyValue = require("@root/cli/arguments/appendEmptyValue")
local checkStyleAssets = require("@root/canvas/appearance/checkStyleAssets")
local context = require("@root/cli/context")
local fieldValues = require("@root/fieldValues")
local getItem = require("@root/canvas/items/getItem")
local getItemFields = require("@root/cli/output/getItemFields")
local getRequired = require("@root/cli/arguments/getRequired")
local isGroup = require("@root/canvas/groups/isGroup")
local resolveId = require("@root/canvas/query/resolveId")
local runTransaction = require("@root/storage/transactions/runTransaction")
local setFields = require("@root/canvas/items/setFields")
local types = require("@root/types")
local writeItem = require("@root/cli/output/writeItem")

type Command = context.Command
type Context = context.Context
type Item = types.Item

local command: Command = {
	help = "Change a group's fields",
	mcp = {},
	define = function(parser: cli.Parser)
		addIdPositional(parser, "id")
		parser:add("label", "option", { help = "New label" })
		parser:add("blurb", "option", { help = "Group description" })
		addArgument(parser, "arrange", "option", {
			help = "How reflow arranges a group: auto (default) flows by dependency, custom keeps items where they are",
			type = "enum",
			values = fieldValues.arrangements,
		})
		parser:add(
			"cover",
			"option",
			{ help = "Image asset id for the cover, from orion media add --json (empty to clear)" }
		)
		parser:add(
			"background",
			"option",
			{ help = "Color, color token such as card.background, or image asset id (empty to clear)" }
		)
		parser:add(
			"header",
			"option",
			{ help = "Markdown with layout HTML shown under the group's title (empty to clear)" }
		)
		addArgument(parser, "color", "option", {
			help = "The group's tint: teal, blue, purple, amber, rose, green, or slate (empty to clear)",
			type = "enum",
			values = appendEmptyValue(fieldValues.colors),
		})
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local idInput = getRequired(parser, "id")
		local values = getItemFields(parser)
		checkStyleAssets(options.dir, values.cover)
		checkStyleAssets(options.dir, values.background)

		local changed: Item
		local doc = runTransaction(options.dir, function(current)
			local id = resolveId(current, idInput)
			assert(isGroup(getItem(current, id)), `"{id}" is an item; use orion card set`)
			changed = setFields(current, id, values)
		end)

		writeItem(options, doc, changed, "Updated")
	end,
}

return table.freeze(command)
