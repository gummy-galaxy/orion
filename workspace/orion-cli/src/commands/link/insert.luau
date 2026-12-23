local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addArgument = require("@root/arguments/addArgument")
local addIdPositional = require("@root/arguments/addIdPositional")
local context = require("@root/context")
local getRequired = require("@root/arguments/getRequired")
local requestedRevision = require("@root/arguments/requestedRevision")

local getItem = OrionCanvas.getItem
local getStringField = OrionCommon.getStringField
local insertBetween = OrionCanvas.insertBetween
local resolveId = OrionCanvas.resolveId
local runEdit = OrionStorage.runEdit

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Insert an item into an existing link, replacing it with two links of the same kind",
	mcp = {},
	define = function(parser: cli.Parser)
		addIdPositional(parser, "id")
		addArgument(parser, "between", "option", {
			help = "Source item whose link is replaced (required)",
			type = "id",
			mcp = { required = true },
		})
		parser:add("target", "variadic", { help = "Target item whose link is replaced" })
		parser:add("dry-run", "flag", { help = "Preview changes and current revision without writing" })
		addArgument(parser, "if-revision", "option", {
			help = "Write only if the document has this revision",
			type = "integer",
			minimum = 0,
		})
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local id, from = getRequired(parser, "id"), getRequired(parser, "between")
		local targets = parser:variadics()
		assert(#targets == 1, "insert needs exactly one target after --between <from>")
		local to = targets[1]
		local dryRun = parser:has("dry-run")

		local doc, baseRevision = runEdit(options.dir, dryRun, requestedRevision(parser), function(current)
			id, from, to = resolveId(current, id), resolveId(current, from), resolveId(current, to)
			insertBetween(current, id, from, to)
		end)

		if options.asJson then
			options.write(json.serialize(
				json.object({
					action = "insert",
					dryRun = dryRun,
					baseRevision = baseRevision,
					revision = doc.revision,
					items = { json.object({ id = id, label = getStringField(getItem(doc, id).data.label) }) },
					from = from,
					to = to,
				}),
				true
			))
		else
			local revision = if dryRun then `{baseRevision}` else `{baseRevision} → {doc.revision}`
			options.write(
				`{if dryRun then "Would insert" else "Inserted"} {id} between {from} and {to} at revision {revision}`
			)
		end
	end,
}

return table.freeze(command)
