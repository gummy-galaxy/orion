local json = require("@std/json")
local net = require("@lute/net/server")

local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local shared = require("@root/routes/shared")

local applyCanvasStyle = orionCanvas.applyCanvasStyle
local getWorkspaceDir = orionStorage.getWorkspaceDir
local runTransaction = orionStorage.runTransaction

type Response = shared.Response

local canvasStyle = {}

-- The app writes the canvas's cover, background, and header here. A null value
-- clears one, and an absent one keeps it. The write is a normal transaction, so
-- it bumps the revision and open windows and `--if-revision` see it.
local function changeFrom(value: json.Value?): string?
	if value == nil then
		return nil
	end

	if value == json.null then
		return ""
	end

	assert(type(value) == "string", "cover, background, and header must be strings or null")
	return value
end

function canvasStyle.handle(request: net.ReceivedRequest, root: string, active: string): Response
	if request.method ~= "PUT" then
		return shared.reply(405, json.object({ error = "method not allowed" }))
	end

	local tagged = request.headers["x-orion-canvas"]
	if tagged and tagged ~= active then
		return shared.reply(409, json.object({ error = "canvas changed" }))
	end

	local didSucceed, failure = pcall(function()
		local change = shared.parseBody(request)
		local dir = getWorkspaceDir(root, active)
		runTransaction(dir, function(doc)
			applyCanvasStyle(doc, dir, {
				cover = changeFrom(change.cover),
				background = changeFrom(change.background),
				header = changeFrom(change.header),
			})
		end)
	end)

	if not didSucceed then
		return shared.reply(400, json.object({ error = tostring(failure) }))
	end

	return shared.reply(200, json.object({}))
end

return table.freeze(canvasStyle)
