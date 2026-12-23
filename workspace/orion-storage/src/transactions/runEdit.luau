local OrionCommon = require("@workspace/orion-common/src")
local loadDoc = require("@root/canvases/loadDoc")
local runTransaction = require("@root/transactions/runTransaction")

local raiseFailure = OrionCommon.raiseFailure

type Doc = OrionCommon.Doc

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
