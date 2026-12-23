local cli = require("@batteries/cli")
local fs = require("@std/fs")
local json = require("@std/json")

local context = require("@root/context")
local orionStorage = require("@workspace/orion-storage/src")
local writeResult = require("@root/output/writeResult")

local decodeDoc = orionStorage.decodeDoc
local getBackups = orionStorage.getBackups
local runTransaction = orionStorage.runTransaction

type Backup = orionStorage.Backup
type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Restore a saved revision as a new revision",
	mcp = {},
	define = function(parser: cli.Parser)
		parser:add("revision", "positional", { help = "Revision to restore" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local value = assert(parser:get("revision"), "missing <revision>")
		assert(value:match("^%d+$"), "revision must be a nonnegative integer")
		local revision = tonumber(value)
		local restored = runTransaction(options.dir, function(doc)
			local selected: Backup?

			for _, backup in getBackups(options.dir) do
				if backup.revision == revision then
					selected = backup
					break
				end
			end

			assert(selected, `no backup for revision {revision}`)
			local snapshot = decodeDoc(fs.readFileToString(selected.file))
			doc.nodes = snapshot.nodes
			doc.links = snapshot.links
			doc.settings = snapshot.settings
			doc.github = snapshot.github
			local raw = doc.raw or json.object({})
			raw.settings = if snapshot.raw then snapshot.raw.settings else nil
			doc.raw = raw
		end)

		writeResult(
			options,
			json.object({ revision = restored.revision, restored = revision }),
			`Restored revision {revision} as revision {restored.revision}`
		)
	end,
}

return table.freeze(command)
