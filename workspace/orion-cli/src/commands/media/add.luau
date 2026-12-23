local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")

local getLabel = OrionCanvas.getLabel
local insertFile = OrionStorage.insertFile

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Insert a media node from a file",
	mcp = {},
	define = function(parser: cli.Parser)
		addArgument(parser, "file", "positional", {
			help = "Media file (PNG, JPEG, GIF, or WebP supported)",
			mcp = {
				description = "Absolute path to a local PNG, JPEG, GIF, or WebP file, which is copied into the canvas.",
			},
		})
		parser:add("label", "option", { help = "Node label" })
		addArgument(parser, "group", "option", { help = "Group to put the node in", type = "id" })
		parser:add("json", "flag", { help = "Print JSON" })
	end,
	run = function(parser: cli.Parser, options: Context)
		local item, revision = insertFile(
			options.dir,
			options.workspace,
			assert(parser:get("file"), "file is required"),
			parser:get("label"),
			parser:get("group")
		)
		if parser:has("json") then
			options.write(json.serialize(
				json.object({
					revision = revision,
					id = item.id,
					label = getLabel(item),
					asset = item.data.asset,
					canvas = options.workspace,
				}),
				true
			))
		else
			options.write(`Inserted image {item.id} · {getLabel(item)}`)
		end
	end,
}

return table.freeze(command)
