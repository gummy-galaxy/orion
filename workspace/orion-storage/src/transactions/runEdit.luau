local loadDoc = require("@root/canvases/loadDoc")
local orionCommon = require("@workspace/orion-common/src")
local runTransaction = require("@root/transactions/runTransaction")

local raiseFailure = orionCommon.raiseFailure

type Doc = orionCommon.Doc

local function runEdit(dir: string, dryRun: boolean, ifRevision: number?, mutate: (Doc) -> ()): (Doc, number)
	local baseRevision = 0
	local function apply(doc: Doc)
		baseRevision = doc.revision

		if ifRevision ~= nil and ifRevision ~= baseRevision then
			raiseFailure("revision-conflict", `revision changed: expected {ifRevision}, current {baseRevision}`)
		end

		mutate(doc)
	end

	if dryRun then
		local doc = loadDoc(dir)
		apply(doc)
		return doc, baseRevision
	end

	local doc = runTransaction(dir, apply)
	return doc, baseRevision
end

return runEdit
