local cli = require("@batteries/cli")

local addFieldOptions = require("@root/arguments/addFieldOptions")
local addIdPositional = require("@root/arguments/addIdPositional")
local addRefOption = require("@root/arguments/addRefOption")
local attachRequestedRef = require("@root/arguments/attachRequestedRef")
local context = require("@root/context")
local getItemFields = require("@root/output/getItemFields")
local getRequired = require("@root/arguments/getRequired")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")
local orionStorage = require("@workspace/orion-storage/src")
local requireItem = require("@root/edits/requireItem")
local writeItem = require("@root/output/writeItem")

local resolveId = orionCanvas.resolveId
local runTransaction = orionStorage.runTransaction
local setFields = orionCanvas.setFields

type Command = context.Command
type Context = context.Context
type Item = orionCommon.Item

local command: Command = {
	help = "Change an item's fields",
	mcp = {},
	define = function(parser: cli.Parser)
		addIdPositional(parser, "id")
		parser:add("label", "option", { help = "New label" })
		addFieldOptions(parser, true)
		addRefOption(parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local idInput = getRequired(parser, "id")
		local values = getItemFields(parser)

		local changed: Item
		local doc = runTransaction(options.dir, function(current)
			local id = resolveId(current, idInput)
			requireItem(current, id)
			changed = setFields(current, id, values)
			attachRequestedRef(current, id, parser:get("ref"))
		end)

		writeItem(options, doc, changed, "Updated")
	end,
}

return table.freeze(command)
