local archivist = require("@lpm/Archivist@v0.3.1")
local json = require("@std/json")
local net = require("@lute/net/server")
local time = require("@std/time")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local OrionStorage = require("@workspace/orion-storage/src")
local serverTypes = require("@root/types")
local shared = require("@root/routes/shared")

local applyOperations = OrionCanvas.applyOperations
local getErrorText = OrionCommon.getErrorText
local getWorkspaceDir = OrionStorage.getWorkspaceDir
local parseOperations = OrionCanvas.parseOperations
local runTransaction = OrionStorage.runTransaction

type Doc = OrionCommon.Doc
type Response = shared.Response

local logger = archivist.getLogger("orion.operations")

-- Applies slower than this are logged as warnings, so a slow write shows up in
-- `orion serve`'s output.
local SLOW_APPLY_MS = 250

local operations = {}

-- Keeps a failure that isn't a rejection or a stale revision, with the stack
-- where it was raised, so the log can say where.
local function captureFailure(failure: unknown): unknown
	if type(failure) == "table" then
		return failure
	end

	return { message = getErrorText(failure), traceback = debug.traceback("", 2) }
end

-- Applies a list of edits as one change, under the store lock. If any edit no
-- longer applies, the whole list is refused with the position of the edit that
-- failed, and the file is left alone. `baseRevision`, when sent, must still be
-- the saved revision. The answer's `results` holds what each edit answered,
-- such as a chain close, or null, in the order of the list.
function operations.handle(
	request: net.ReceivedRequest,
	root: string,
	active: string,
	timings: serverTypes.Timings?
): Response
	if request.method ~= "POST" then
		return shared.reply(405, json.object({ error = "method not allowed" }))
	end

	local tagged = request.headers["x-orion-canvas"]
	if tagged and tagged ~= active then
		return shared.reply(409, json.object({ error = "canvas changed" }))
	end

	local parsed, change = pcall(function()
		local body = shared.parseBody(request)
		local baseValue = body.baseRevision
		assert(
			baseValue == nil or baseValue == json.null or type(baseValue) == "number",
			"baseRevision must be a number or null"
		)
		local values = assert(json.asArray(body.operations), "operations must be an array")
		assert(#values > 0, "operations needs at least one edit")
		return {
			baseRevision = if type(baseValue) == "number" then baseValue else nil,
			operations = parseOperations(values),
		}
	end)

	if not parsed then
		return shared.reply(400, json.object({ error = getErrorText(change) }))
	end

	local dir = getWorkspaceDir(root, active)
	local started = os.clock()
	local startedAt = time.now()
	local answers: json.Array = {}
	local succeeded, result = xpcall(runTransaction, captureFailure, dir, function(doc: Doc)
		if change.baseRevision ~= nil and change.baseRevision ~= doc.revision then
			error({ stale = true, revision = doc.revision }, 0)
		end

		local _, applied = applyOperations(doc, change.operations)
		answers = applied
	end)
	local elapsed = math.floor((os.clock() - started) * 1000)

	if succeeded then
		local doc = result :: Doc

		if timings then
			timings.record("server_flush", time.since(startedAt) * 1000)
		end

		if elapsed >= SLOW_APPLY_MS then
			logger.warn("applied", #change.operations, "operations to", active, "in", elapsed, "ms")
		else
			logger.debug("applied", #change.operations, "operations to", active, "in", elapsed, "ms")
		end

		return shared.reply(
			200,
			json.object({ revision = doc.revision, applied = #change.operations, results = answers })
		)
	end

	local failure: any = result

	if type(failure) == "table" and failure.stale then
		return shared.reply(409, json.object({ error = "revision changed", revision = failure.revision }))
	end

	if type(failure) == "table" and failure.rejected then
		return shared.reply(409, json.object({ error = failure.message, index = failure.index, op = failure.op }))
	end

	local message = if type(failure) == "table" and failure.message then failure.message else getErrorText(failure)
	local trace = if type(failure) == "table" then failure.traceback else nil

	logger.err("could not apply", #change.operations, "operations to", active, "after", elapsed, "ms:", message)

	if trace then
		logger.err(trace)
	end

	return shared.reply(500, json.object({ error = message }))
end

return table.freeze(operations)
