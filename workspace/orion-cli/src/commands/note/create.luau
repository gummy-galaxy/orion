local cli = require("@batteries/cli")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local joinWords = require("@root/output/joinWords")
local noteStyle = require("@root/output/noteStyle")
local resolveOptionalId = require("@root/arguments/resolveOptionalId")
local writeItem = require("@root/output/writeItem")

local addNote = OrionCanvas.addNote
local runTransaction = OrionStorage.runTransaction

type Command = context.Command
type Context = context.Context
type Item = OrionCommon.Item

local command: Command = {
	help = "Add a note, optionally between two linked items",
	mcp = {},
	define = function(parser: cli.Parser)
		addArgument(
			parser,
			"text",
			"variadic",
			{ help = "Note text", type = "words", mcp = { description = `Note text. {noteStyle}` } }
		)
		addArgument(parser, "group", "option", { help = "Group to add it to", type = "id" })
		addArgument(parser, "after", "option", { help = "Item the note follows", type = "id" })
		addArgument(parser, "before", "option", { help = "Item the note leads into", type = "id" })
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local text = joinWords(parser:variadics(), "<text>")

		local added: Item
		local doc = runTransaction(options.dir, function(current)
			added = addNote(current, text, {
				group = resolveOptionalId(current, parser:get("group")),
				after = resolveOptionalId(current, parser:get("after")),
				before = resolveOptionalId(current, parser:get("before")),
			})
		end)

		writeItem(options, doc, added, "Added note")
	end,
}

return table.freeze(command)
