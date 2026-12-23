local time = require("@std/time")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local serverTypes = require("@root/types")

local derive = OrionCanvas.derive

type Derived = OrionCanvas.Derived
type Doc = OrionCommon.Doc
type Timings = serverTypes.Timings

-- Derives a canvas the way the server sends it to the app, recording how long
-- it took and how big the canvas is for usage telemetry.
local function deriveTimed(doc: Doc, timings: Timings?): Derived
	local startedAt = time.now()
	local derived = derive(doc)

	if timings then
		local groupCount = 0

		for _ in derived.groups do
			groupCount += 1
		end

		timings.record("derive", time.since(startedAt) * 1000)
		timings.setCanvasSize(derived.canvas.total, groupCount)
	end

	return derived
end

return deriveTimed
