local cli = require("@batteries/cli")

local addArgument = require("@root/arguments/addArgument")
local addBatchOptions = require("@root/arguments/addBatchOptions")
local context = require("@root/context")
local isBatchEdit = require("@root/edits/isBatchEdit")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local resolveOptionalId = require("@root/arguments/resolveOptionalId")
local runBatchEdit = require("@root/edits/runBatchEdit")

local moveItem = orionCanvas.moveItem
local resolveId = orionCanvas.resolveId
local runTransaction = orionStorage.runTransaction

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Move items or groups into another group",
	mcp = {},
	define = function(parser: cli.Parser)
		addBatchOptions(parser, "Item or group ids or selectors")
		addArgument(parser, "to", "option", { help = "Destination group", type = "id" })
		parser:add("top", "flag", { help = "Move to the top level" })
	end,

	run = function(parser: cli.Parser, options: Context)
		if isBatchEdit(parser) then
			runBatchEdit(parser, options, "move")
			return
		end

		local to = parser:get("to")
		assert(to or parser:has("top"), "say where with --to <group> or --top")

		local id: string
		local target: string?
		runTransaction(options.dir, function(doc)
			id = resolveId(doc, parser:variadics()[1])
			target = if parser:has("top") then nil else resolveOptionalId(doc, to)
			moveItem(doc, id, target)
		end)

		options.write(`Moved {id} to {target or "the top level"}`)
	end,
}

return table.freeze(command)
