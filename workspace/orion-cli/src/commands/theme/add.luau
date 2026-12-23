local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")

local addThemeFile = OrionCanvas.addThemeFile

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Copy a theme file into the data folder, where the app lists it",
	mcp = {},
	define = function(parser: cli.Parser)
		addArgument(parser, "file", "positional", {
			help = "Theme file (JSON with light and dark token values)",
			mcp = { description = "Absolute path to a local .json theme file with light and dark token values." },
		})
		parser:add("json", "flag", { help = "Print JSON" })
	end,
	run = function(parser: cli.Parser, options: Context)
		local added = addThemeFile(options.root, assert(parser:get("file"), "file is required"))

		if parser:has("json") then
			options.write(json.serialize(
				json.object({
					file = added.file,
					label = added.label,
					replaced = added.replaced,
					warnings = added.warnings,
				}),
				true
			))
			return
		end

		local summary = if added.replaced
			then `Replaced theme file {added.file} with {added.label}`
			else `Added theme {added.label} as {added.file}`
		local lines = { summary }

		for _, warning in added.warnings do
			table.insert(lines, `Warning: {warning}`)
		end

		options.write(table.concat(lines, "\n"))
	end,
}

return table.freeze(command)
