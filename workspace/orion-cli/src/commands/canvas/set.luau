local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local context = require("@root/context")
local writeResult = require("@root/output/writeResult")

local applyCanvasStyle = OrionCanvas.applyCanvasStyle
local runTransaction = OrionStorage.runTransaction

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Set a canvas's cover or background",
	mcp = {},
	define = function(parser: cli.Parser)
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
			{ help = "Markdown with layout HTML shown over the top of the canvas (empty to clear)" }
		)
	end,

	run = function(parser: cli.Parser, options: Context)
		local cover = parser:get("cover")
		local background = parser:get("background")
		local header = parser:get("header")
		assert(cover ~= nil or background ~= nil or header ~= nil, "give --cover, --background, or --header")
		local doc = runTransaction(options.dir, function(current)
			applyCanvasStyle(current, options.dir, { cover = cover, background = background, header = header })
		end)
		writeResult(
			options,
			json.object({ revision = doc.revision, name = options.workspace }),
			`Updated canvas {options.workspace}`
		)
	end,
}

return table.freeze(command)
