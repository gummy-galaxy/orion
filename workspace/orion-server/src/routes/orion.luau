local json = require("@std/json")
local net = require("@lute/net/server")

local OrionStorage = require("@workspace/orion-storage/src")
local deriveTimed = require("@root/deriveTimed")
local serializeDerived = require("@root/serializeDerived")
local serverTypes = require("@root/types")
local shared = require("@root/routes/shared")

local encodeDocObject = OrionStorage.encodeDocObject
local getDocPath = OrionStorage.getDocPath
local getWorkspaceDir = OrionStorage.getWorkspaceDir
local readDoc = OrionStorage.readDoc

type Response = shared.Response

local orion = {}

function orion.handle(
	request: net.ReceivedRequest,
	root: string,
	active: string,
	timings: serverTypes.Timings?
): Response
	local didSucceed, response = pcall(function(): Response
		if request.method == "GET" then
			local requested = request.headers["x-orion-canvas"] or active
			if not shared.isKnownWorkspace(root, requested) then
				return shared.reply(404, json.object({ error = `unknown canvas: {requested}` }))
			end
			local requestedDir = getWorkspaceDir(root, requested)
			local doc = readDoc(requestedDir)
			if not doc then
				return shared.reply(404, json.object({ path = getDocPath(requestedDir), canvas = requested }))
			end
			local body = encodeDocObject(doc)
			body.derived = serializeDerived(deriveTimed(doc, timings))
			return shared.reply(200, body)
		end
		return shared.reply(405, json.object({ error = "method not allowed" }))
	end)
	return if didSucceed then response :: Response else shared.reply(500, json.object({ error = tostring(response) }))
end

return table.freeze(orion)
