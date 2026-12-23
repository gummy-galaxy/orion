local getRefKey = require("@root/getRefKey")
local importTypes = require("@root/import/types")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local getErrorText = orionCommon.getErrorText
local resolveRef = orionCanvas.resolveRef

type Entry = importTypes.Entry
type Source = orionCommon.Source

-- Resolves each input with the same grammar as --ref. An input that doesn't
-- resolve, or repeats an earlier one, becomes an entry with an error instead of
-- a ref.
local function resolveInputs(inputs: { string }, sources: { Source }): { Entry }
	local entries: { Entry } = {}
	local seen: { [string]: boolean } = {}

	for _, input in inputs do
		local succeeded, resolved = pcall(resolveRef, input, sources)

		if not succeeded then
			table.insert(entries, { input = input, error = getErrorText(resolved) })
			continue
		end

		local key = getRefKey(resolved.ref)

		if seen[key] then
			table.insert(entries, { input = input, error = "listed more than once" })
		else
			seen[key] = true
			table.insert(entries, { input = input, resolved = resolved })
		end
	end

	return entries
end

return resolveInputs
