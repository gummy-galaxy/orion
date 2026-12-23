local cli = require("@batteries/cli")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addArgument = require("@root/arguments/addArgument")
local addFieldOptions = require("@root/arguments/addFieldOptions")
local addRefOption = require("@root/arguments/addRefOption")
local attachRequestedRef = require("@root/arguments/attachRequestedRef")
local context = require("@root/context")
local getItemFields = require("@root/output/getItemFields")
local joinWords = require("@root/output/joinWords")
local resolveOptionalId = require("@root/arguments/resolveOptionalId")
local writeItem = require("@root/output/writeItem")

local addItem = OrionCanvas.addItem
local runTransaction = OrionStorage.runTransaction

type Command = context.Command
type Context = context.Context
type Item = OrionCommon.Item

local command: Command = {
	help = "Add a work item",
	mcp = {},
	define = function(parser: cli.Parser)
		addArgument(parser, "label", "variadic", { help = "What the work is", type = "words" })
		addArgument(parser, "group", "option", { help = "Group to add it to", type = "id" })
		addArgument(
			parser,
			"after",
			"option",
			{ help = "Item the card follows; it lands beside it, in its group", type = "id" }
		)
		addArgument(
			parser,
			"before",
			"option",
			{ help = "Item the card leads into; it lands beside it, in its group", type = "id" }
		)
		addFieldOptions(parser, false)
		addRefOption(parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local label = joinWords(parser:variadics(), "<label>")
		local fields = getItemFields(parser) :: OrionCanvas.AddOptions
		local groupInput = parser:get("group")

		local added: Item
		local doc = runTransaction(options.dir, function(current)
			fields.group = resolveOptionalId(current, groupInput)
			fields.after = resolveOptionalId(current, parser:get("after"))
			fields.before = resolveOptionalId(current, parser:get("before"))
			added = addItem(current, label, fields)
			attachRequestedRef(current, added.id, parser:get("ref"))
		end)

		writeItem(options, doc, added, "Added")
	end,
}

return table.freeze(command)
